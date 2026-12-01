# Story 004: Fights, win/lose and restart

> **Epic**: The Procession
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: L
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 4

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Features item 4 and Goal & fail state:*

- [ ] A run is 3 fights; clearing all 3 shows a win screen
- [ ] 2 enemy types (Wisp, Brute) with data-driven HP, damage and attack cadence on the 4-beat bar
- [ ] Enemy HP and damage scale per fight (x1, x1.35/1.15, x1.6/1.25 as in the prototype)
- [ ] The whole band falling shows a loss screen
- [ ] A one-tap restart starts a fresh run from either end screen
- [ ] Fight 2 is lost by the starting order unless the player reorders
- [ ] Fight flow runs: fight, result, camp (reorder and reward), next fight

---

## Implementation Notes

Starting values in `prototypes/procession-concept/REPORT.md` (Wisp 30 HP / 2 dmg per bar, Brute 160 HP / 16 dmg per bar, ward cap 20). Balance is left deliberately rough per the brief.

---

## Out of Scope

- Story 005: the reorder screen itself
- Story 006: the reward pick
- Mourning King and 6-march runs (Out of scope in the brief)

---

## Files

- src/core/fight.gd
- src/core/run_state.gd
- src/data/enemy_def.gd
- src/ui/end_screen.gd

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

- Depends on: `production/epics/the-procession/story-002-the-line.md`, `story-003-harmony-table.md`
- Unlocks: `story-005-reorder.md`, `story-006-chord-hero-reward.md`
