# Story 009: Crescendo, thin

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S
> **Build step**: thin — Crescendo
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Your systems: Crescendo

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Your systems (later, built at its simplest here):*

- [ ] A run-long meter rises by a fixed amount each time a chord fires
- [ ] The meter is shown on screen and persists across the 3 fights
- [ ] Reaching a threshold fades in one extra music layer, started in sync with the base loop
- [ ] The meter resets on a new run

---

## Implementation Notes

Wire it to the harmony signal and the Conductor; one layer, no colour change to the world. Thin stand-in only; story 011 builds it out.

---

## Out of Scope

- Story 011: full stems, colour returning to the world

---

## Files

- src/core/crescendo.gd
- src/ui/crescendo_meter.gd
- src/core/conductor.gd
- src/ui/run_demo.gd
- data/config.json
- data/config-notes.md

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: waived at `qa.level: minimal`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-003-harmony-table.md`
- Unlocks: `story-011-crescendo-built-out.md`

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 4/4 passing (none deferred)
**Deviations**: None
**Test Evidence**: waived at `qa.level: minimal`
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — meter empty at start, partly filled at the camp offer and reorder screens, full from fight 2 through fight 3 and behind the win screen, empty after restart (production/qa/evidence/story-009-crescendo-thin/r2-*.png)

## Calls beyond the design
- 1 meter point per chord, threshold 12 (`data/config.json`, `crescendo`) · kept 2026-12-02
- A chord in a baton-doubled bar counts once (`src/core/crescendo.gd`) · kept 2026-12-02
- The chord that kills the last enemy still counts, unlike the baton's charge (`src/core/crescendo.gd`) · kept 2026-12-02
- The count carries on past full (`src/core/crescendo.gd`) · kept 2026-12-02
- The layer fades in over 4 beats, keeps playing through camp and end screens, and is silenced at once on restart (`src/core/crescendo.gd`, `data/config.json`) · kept 2026-12-02
- Meter in the top-right corner, labelled "Crescendo", Bone fill (`data/config.json`, `src/ui/crescendo_meter.gd`) · kept 2026-12-02
- No extra cue when the meter fills (`src/ui/crescendo_meter.gd`) · kept 2026-12-02
- The win/loss screen covers the meter (`src/ui/crescendo_meter.gd`, layer 7) · kept 2026-12-02
- Placeholder layer: one decaying note per beat at 220, 329.63, 261.63, 329.63 Hz, volume 0.12 (`data/config.json`) · kept 2026-12-02
