<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Procession audio sample (chiptune)

**Asked for:** "create an audio sample for the gameplay" (2026-12-02). Chosen: a rendered WAV of
a scripted fight, chiptune voices.

## Hypothesis
If each musician has its own chiptune voice (not the game's current plain sine beeps), then a
listener can tell which musician plays on each beat and hear when a chord fires and what it did,
by ear alone. The march should also feel like a rowdy band.

## Files
| File | What it is |
|---|---|
| `fight.wav` | ~38 s: Fight 1 (Wisps), Camp (pick the Cantor, reorder, stack), Fight 2 (The Brute) with two baton-doubled bars, the crescendo layer, the Viol falling, and the win fanfare |
| `voices.wav` | ~53 s: every musician (plain, then baton-doubled), all 5 chords, each event sound, and the groove with and without the crescendo layer |
| `rock.wav` | ~15 s: 138 BPM A/B reference with sampled Gretsch drums and steel-string guitar; the bass is still a generated placeholder |
| `cues.md` | Timestamped notes for the chiptune samples and a short rock cue guide |
| `render.py` | Renders the chiptune fight and voice samples |
| `render_rock.py` | Renders the separate rock-style A/B sample from the local samples in `assets/` |
| `assets/SOURCES.txt` | Sample sources and license notes |

## How to run
Open `fight.wav` first, with `cues.md` beside it. To change a sound, edit `render.py` and run
`python -I render.py` from this folder (needs numpy only). The output is deterministic (seed 1).
Run `python -I render_rock.py` to regenerate `rock.wav` (needs numpy and soundfile; samples are
already included locally, so rendering does not download anything).

## Sound palette
| Musician | Pitch (from `data/heroes`) | Voice |
|---|---|---|
| Drummer | A2 110 Hz | Triangle timpani with a fast pitch drop and a noise skin hit |
| Hornist | E4 | 25% pulse that scoops up into the note, with late vibrato |
| Bell-ringer | A5 | Struck square plus overtone, echoed an 8th later |
| Violist | C4 | Bowed: slow attack, vibrato, triangle under a thin pulse |
| Lutenist | D4 | Thin 12.5% pulse pluck, strummed octave |
| Flutist | G5 | Triangle with breath noise and vibrato |
| Cantor | G3 | "Ah" voice: pulse-width wobble and vibrato |

These follow the game's rules: a chord fires on the second player's beat, the first player's
note replays so both ring, then a fast arpeggio of the pair, then the effect sound (hit, three
thuds for hit-all, shimmer for ward, rising blips for heal, a sagging wobble for stall). The
baton adds an octave voice to every note (`amplified_freq_ratio` 2.0). The crescendo layer is
`crescendo.layer_notes_hz`, fading in over 4 beats. Columns are panned left to right as on
screen, and enemies sit on the right.

## Liberties (not the game's current behaviour)
- The base track is a full chip march (kick, snare, hats, oom-pah bass). The game has a tick loop.
- Enemy attack and death timings are hand-placed, not simulated.
- Fight 1 never charges the baton, to keep the first fight easy to follow.
- The win fanfare plays after Fight 2. In the game it follows Fight 3.
- New sounds the game does not make yet: chord arpeggio, effect sounds, enemy and UI sounds,
  stings and jingles.

## Status
Ported into the game by story-018-chiptune-audio (2026-12-03); the game's sounds now live in
`data/config.json` `audio`. This folder stays as the reference. Was: in progress. Not listened to by anyone yet: balance was checked by measurement only
(musicians about 2 dB over the groove, peak -1 dBFS, no clipping).

## Findings
_To fill in after listening: can you name each musician by ear, hear which pair made each chord
in Fight 2's three-chord bars, and does the march feel like a band?_
