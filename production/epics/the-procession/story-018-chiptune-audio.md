# Story 018: Chiptune audio

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-03

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Features: Conductor beat clock (looping base track); Harmony table (chord sound); Baton tap; Crescendo layer. Sound target: `prototypes/procession-audio-sample/` (fight.wav, voices.wav, README.md), chosen by the user 2026-12-02: "update also the game to use this".

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Sounds are generated at runtime as `AudioStreamWAV`. Panning uses runtime audio buses with `AudioEffectPanner`; web export uses stream playback (`audio/general/default_playback_type.web=0`), so bus effects apply there too.

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] Each musician plays its own chiptune voice (Drummer timpani, Hornist brassy pulse, Bell-ringer struck bell with echo, Violist bowed, Lutenist pluck, Flutist breathy, Cantor "ah"), still pitched from `HeroDef.freq`
- [ ] Musicians are panned by column, left to right as on screen
- [ ] The base loop is a chip march (kick, snare, hats, oom-pah bass), and beats stay on the loop's own grid with no drift
- [ ] The Crescendo layer is the pulse arpeggio of `crescendo.layer_notes_hz` and stays in sync with the base loop
- [ ] A chord replays the first player's note, then a fast arpeggio of the pair, then an effect sound chosen by the chord's effect (hit, hit-all thuds, ward shimmer, heal blips, stall wobble)
- [ ] In a baton-doubled bar every note also sounds an octave voice; the baton has a charged sparkle, a tap swish and a crash on the doubled bar's downbeat
- [ ] Enemy attacks have a sound per enemy (wisp zap, brute wind-up and thump); a hit fully absorbed by ward sounds a block, otherwise the struck musician's hurt sound
- [ ] Enemies falling and musicians falling each have a sound
- [ ] Each fight opens with a title sting on its first downbeat (darker when the fight has a heavy enemy); "Fight cleared", win and loss each have a jingle
- [ ] UI sounds: reward card hover and pick, reorder pick-up and drop, Continue
- [ ] Every gain, pan, timing and voice choice is read from `data/config.json` (`audio` section)

---

## Implementation Notes

- Port of `prototypes/procession-audio-sample/render.py` (rewritten to production standards, not copied).
- `GameAudio` replaces `NotePlayer`, which is deleted.
- Enemy attack sounds read `Line.ward` on `Fight.enemy_attacked`, which fires before `Line.take_hit`.

---

## Out of Scope

- 16th-note hats in a doubled bar (the base loop is fixed)
- Camp or menu music
- A volume or mute setting

---

## Files

- src/audio/chip_synth.gd (new)
- src/audio/game_audio.gd (new)
- src/core/conductor.gd
- src/core/note_player.gd (deleted)
- src/ui/run_demo.gd
- src/ui/chord_demo.gd (moved from NotePlayer to GameAudio)
- src/ui/reorder_screen.gd
- src/ui/reward_screen.gd
- data/config.json
- data/config-notes.md

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: a recording of the game's own audio output across a run, with frames, in `production/qa/evidence/story-018-chiptune-audio/`, plus the user's listening sign-off

**Status**: [x] Created and signed off 2026-12-03 — `production/qa/evidence/story-018-chiptune-audio/`, `production/qa/evidence/story-018-chiptune-audio-evidence.md`

**Run result**: OBSERVED — a winning run (3 fights, reward picks, a tap swap, baton taps, win) and a losing run, recorded from the game's own Master bus: `run-win.wav`, `run-loss.wav`, with `event-log.txt` (beats and events on the same clock), `analysis.txt`, screenshots, and the driver (`drive.gd.txt`). Measured: fights about -19 dBFS RMS; 14 samples at full scale across both runs (right-channel transients in the Brute fights; hundreds of thousands before `master_gain`); march silent in camp (-37 dBFS and below, UI sounds only); kick onsets 1-12 ms after `beat_hit` (median), no consistent drift. A still cannot show feel: whether each musician and chord reads by ear is the user's check.

**Startup cost** (measured): Conductor loops 190 ms, GameAudio fixed sounds 780 ms, whole run_demo ready 1.15 s, all before the first tap.

---

## Dependencies

- Depends on: `production/epics/the-procession/story-001-conductor-beat-clock.md`, `production/epics/the-procession/story-003-harmony-table.md`, `production/epics/the-procession/story-007-baton-tap.md`, `production/epics/the-procession/story-009-crescendo-thin.md`, `production/epics/the-procession/story-015-beat-pause-between-fights.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-03
**Criteria**: 11/11 passing (none deferred)
**Deviations**: Advisory: some synth-shaping values are fixed in code (`EDGE_SECONDS`, `VIBRATO_RAMP_SECONDS`, the chord arpeggio note pattern in `src/audio/chip_synth.gd`). Out of scope: `project.godot` and `design/game-brief.md` changed in the working tree and are not in `## Files`; `src/ui/line_view.gd` is story 016's work.
**Test Evidence**: `production/qa/evidence/story-018-chiptune-audio/`, sign-off `production/qa/evidence/story-018-chiptune-audio-evidence.md`; automated tests waived at qa.level minimal
**Reviewed by**: self, no independent review

## Calls beyond the design
- Everything plays at `master_gain` 0.3, with the Brute attack, enemy poof and hit-all thuds quieter than the sample; 14 full-scale samples remain in Brute fights (`data/config.json`) · kept 2026-12-03
- The march is a 2-bar loop without the sample's snare roll every 4th bar (`data/config.json` `audio.groove`) · kept 2026-12-03
- The Crescendo arpeggio plays centred, not bouncing left/right (`src/core/conductor.gd`); panned sounds use Godot's panner, which keeps the near side at full level (`src/audio/game_audio.gd`) · kept 2026-12-03
- Fixed sounds are rendered at startup, about 1.15 s before ready on desktop; web not measured · kept 2026-12-03
