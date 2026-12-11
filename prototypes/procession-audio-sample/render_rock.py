# PROTOTYPE - NOT FOR PRODUCTION
"""Renders sampled drums and steel-string guitar over a placeholder bass."""

import os
import wave

import numpy as np
import soundfile as sf


SR = 48000
SEED = 11
BPM = 138.0
BEAT = 60.0 / BPM
BAR = 4 * BEAT
OUT_DIR = os.path.dirname(os.path.abspath(__file__))
ASSET_DIR = os.path.join(OUT_DIR, "assets")
GUITAR_DIR = os.path.join(ASSET_DIR, "meta-steel-guitar")
DRUM_DIR = os.path.join(ASSET_DIR, "open-samples-gretsch")
rng = np.random.default_rng(SEED)
_sample_cache = {}

GUITAR_SAMPLES = {
    "A2": "INSGuitarSteel_StringA_Vel03_A2_01.ogg",
    "E3": "INSGuitarSteel_StringD_Vel03_E3_01.ogg",
    "A3": "INSGuitarSteel_StringG_Vel03_A3_01.ogg",
    "E4": "INSGuitarSteel_StringHighE_Vel03_E4_01.ogg",
    "F2": "INSGuitarSteel_StringLowE_Vel03_F2_01.ogg",
    "C3": "INSGuitarSteel_StringA_Vel03_C3_01.ogg",
    "F3": "INSGuitarSteel_StringD_Vel03_F3_01.ogg",
    "G3": "INSGuitarSteel_StringG_Vel03_G3_01.ogg",
    "C4": "INSGuitarSteel_StringB_Vel03_C4_01.ogg",
    "G2": "INSGuitarSteel_StringLowE_Vel03_G2_01.ogg",
    "D3": "INSGuitarSteel_StringD_Vel03_D3_01.ogg",
    "B3": "INSGuitarSteel_StringB_Vel03_B3_01.ogg",
}

ROCK_CHORDS = [
    ("A2", "E3", "A3", "E4"),
    ("F2", "C3", "F3", "A3"),
    ("C3", "G3", "C4", "E4"),
    ("G2", "D3", "G3", "B3"),
]
BASS_PATTERNS = [
    (55.0, 82.41, 55.0, 82.41),
    (43.65, 65.41, 43.65, 65.41),
    (65.41, 98.0, 65.41, 98.0),
    (49.0, 73.42, 49.0, 73.42),
]


def frames(duration):
    return max(1, int(round(duration * SR)))


def time(duration):
    return np.arange(frames(duration)) / SR


def decay(duration, tau):
    t = time(duration)
    return np.exp(-t / tau) * np.clip((duration - t) / 0.015, 0.0, 1.0)


def adsr(duration, attack=0.01, decay_time=0.12, sustain=0.7, release=0.08):
    t = time(duration)
    envelope = np.where(
        t < attack,
        t / max(attack, 1e-6),
        sustain + (1.0 - sustain) * np.exp(-(t - attack) / max(decay_time, 1e-6)),
    )
    return envelope * np.clip((duration - t) / max(release, 1e-6), 0.0, 1.0)


def sample(path, duration):
    key = (path, duration)
    if key not in _sample_cache:
        audio, sample_rate = sf.read(path, dtype="float32", always_2d=True)
        if sample_rate != SR:
            raise ValueError(f"{path} has sample rate {sample_rate}; expected {SR}")
        _sample_cache[key] = audio[:frames(duration)]
    return _sample_cache[key]


def kick():
    return sample(os.path.join(DRUM_DIR, "kick.wav"), 0.32)


def snare():
    return sample(os.path.join(DRUM_DIR, "snare.wav"), 0.32)


def hat(open_hat=False):
    filename = "ride.wav" if open_hat else "hihat_closed.wav"
    duration = 0.2 if open_hat else 0.08
    return sample(os.path.join(DRUM_DIR, filename), duration)


def bass(frequency, duration=0.42):
    t = time(duration)
    phase = np.cumsum(np.full(frames(duration), frequency)) / SR
    wave = np.sin(2 * np.pi * phase) + 0.22 * np.sin(4 * np.pi * phase)
    return wave * adsr(duration, 0.008, 0.14, 0.78, 0.055)


def cymbal():
    return sample(os.path.join(DRUM_DIR, "crash.wav"), 1.1)


def rock_chord(notes, reverse=False):
    note_duration = 0.7
    duration = 0.76
    signal = np.zeros(frames(duration))
    strum = reversed(notes) if reverse else notes
    for index, note in enumerate(strum):
        source = sample(os.path.join(GUITAR_DIR, GUITAR_SAMPLES[note]), note_duration)
        mono = source.mean(axis=1)
        level = np.sqrt(np.mean(mono[:frames(0.35)] ** 2))
        mono = mono * (0.13 / max(float(level), 1e-5))
        driven = np.tanh(mono * 2.0) * 0.55
        release_start = max(0, len(driven) - frames(0.12))
        driven[release_start:] *= np.linspace(1.0, 0.0, len(driven) - release_start)
        offset = frames(index * 0.018)
        end = min(len(signal), offset + len(driven))
        signal[offset:end] += driven[:end - offset] * 0.6
    return signal


def place(dest, start, signal, gain=1.0, pan=0.0):
    offset = int(round(start * SR))
    if offset + len(signal) > len(dest):
        dest = np.pad(dest, ((0, offset + len(signal) - len(dest)), (0, 0)))
    end = offset + len(signal)
    if signal.ndim == 1 or signal.shape[1] == 1:
        mono = signal if signal.ndim == 1 else signal[:, 0]
        angle = (pan + 1.0) * np.pi / 4.0
        dest[offset:end, 0] += mono * gain * np.cos(angle)
        dest[offset:end, 1] += mono * gain * np.sin(angle)
    elif abs(pan) < 1e-6:
        dest[offset:end] += signal * gain
    else:
        dest[offset:end, 0] += signal[:, 0] * gain * max(0.0, 1.0 - pan)
        dest[offset:end, 1] += signal[:, 1] * gain * max(0.0, 1.0 + pan)
    return dest


def write(name, stereo):
    peak = np.abs(stereo).max()
    if peak > 0:
        stereo = stereo / peak * 0.89
    pcm = (stereo * 32767).astype("<i2")
    path = os.path.join(OUT_DIR, name)
    with wave.open(path, "wb") as output:
        output.setnchannels(2)
        output.setsampwidth(2)
        output.setframerate(SR)
        output.writeframes(pcm.tobytes())
    return len(stereo) / SR


def main():
    length = 16.0
    mix = np.zeros((frames(length), 2))
    start = 0.3

    # Opening cymbal crash and 8 four-beat bars.
    mix = place(mix, start, cymbal(), 0.8)
    for bar in range(8):
        bar_start = start + bar * BAR
        bass_notes = BASS_PATTERNS[bar % len(BASS_PATTERNS)]
        for beat in range(4):
            beat_start = bar_start + beat * BEAT
            if beat % 2 == 0:
                mix = place(mix, beat_start, kick(), 0.95)
            else:
                mix = place(mix, beat_start, snare(), 0.78)
            mix = place(mix, beat_start, bass(bass_notes[beat], BEAT * 0.72), 0.7)
        for eighth in range(8):
            hat_start = bar_start + eighth * BEAT / 2.0
            mix = place(mix, hat_start, hat(), 0.19 if eighth % 2 else 0.27)

        chord = ROCK_CHORDS[bar % len(ROCK_CHORDS)]
        strums = [
            (eighth * 0.5, eighth % 2 == 1, 0.98 if eighth % 2 == 0 else 0.72)
            for eighth in range(8)
        ]
        for beat, reverse, gain in strums:
            mix = place(
                mix,
                bar_start + beat * BEAT,
                rock_chord(chord, reverse),
                gain,
                pan=-0.25 if beat < 1.0 else 0.25,
            )

    # End with the same drum/guitar release as a simple band strike.
    tail = start + 8 * BAR
    mix = place(mix, tail, cymbal(), 0.65)
    mix = place(mix, tail, rock_chord(ROCK_CHORDS[0]), 0.85)

    duration = write("rock.wav", mix)
    print(f"rock.wav {duration:.1f}s")


if __name__ == "__main__":
    main()
