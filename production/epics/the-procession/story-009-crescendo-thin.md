# Story 009: Crescendo, thin

> **Epic**: The Procession
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S
> **Build step**: thin — Crescendo
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:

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

---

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
