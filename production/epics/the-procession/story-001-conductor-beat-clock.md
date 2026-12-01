# Story 001: Conductor beat clock

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 1

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal). Check `docs/engine-reference/godot/` for audio playback-position and latency APIs; web export audio is unverified.

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Features item 1 and Goal & fail state:*

- [ ] One Conductor emits a beat signal at 120 BPM in a 4-beat bar, driven by a looping base track's playback position
- [ ] Every other system subscribes to the beat signal; none keeps its own time
- [ ] The bar counter and beat index (0-3) are exposed with the downbeat flagged
- [ ] Pause and resume re-sync the clock without drift or a double beat
- [ ] BPM and bar length come from the data file, not literals
- [ ] A visual-offset value compensates for output latency (default 0)

---

## Implementation Notes

Derive the beat from the audio stream's playback position, not a frame timer (the prototype used a plain timer, which is not enough for sync). A placeholder base loop is fine.

---

## Out of Scope

- Story 002: what happens on each beat
- Story 007: the baton's downbeat snap

---

## Files

- src/core/conductor.gd
- data/config.json
- data/config-notes.md
- project.godot (autoload entry)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: waived at `qa.level: minimal`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `story-002-the-line.md`

---

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 6/6 passing (no deferred items)
**Deviations**: None
**Test Evidence**: waived at qa.level minimal; headless run logs in production/qa/evidence/story-001-conductor-beat-clock/
**Reviewed by**: self, no independent review

## Calls beyond the design
- Conductor is an autoload (`project.godot`) · kept 2026-12-02
- `visual_offset_ms` in ms, positive delays beats (`data/config.json`) · kept 2026-12-02
- First downbeat fires on the first poll (`src/core/conductor.gd`) · kept 2026-12-02
- Beat grid = loop length / beats_per_bar · kept 2026-12-02
- Beats polled per frame, up to 1 frame late · kept 2026-12-02
- Beats replayed after a stall fire back-to-back, no flag · kept 2026-12-02
- Missing config asserts, no fallback · kept 2026-12-02
- Pause via pause_clock/resume_clock, not tree pause · kept 2026-12-02
- Audio on the Master bus · kept 2026-12-02
- Placeholder tick constants stay in code (`src/core/conductor.gd`) · kept 2026-12-02
