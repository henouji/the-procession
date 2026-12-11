# Story 001: First-slice ensemble roster

> **Epic**: Ensembles
> **Status**: Blocked — BLOCKED: hero identity mapping and roster availability are undecided
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Build step**: thin — Ensemble set bonuses
> **Manifest Version**: N/A (minimal — no control manifest)

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Your systems: Ensemble set bonuses; Hero roster and ensemble set bonuses; Core loop
**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)
**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)
**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

## Acceptance Criteria

- [ ] The player can field the Pianist and Violinist together.
- [ ] The player can field the Trumpeter, Violinist, Guitarist and Bassist together in the four-column line.
- [ ] The same Violinist character is eligible for both recipes.
- [ ] The existing between-fight reward and player-selected switching rules support assembling these lineups.
- [ ] Matching duplicates use the shared-health stack rules and do not consume additional hero columns.

## Implementation Notes

Resolve existing Violist/Hornist mapping, other existing heroes, starting line and reward availability before implementation. Preserve the existing cast until that decision is made; do not silently replace it.

## Out of Scope

- Ensemble detection, buffs and music.
- Jazz, Brass and Rock recipes; balance tuning.

## Files

Planned areas, subject to the identity decision: `data/heroes/`, `data/config.json`, `src/core/reward.gd`, `src/core/run_state.gd`, `src/ui/reward_screen.gd`, and `tests/unit/core/reward_stack_test.gd`.

## QA Test Cases

N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.

## Test Evidence

**Story Type**: Integration
**Required evidence**: Automated tests are advisory at `qa.level: minimal`; retain screenshots of any UI screens changed and observe the feature in the running game.
**Status**: [ ] Not yet created

## Dependencies

- Depends on: `production/epics/the-procession/story-019-hero-stacks-and-switching.md`
- Unlocks: `production/epics/ensembles/story-002-ensemble-passives.md`
