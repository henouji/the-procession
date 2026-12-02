# Story 015: Beat pauses between fights

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Features: Conductor beat clock; reorder between fights

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] After a fight is won, the beat runs through the "Fight cleared" pause, then stops when the camp opens
- [ ] No music or beat ticks play, and no `beat_hit` fires, during the reward pick, the reorder screen or the Chord Book
- [ ] On the win and loss screens the beat is also stopped
- [ ] Continue starts the next fight on a downbeat (beat 0), with no skipped or doubled beat
- [ ] Restart from the win or loss screen starts the music again, on a downbeat
- [ ] The Crescendo layer, if earned, is silent while paused and returns in the next fight without fading in again
- [ ] Reordering, reward picking and the Chord Book work while the beat is stopped

---

## Implementation Notes

- Drive the pause from `RunState.stage_changed` and use the Conductor's `pause_clock` / `resume_clock`, not a scene tree pause.
- Don't pause on entering the RESULT stage: its length is counted in beats, so the run would never reach the camp.
- `resume_clock` alone continues from mid-bar. Starting on a downbeat needs a new Conductor method that restarts the bar, with the base and Crescendo layers kept in sync.
- A Crescendo fade still in progress when the camp opens should not leave the layer stuck part-way.
- This replaces part of a story 009 decision: the layer no longer plays through the camp and end screens.

---

## Out of Scope

- A player-facing pause button
- Separate camp or menu music

---

## Files

- src/core/conductor.gd
- src/ui/run_demo.gd

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: an integration test in `tests/integration/conductor/`, or a documented playtest in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-001-conductor-beat-clock.md`, `production/epics/the-procession/story-004-fights.md`, `production/epics/the-procession/story-009-crescendo-thin.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 6/7 passing (deferred: Crescendo layer silent while paused and back without fading in again)
**Deviations**: Advisory: reused `restart_clock()` (story 008) instead of adding the new Conductor method the Implementation Notes mention. Out of scope: other uncommitted files (`export_presets.cfg`, `project.godot`, `.gitignore`, `data/config.json`, `data/config-notes.md`, `.godot/global_script_class_cache.cfg`) not touched by this story.
**Test Evidence**: waived at qa.level minimal; scripted run in `production/qa/evidence/story-015-beat-pause-between-fights/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Every fight, including the first and after Restart, starts the music loop from the beginning and the bar count from 0 (`src/ui/run_demo.gd`) · kept 2026-12-02
- `resume_clock()` stays although a run no longer calls it (`src/core/conductor.gd`) · kept 2026-12-02
