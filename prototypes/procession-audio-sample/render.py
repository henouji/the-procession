# PROTOTYPE - NOT FOR PRODUCTION
# Question: Does a chiptune voice per musician make each beat, chord and fight event
#           readable by ear, and does the march feel like a rowdy band?
# Date: 2026-12-02
"""Renders a chiptune mock of The Procession's gameplay audio.

Outputs, next to this script:
  fight.wav   ~38 s scripted run slice: fight 1, camp, fight 2, win fanfare
  voices.wav  every sound on its own, in order, for judging each one
  cues.md     timestamped list of what happens in both files

Run:  python -I render.py      (needs numpy only)

Pitches and chord pairs come from data/heroes/*.tres and data/harmonies/*.tres
(2026-12-02). Fight rules are scripted, not simulated: the order of events
follows the game (chords on the second player's beat, the first player's note
replayed, stacked hero on its column's beat, baton doubles every note an octave
up, crescendo layer A3 E4 C4 E4 fading in over 4 beats), but timings of enemy
attacks and deaths are hand-placed.
"""
import os
import wave

import numpy as np

# ---------------------------------------------------------------- tuning ---
SR = 44100
SEED = 1
BPM = 120.0                    # data/config.json conductor.bpm
BEAT = 60.0 / BPM
BAR = 4 * BEAT                 # conductor.beats_per_bar = 4
ENV_STEPS = 15                 # 4-bit volume steps, the chip feel
MUSICIAN_RMS = 0.16            # every musician voice is levelled to this, then trimmed
DOUBLE_RATIO = 2.0             # notes.amplified_freq_ratio
DOUBLE_GAIN = 0.55             # the baton's octave voice, relative to the note
GROOVE_GAIN = 0.31            # musicians sit about 3 dB over the march
LAYER_GAIN = 0.16              # crescendo layer
LAYER_NOTES = [220.0, 329.63, 261.63, 329.63]  # crescendo.layer_notes_hz
LAYER_FADE_BEATS = 4           # crescendo.fade_beats
STING_DELAY = 0.06             # chord arpeggio starts this long after the beat
FX_DELAY = 0.13                # chord effect lands after the sting begins
STACK_STAGGER = 0.14           # second chord on the same beat: its sting waits this long
COLUMN_PAN = [-0.5, -0.17, 0.17, 0.5]  # columns left to right, as on screen
ENEMY_PAN = 0.75
OUT_DIR = os.path.dirname(os.path.abspath(__file__))

HEROES = {  # freq from data/heroes; trim balances perceived loudness by register
    "drummer": {"freq": 110.0, "trim": 0.8},
    "horn": {"freq": 329.63, "trim": 1.0},
    "bell": {"freq": 880.0, "trim": 0.62},
    "viol": {"freq": 261.63, "trim": 1.05},
    "lute": {"freq": 293.66, "trim": 0.95},
    "flute": {"freq": 783.99, "trim": 0.7},
    "cantor": {"freq": 196.0, "trim": 1.0},
}
CHORDS = {  # from data/harmonies; effect picks the chord's impact sound
    "THUNDER": ("drummer", "horn", "strike"),
    "REQUIEM WARD": ("bell", "drummer", "ward_heal"),
    "DIRGE": ("drummer", "viol", "drain_all"),
    "ANTHEM": ("cantor", "horn", "strike_ward"),
    "LULLABY": ("cantor", "lute", "stall"),
}

rng = np.random.default_rng(SEED)
_NOTE = {"C": -9, "C#": -8, "D": -7, "D#": -6, "E": -5, "F": -4, "F#": -3,
         "G": -2, "G#": -1, "A": 0, "A#": 1, "B": 2}


def hz(name: str) -> float:
    """'A4' -> 440.0"""
    return 440.0 * 2 ** ((_NOTE[name[:-1]] + 12 * (int(name[-1]) - 4)) / 12)


# ------------------------------------------------------------ primitives ---
def n_of(dur):
    return max(1, int(round(dur * SR)))


def t_of(dur):
    return np.arange(n_of(dur)) / SR


def _phase(freq, n):
    return np.cumsum(np.broadcast_to(np.asarray(freq, float), (n,))) / SR


def pulse(freq, dur, duty=0.5):
    n = n_of(dur)
    p = _phase(freq, n) % 1.0
    return np.where(p < np.broadcast_to(duty, (n,)), 1.0, -1.0)


def tri(freq, dur):
    p = _phase(freq, n_of(dur)) % 1.0
    return np.round((4 * np.abs(p - 0.5) - 1) * 7.5) / 7.5  # 4-bit stepped, like the NES triangle


def noise(dur, rate=12000.0, metallic=False):
    n = n_of(dur)
    idx = np.floor(np.cumsum(np.broadcast_to(np.asarray(rate, float), (n,))) / SR).astype(int)
    if metallic:  # short-period noise: pitched, hat-like
        vals = np.tile(rng.choice([-1.0, 1.0], 93), idx[-1] // 93 + 2)
    else:
        vals = rng.choice([-1.0, 1.0], idx[-1] + 2)
    return vals[idx]


def q(env):
    return np.round(np.clip(env, 0, 1) * ENV_STEPS) / ENV_STEPS


def adsr(dur, a=0.005, d=0.1, s=0.6, r=0.06):
    t = t_of(dur)
    e = np.where(t < a, t / max(a, 1e-6), s + (1 - s) * np.exp(-(t - a) / max(d, 1e-6)))
    return q(e * np.clip((dur - t) / r, 0, 1))


def decay(dur, tau):
    t = t_of(dur)
    return q(np.exp(-t / tau) * np.clip((dur - t) / 0.02, 0, 1))


def vibrato(f, dur, rate=5.5, depth=0.006, delay=0.1):
    t = t_of(dur)
    return f * (1 + depth * np.sin(2 * np.pi * rate * t) * np.clip((t - delay) / 0.1, 0, 1))


def seq(parts):
    """Concatenates (signal) or places [(offset_s, signal)] into one array."""
    end = max(n_of(o) + len(s) for o, s in parts)
    out = np.zeros(end)
    for o, s in parts:
        i = n_of(o) if o > 0 else 0
        out[i:i + len(s)] += s
    return out


def arp(freqs, step, dur_each=None, duty=0.25, tau=0.06):
    dur_each = dur_each or step * 1.6
    return seq([(i * step, pulse(f, dur_each, duty) * decay(dur_each, tau)) for i, f in enumerate(freqs)])


# ------------------------------------------------------- musician voices ---
def v_drummer(f):   # chip timpani: triangle with a fast pitch drop, plus a noise skin hit
    dur = 0.38
    t = t_of(dur)
    body = tri(f * (1 + 1.6 * np.exp(-t / 0.028)), dur) * decay(dur, 0.17)
    return body + 0.4 * noise(dur, 9000) * decay(dur, 0.022)


def v_horn(f):      # 25% pulse with a brassy scoop up into the note and late vibrato
    dur = 0.42
    t = t_of(dur)
    pitch = vibrato(f * 2 ** (-np.exp(-t / 0.025) / 12), dur, 5.5, 0.007, 0.14)
    return (pulse(pitch, dur, 0.25) + 0.35 * pulse(pitch * 1.004, dur, 0.5)) * adsr(dur, 0.008, 0.12, 0.65, 0.07)


def v_bell(f):      # struck square with a quick overtone, then a softer echo an 8th later
    dur = 0.5
    ring = pulse(f, dur, 0.5) * decay(dur, 0.14) + 0.35 * tri(f * 4, dur) * decay(dur, 0.04)
    return seq([(0, ring), (BEAT / 2, 0.3 * ring)])


def v_viol(f):      # bowed: slow attack, vibrato from the start, triangle under a thin pulse
    dur = 0.46
    pitch = vibrato(f, dur, 5.8, 0.006, 0.0)
    return (tri(pitch, dur) + 0.3 * pulse(pitch, dur, 0.5)) * adsr(dur, 0.06, 0.2, 0.8, 0.1)


def v_lute(f):      # plucked thin pulse, strummed: the octave lands 18 ms later
    dur = 0.34
    pluck = lambda g: pulse(g, dur, 0.125) * decay(dur, 0.09)
    return seq([(0, pluck(f)), (0.018, 0.45 * pluck(f * 2))])


def v_flute(f):     # triangle with breath noise on the attack and a gentle vibrato
    dur = 0.42
    breath = noise(dur, 20000) * adsr(dur, 0.02, 0.05, 0.0, 0.05) * 0.25
    return tri(vibrato(f, dur, 6.0, 0.007, 0.08), dur) * adsr(dur, 0.03, 0.15, 0.75, 0.08) + breath


def v_cantor(f):    # "ah": pulse-width wobble plus vibrato, with a triangle body
    dur = 0.48
    t = t_of(dur)
    pitch = vibrato(f, dur, 5.0, 0.009, 0.08)
    duty = 0.3 + 0.15 * np.sin(2 * np.pi * 3.5 * t)
    return (pulse(pitch, dur, duty) + 0.5 * tri(pitch, dur)) * adsr(dur, 0.035, 0.2, 0.75, 0.1)


VOICES = {"drummer": v_drummer, "horn": v_horn, "bell": v_bell, "viol": v_viol,
          "lute": v_lute, "flute": v_flute, "cantor": v_cantor}
_voice_cache = {}


def voice(hero, f):
    key = (hero, f)
    if key not in _voice_cache:
        sig = VOICES[hero](f)
        head = sig[:n_of(0.25)]
        _voice_cache[key] = sig * (MUSICIAN_RMS / np.sqrt(np.mean(head ** 2))) * HEROES[hero]["trim"]
    return _voice_cache[key]


# ---------------------------------------------------------------- groove ---
def kick():
    dur = 0.2
    t = t_of(dur)
    return tri(45 + 105 * np.exp(-t / 0.03), dur) * decay(dur, 0.08)


def snare():
    dur = 0.16
    t = t_of(dur)
    return 0.6 * noise(dur, 12000) * decay(dur, 0.05) + 0.5 * tri(190 - 60 * t / dur, dur) * decay(dur, 0.03)


def hat(open_=False):
    dur = 0.12 if open_ else 0.05
    return 0.28 * noise(dur, 30000, metallic=True) * decay(dur, 0.04 if open_ else 0.012)


def crash():
    dur = 1.4
    return 0.45 * noise(dur, 26000) * decay(dur, 0.38)


BASS = [["A1", "E2", "A1", "E2"], ["C2", "G2", "E2", "G1"]]  # two-bar oom-pah under the line


def bass_note(name):
    dur = BEAT * 0.7
    return 0.7 * tri(hz(name), dur) * adsr(dur, 0.004, 0.15, 0.7, 0.04)


# ------------------------------------------------------------- effects ---
def fx_strike(big=True):    # a hit landing on the front enemy
    dur = 0.32 if big else 0.12
    t = t_of(dur)
    crunch = noise(dur, 8000 * np.exp(-t / 0.08) + 900) * decay(dur, 0.1 if big else 0.03)
    drop = pulse(220 * np.exp(-t / 0.09) + 45, dur, 0.5) * decay(dur, 0.12 if big else 0.03)
    return (0.6 * crunch + 0.45 * drop) * (1.0 if big else 0.35)


def fx_drain_all(count=3):  # one thud per enemy, left to right
    return seq([(i * 0.055, fx_strike(False) * 1.6) for i in range(count)])


def fx_ward():              # rising shimmer: the band is shielded
    return 0.5 * arp([hz("C6"), hz("E6"), hz("G6"), hz("C7")], 0.03, duty=0.125, tau=0.05)


def fx_heal_all():
    return 0.4 * arp([hz("A5"), hz("C#6"), hz("E6")], 0.05, duty=0.5, tau=0.04)


def fx_stall():             # enemies slowed: a wobble that sags
    dur = 0.4
    t = t_of(dur)
    return 0.45 * tri(330 * (1 - 0.3 * t / dur) * (1 + 0.04 * np.sin(2 * np.pi * 9 * t)), dur) * adsr(dur, 0.01, 0.2, 0.6, 0.1)


CHORD_FX = {
    "strike": lambda: fx_strike(True),
    "drain_all": fx_drain_all,
    "ward_heal": lambda: seq([(0, fx_ward()), (0.16, fx_heal_all())]),
    "strike_ward": lambda: seq([(0, fx_strike(True) * 0.7), (0.1, fx_ward() * 0.8)]),
    "stall": fx_stall,
}


def chord_sting(fa, fb):    # fast arpeggio of the pair, folded into a bright register
    def fold(f):
        while f < 400:
            f *= 2
        while f > 1600:
            f /= 2
        return f
    a, b = fold(fa), fold(fb)
    return 0.55 * arp([a, b, a * 2, b * 2], 0.035, duty=0.25, tau=0.05)


def wisp_attack():
    dur = 0.15
    t = t_of(dur)
    return 0.4 * pulse(1800 * np.exp(-t / 0.05) + 300, dur, 0.125) * decay(dur, 0.06) + 0.1 * noise(dur, 15000) * decay(dur, 0.03)


def brute_attack():         # a growling wind-up, then the thump
    dur = 0.28
    t = t_of(dur)
    growl = pulse(70 * (1 + 0.08 * np.sin(2 * np.pi * 12 * t)), dur, 0.5) * adsr(dur, 0.12, 0.2, 0.8, 0.03)
    thump = kick() * 1.4 + 0.5 * noise(0.2, 5000) * decay(0.2, 0.05)
    return seq([(0, 0.45 * growl), (dur, thump)])


BRUTE_WINDUP = 0.28


def ward_block():
    dur = 0.12
    return 0.35 * (pulse(hz("C7"), dur, 0.125) + pulse(hz("G7"), dur, 0.125)) * decay(dur, 0.04)


def hurt(f):                # the struck musician's note, soured a semitone
    dur = 0.12
    return 0.35 * (pulse(f, dur, 0.5) + pulse(f * 1.0595, dur, 0.5)) * decay(dur, 0.05)


def enemy_poof(low=False):
    dur = 0.4
    t = t_of(dur)
    p = noise(dur, 4000 * np.exp(-t / 0.1) + 400) * decay(dur, 0.12) * 0.5
    notes = ["E5", "C5", "A4", "E4"] if not low else ["E3", "C3", "A2", "E2"]
    return seq([(0, p), (0, 0.4 * arp([hz(n) for n in notes], 0.05, duty=0.5, tau=0.05))])


def musician_falls(f):      # the voice slides out with a tremble; its beat becomes a rest
    dur = 0.8
    t = t_of(dur)
    slide = f * 2 * 4 ** (-t / dur)
    return 0.5 * tri(slide, dur) * adsr(dur, 0.005, 0.5, 0.5, 0.2) * (0.75 + 0.25 * np.sin(2 * np.pi * 10 * t))


def baton_ready():
    return 0.45 * arp([hz("C6"), hz("E6"), hz("G6"), hz("C7"), hz("E7")], 0.028, duty=0.125, tau=0.05)


def baton_tap():            # swish of the baton, off the grid where the finger lands
    dur = 0.17
    t = t_of(dur)
    rate = 2000 + 12000 * np.sin(np.pi * t / dur)
    return 0.45 * noise(dur, rate) * q(np.sin(np.pi * t / dur))


def blip(f, dur=0.02, duty=0.5, g=0.3):
    return g * pulse(f, dur, duty) * decay(dur, dur)


def chirp(f0, f1, dur=0.05, g=0.3):
    t = t_of(dur)
    return g * pulse(f0 + (f1 - f0) * t / dur, dur, 0.25) * decay(dur, dur * 0.7)


def title_sting(notes, bass):
    lead = arp([hz(n) for n in notes[:-1]], 0.09, 0.12, duty=0.25, tau=0.08)
    hold = pulse(vibrato(hz(notes[-1]), 0.5, 6, 0.008, 0.1), 0.5, 0.25) * adsr(0.5, 0.01, 0.2, 0.6, 0.15)
    return 0.4 * seq([(0, lead), (0.09 * (len(notes) - 1), hold),
                      (0, 0.8 * tri(hz(bass), 0.7) * adsr(0.7, 0.005, 0.3, 0.6, 0.2))])


def cleared_jingle():
    step = BEAT / 3
    lead = arp([hz(n) for n in ["C5", "E5", "G5"]], step, step * 0.9, duty=0.5, tau=0.1)
    top = pulse(vibrato(hz("C6"), 0.6, 6, 0.008, 0.15), 0.6, 0.5) * adsr(0.6, 0.01, 0.25, 0.6, 0.2)
    bass = seq([(0, tri(hz("C3"), 0.3)), (BEAT, tri(hz("G2"), 0.3)), (BEAT * 1.5, tri(hz("C3"), 0.5))])
    return 0.35 * seq([(0, lead), (step * 3, top), (0, 0.9 * bass)])


def win_fanfare():
    step = BEAT / 3
    lead = arp([hz(n) for n in ["G4", "C5", "E5", "G4", "C5", "E5"]], step, step * 0.9, duty=0.5, tau=0.12)
    top = pulse(vibrato(hz("G5"), 0.4, 6, 0.008, 0.2), 0.4, 0.25) * adsr(0.4, 0.01, 0.2, 0.7, 0.05)
    last = pulse(vibrato(hz("C6"), 1.4, 6, 0.01, 0.25), 1.4, 0.5) * adsr(1.4, 0.01, 0.4, 0.7, 0.5)
    harm = pulse(vibrato(hz("E5"), 1.4, 6, 0.01, 0.25), 1.4, 0.25) * adsr(1.4, 0.01, 0.4, 0.7, 0.5)
    bass = seq([(i * BEAT, tri(hz(n), BEAT * 0.8) * adsr(BEAT * 0.8, 0.004, 0.2, 0.7, 0.05))
                for i, n in enumerate(["C3", "G2", "C3", "E3", "C3"])])
    roll = seq([(i * BEAT / 4, 0.3 * (0.5 + i / 16) * snare()) for i in range(8)])
    t_last = step * 6 + 0.4
    return 0.38 * seq([(0, lead), (step * 6, top), (t_last, last), (t_last, 0.6 * harm),
                       (0, bass), (0, roll), (t_last, 0.7 * kick()), (t_last, crash())])


def lose_sting():
    notes = ["A4", "G4", "E4", "C4", "A3"]
    parts = []
    for i, n in enumerate(notes):
        dur = 0.35 if i < len(notes) - 1 else 1.4
        t = t_of(dur)
        f = hz(n) * (1 - 0.03 * t / dur)
        parts.append((i * 0.3, pulse(f, dur, 0.5) * adsr(dur, 0.01, 0.2, 0.6, 0.15) * (0.8 + 0.2 * np.sin(2 * np.pi * 4 * t))))
    parts.append((0, 0.8 * tri(hz("A2"), 2.6) * adsr(2.6, 0.01, 1.0, 0.5, 1.0)))
    return 0.35 * seq(parts)


# ----------------------------------------------------------------- mixer ---
class Mix:
    def __init__(self, seconds):
        self.buf = np.zeros((n_of(seconds), 2))
        self.cues = []

    def add(self, t, sig, gain=1.0, pan=0.0):
        i = n_of(t)
        end = i + len(sig)
        if end > len(self.buf):
            self.buf = np.vstack([self.buf, np.zeros((end - len(self.buf) + SR, 2))])
        ang = (pan + 1) * np.pi / 4
        self.buf[i:end, 0] += sig * gain * np.cos(ang)
        self.buf[i:end, 1] += sig * gain * np.sin(ang)

    def cue(self, t, text):
        self.cues.append((t, text))

    def write(self, name):
        x = self.buf
        nz = np.nonzero(np.abs(x).max(axis=1) > 1e-4)[0]
        x = x[: nz[-1] + n_of(0.5)] if len(nz) else x
        x = np.stack([np.convolve(x[:, c], [0.25, 0.5, 0.25], mode="same") for c in (0, 1)], axis=1)
        x = x / np.abs(x).max()
        x = np.tanh(1.4 * x) / np.tanh(1.4) * 0.89  # gentle glue, peak about -1 dBFS
        pcm = (x * 32767).astype("<i2")
        with wave.open(os.path.join(OUT_DIR, name), "wb") as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        return len(x) / SR


def groove(mix, t0, bars, doubled=(), layer_from=None, layer_bars=()):
    """The base track: kick on 1 and 3, snare on 2 and 4, 8th hats (16ths in a doubled
    bar), triangle oom-pah bass. layer_from (absolute seconds) starts the crescendo layer."""
    for b in range(bars):
        tb = t0 + b * BAR
        for beat in range(4):
            tt = tb + beat * BEAT
            mix.add(tt, kick() if beat % 2 == 0 else snare(), GROOVE_GAIN)
            mix.add(tt, bass_note(BASS[b % 2][beat]), GROOVE_GAIN * 0.8)
        if b % 2 == 1:
            mix.add(tb + 3.5 * BEAT, kick(), GROOVE_GAIN * 0.8)
        if b % 4 == 3:  # marching snare pickup into the next phrase
            for k in range(4):
                mix.add(tb + (3 + k / 4) * BEAT, snare(), GROOVE_GAIN * (0.25 + 0.1 * k))
        sub = 4 if b in doubled else 2
        for k in range(4 * sub):
            mix.add(tb + k * BEAT / sub, hat(open_=(k % sub == sub - 1 and sub == 2)), GROOVE_GAIN)
        if b in layer_bars and layer_from is not None:
            for beat in range(4):
                tt = tb + beat * BEAT
                level = min(1.0, max(0.0, (tt - layer_from) / (LAYER_FADE_BEATS * BEAT) + 1 / LAYER_FADE_BEATS))
                f = LAYER_NOTES[beat]
                for k, g in enumerate((f, f * 2)):
                    d = BEAT / 2 * 0.9
                    mix.add(tt + k * BEAT / 2, pulse(g, d, 0.5) * adsr(d, 0.005, 0.1, 0.5, 0.03),
                            LAYER_GAIN * level, -0.3 if k else 0.3)


# ------------------------------------------------------------ the fight ---
class Band:
    def __init__(self, mix, ground, stacked=None):
        self.mix, self.ground, self.stacked = mix, list(ground), dict(stacked or {})
        self.fallen = set()
        self.chords = 0

    def play(self, t, col, hero, doubled):
        f = HEROES[hero]["freq"]
        self.mix.add(t, voice(hero, f), 1.0, COLUMN_PAN[col])
        if doubled:
            self.mix.add(t, voice(hero, f * DOUBLE_RATIO), DOUBLE_GAIN, COLUMN_PAN[col])

    def chord(self, t, name, first, second, doubled, stagger=0.0):
        """first/second: (column, hero). The first player's note is replayed so both ring."""
        fc, fh = first
        sc, sh = second
        self.play(t, fc, fh, doubled)
        pan = (COLUMN_PAN[fc] + COLUMN_PAN[sc]) / 2
        boost = 1.25 if doubled else 1.0
        self.mix.add(t + STING_DELAY + stagger, chord_sting(HEROES[fh]["freq"], HEROES[sh]["freq"]), boost, pan)
        effect = CHORDS[name][2]
        fx_pan = ENEMY_PAN if effect in ("strike", "drain_all", "strike_ward", "stall") else -0.2
        self.mix.add(t + STING_DELAY + stagger + FX_DELAY, CHORD_FX[effect](), boost, fx_pan)
        self.chords += 1


def at(t0, bar, beat):
    return t0 + bar * BAR + beat * BEAT


def render_fight():
    mix = Mix(45)

    # Fight 1: A swarm of Wisps. Starting line from config harmony.first_fight_line.
    t0 = 0.3
    band = Band(mix, ["bell", "horn", "viol", "drummer"])
    groove(mix, t0, bars=5)
    mix.cue(t0, "FIGHT 1, A swarm of Wisps. Title sting, march groove starts (1 bar alone)")
    mix.add(t0, title_sting(["A4", "C5", "E5", "A5"], "A2"), 1.0)
    mix.cue(at(t0, 1, 0), "Line plays Bell, Horn, Viol, Drummer: one musician per beat, left to right")
    for bar in range(1, 5):
        for beat, hero in enumerate(band.ground):
            tt = at(t0, bar, beat)
            band.play(tt, beat, hero, False)
            if hero == "horn":
                mix.add(tt + 0.05, fx_strike(False), 1.0, ENEMY_PAN)
            if beat == 3:
                band.chord(tt, "DIRGE", (2, "viol"), (3, "drummer"), False)
        if bar == 1:
            mix.cue(at(t0, 1, 3), "DIRGE (Viol + Drummer) on beat 4: both notes, chord arpeggio, three thuds (hits every wisp)")
        # wisps attack the front musician (column 4, Drummer); the Drummer's Guard adds ward from bar 1
        ta = at(t0, bar, 1.5)
        mix.add(ta, wisp_attack(), 1.0, ENEMY_PAN)
        if bar == 1:
            mix.add(ta + 0.1, hurt(HEROES["drummer"]["freq"]), 1.0, COLUMN_PAN[3])
            mix.cue(ta, "Wisp zaps the front musician: Drummer's note sours (hurt)")
        else:
            mix.add(ta + 0.1, ward_block(), 1.0, COLUMN_PAN[3])
            if bar == 2:
                mix.cue(ta, "Wisp zap blocked by ward: metallic tink")
    tt = at(t0, 3, 3) + 0.3
    mix.add(tt, enemy_poof(), 1.0, ENEMY_PAN)
    mix.add(tt + 0.09, enemy_poof(), 0.8, ENEMY_PAN + 0.1)
    mix.cue(tt, "Two wisps pop")
    tt = at(t0, 4, 3) + 0.3
    mix.add(tt, enemy_poof(), 1.0, ENEMY_PAN)
    mix.cue(tt, "Last wisp pops")
    tj = at(t0, 5, 0)
    mix.add(tj, cleared_jingle(), 1.0)
    mix.cue(tj, "Fight cleared jingle. Clock pauses: no groove between fights")

    # Camp: reward pick, then reorder and stack.
    tc = tj + 1.7
    mix.cue(tc, "CAMP. Reward cards: hover, hover, pick the Cantor (its note previews)")
    mix.add(tc + 0.2, blip(hz("E6")), 1.0, -0.3)
    mix.add(tc + 0.7, blip(hz("E6")), 1.0, 0.3)
    mix.add(tc + 1.1, chirp(hz("C6"), hz("G6"), 0.06), 1.0, 0.3)
    mix.add(tc + 1.15, voice("cantor", HEROES["cantor"]["freq"]), 0.7, 0.3)
    mix.cue(tc + 1.9, "Reorder: drag Drummer to column 2 (pick up chirp, drop chirp)")
    mix.add(tc + 1.9, chirp(600, 950), 1.0, COLUMN_PAN[3])
    mix.add(tc + 2.35, chirp(950, 500, 0.06), 1.0, COLUMN_PAN[1])
    mix.cue(tc + 2.8, "Stack the Cantor behind the Horn (column 3)")
    mix.add(tc + 2.8, chirp(600, 950), 1.0, 0.6)
    mix.add(tc + 3.25, chirp(950, 500, 0.06), 1.0, COLUMN_PAN[2])
    mix.add(tc + 3.8, blip(hz("G5"), 0.04) + 0.0, 1.0)
    mix.add(tc + 3.84, blip(hz("C6"), 0.05), 1.0)
    mix.cue(tc + 3.8, "Continue")

    # Fight 2: The Brute. Line Bell, Drummer, Horn(+Cantor stacked), Viol.
    t2 = tc + 4.5
    band = Band(mix, ["bell", "drummer", "horn", "viol"], {2: "cantor"})
    doubled = {3, 7}
    layer_start = at(t2, 5, 0)
    groove(mix, t2, bars=9, doubled=doubled, layer_from=layer_start, layer_bars=range(5, 9))
    mix.add(t2, title_sting(["A3", "C4", "D#4", "A4"], "A1"), 1.1)
    mix.cue(t2, "FIGHT 2, The Brute. Darker title sting")
    mix.cue(at(t2, 1, 1), "REQUIEM WARD (Bell + Drummer) on beat 2: shimmer (ward) and rising blips (heal)")
    mix.cue(at(t2, 1, 2), "Beat 3: THUNDER (Drummer + Horn) big hit, then the stacked Cantor sings and ANTHEM (Horn + Cantor) fires")
    taps = {2: at(t2, 2, 2.6), 6: at(t2, 6, 1.6)}
    brute_hits = {2: "block", 4: "block", 6: "fall"}
    for bar in range(1, 9):
        dbl = bar in doubled
        if dbl:
            mix.add(at(t2, bar, 0), crash(), 1.0)
            mix.cue(at(t2, bar, 0), "DOUBLED BAR: crash, every note gets an octave voice, 16th hats"
                    + (", crescendo layer on" if bar >= 5 else ""))
        for beat, hero in enumerate(band.ground):
            tt = at(t2, bar, beat)
            if beat in band.fallen:
                continue  # a rest: the column stays, the bar never shortens
            band.play(tt, beat, hero, dbl)
            if hero == "horn":
                mix.add(tt + 0.05, fx_strike(False), 1.0, ENEMY_PAN)
            if beat == 1:
                band.chord(tt, "REQUIEM WARD", (0, "bell"), (1, "drummer"), dbl)
            if beat == 2:
                band.chord(tt, "THUNDER", (1, "drummer"), (2, "horn"), dbl)
                band.play(tt, 2, "cantor", dbl)
                band.chord(tt, "ANTHEM", (2, "horn"), (2, "cantor"), dbl, stagger=STACK_STAGGER)
                if bar == 8:
                    mix.add(tt + 0.45, enemy_poof(low=True), 1.4, ENEMY_PAN)
                    mix.cue(tt + 0.45, "THUNDER finishes the Brute: low pop")
                    break
            if bar == 8 and beat == 2:
                break
        if band.chords == 3 and bar == 1:
            mix.add(at(t2, 1, 2) + 0.45, baton_ready(), 1.0, 0.0)
            mix.cue(at(t2, 1, 2) + 0.45, "3 chords: baton charged, sparkle")
        if bar == 4:
            mix.add(at(t2, 4, 2) + 0.5, baton_ready(), 1.0, 0.0)
            mix.cue(at(t2, 4, 2) + 0.5, "Baton charged again. 12 chords so far: crescendo layer fades in from the next bar")
        if bar in taps:
            mix.add(taps[bar], baton_tap(), 1.0, 0.0)
            mix.cue(taps[bar], "Baton tap (off the beat): swish, the next bar is doubled")
        if bar in brute_hits:
            tb = at(t2, bar, 3.25)
            mix.add(tb, brute_attack(), 1.0, ENEMY_PAN)
            land = tb + BRUTE_WINDUP
            if brute_hits[bar] == "block":
                mix.add(land + 0.02, ward_block(), 1.2, COLUMN_PAN[3])
                if bar == 2:
                    mix.cue(tb, "Brute winds up and slams the front Viol: ward blocks it")
            else:
                mix.add(land + 0.02, hurt(HEROES["viol"]["freq"]), 1.2, COLUMN_PAN[3])
                mix.add(land + 0.15, musician_falls(HEROES["viol"]["freq"]), 1.0, COLUMN_PAN[3])
                band.fallen.add(3)
                mix.cue(tb, "Brute breaks through: the Viol falls (slide down). Beat 4 is a rest from now on")
    tw = at(t2, 9, 0)
    mix.add(tw, win_fanfare(), 1.0)
    mix.cue(tw, "Win fanfare (in the game this follows fight 3)")
    return mix


def render_voices():
    mix = Mix(80)
    t = 0.3
    mix.cue(t, "MUSICIANS: each note, then its baton-doubled version (octave voice added)")
    for col, (hero, data) in enumerate(HEROES.items()):
        mix.add(t, voice(hero, data["freq"]), 1.0)
        mix.add(t + 0.7, voice(hero, data["freq"]), 1.0)
        mix.add(t + 0.7, voice(hero, data["freq"] * DOUBLE_RATIO), DOUBLE_GAIN)
        mix.cue(t, f"{hero} ({data['freq']:g} Hz)")
        t += 1.5
    t += 0.5
    mix.cue(t, "CHORDS: first musician, then the second on the next beat with the chord")
    for name, (a, b, _) in CHORDS.items():
        band = Band(mix, [a, b])
        band.play(t, 1, a, False)
        band.play(t + BEAT, 2, b, False)
        band.chord(t + BEAT, name, (1, a), (2, b), False)
        mix.cue(t, f"{name} ({a} + {b})")
        t += 2.0
    t += 0.3
    events = [
        ("Baton charged", lambda: baton_ready(), 1.0),
        ("Baton tap", lambda: baton_tap(), 0.8),
        ("Doubled-bar crash", lambda: crash(), 1.2),
        ("Wisp attack", lambda: wisp_attack(), 0.8),
        ("Brute attack", lambda: brute_attack(), 1.0),
        ("Ward block", lambda: ward_block(), 0.8),
        ("Musician hurt (Horn)", lambda: hurt(HEROES["horn"]["freq"]), 0.8),
        ("Enemy pops (wisp, then brute)", lambda: seq([(0, enemy_poof()), (0.6, enemy_poof(True))]), 1.4),
        ("Musician falls (Viol)", lambda: musician_falls(HEROES["viol"]["freq"]), 1.3),
        ("UI: hover, pick up, drop, continue", lambda: seq([(0, blip(hz("E6"))), (0.3, chirp(600, 950)),
                                                           (0.65, chirp(950, 500, 0.06)), (1.0, blip(hz("G5"), 0.04)),
                                                           (1.04, blip(hz("C6"), 0.05))]), 1.4),
        ("Fight title stings (wisps, brute)", lambda: seq([(0, title_sting(["A4", "C5", "E5", "A5"], "A2")),
                                                          (1.0, title_sting(["A3", "C4", "D#4", "A4"], "A1"))]), 2.0),
        ("Fight cleared", lambda: cleared_jingle(), 1.6),
        ("Win fanfare", lambda: win_fanfare(), 3.2),
        ("Lose sting", lambda: lose_sting(), 3.0),
    ]
    mix.cue(t, "EVENTS")
    for label, make, gap in events:
        mix.add(t, make(), 1.0, 0.0)
        mix.cue(t, label)
        t += gap
    t += 0.5
    mix.cue(t, "GROOVE: 2 bars alone, 2 bars with the crescendo layer, 1 doubled bar")
    layer_from = t + 2 * BAR
    groove(mix, t, bars=5, doubled={4}, layer_from=layer_from - (LAYER_FADE_BEATS - 1) * BEAT, layer_bars=range(2, 5))
    mix.add(t + 4 * BAR, crash(), 1.0)
    return mix


def mmss(t):
    return f"{int(t // 60)}:{t % 60:04.1f}"


def main():
    fight = render_fight()
    fight_len = fight.write("fight.wav")
    voices = render_voices()
    voices_len = voices.write("voices.wav")
    lines = ["<!-- PROTOTYPE - NOT FOR PRODUCTION -->", "# Audio sample cues", "",
             "Generated by `render.py`; times are where each event starts.", "",
             f"## fight.wav ({fight_len:.1f} s)", "", "| Time | What you hear |", "|---|---|"]
    lines += [f"| {mmss(t)} | {txt} |" for t, txt in sorted(fight.cues, key=lambda c: c[0])]
    lines += ["", f"## voices.wav ({voices_len:.1f} s)", "", "| Time | What you hear |", "|---|---|"]
    lines += [f"| {mmss(t)} | {txt} |" for t, txt in sorted(voices.cues, key=lambda c: c[0])]
    with open(os.path.join(OUT_DIR, "cues.md"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")
    print(f"fight.wav {fight_len:.1f}s, voices.wav {voices_len:.1f}s, cues.md")


if __name__ == "__main__":
    main()
