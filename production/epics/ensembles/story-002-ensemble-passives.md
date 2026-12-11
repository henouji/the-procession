# Story 002: Ensemble recognition and passives

> **Epic**: Ensembles
> **Status**: Blocked — BLOCKED: roster identities and passive effect details are undecided
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Build step**: thin — Ensemble set bonuses
> **Manifest Version**: N/A (minimal — no control manifest)

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Your systems: Ensemble set bonuses; Hero roster and ensemble set bonuses
**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)
**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)
**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

## Acceptance Criteria

- [ ] At fight start, the Duo activates only when Pianist and Violinist are fielded; the other two columns may hold other heroes.
- [ ] At fight start, the Mariachi-inspired ensemble activates only when all four specified members are fielded.
- [ ] Swapping the order of the same fielded members does not change set activation; neighbour chords still depend on adjacency.
- [ ] A set bonus remains active for the fight when a required member falls; a different lineup is evaluated for the next fight.
- [ ] When a neighbour chord fires with Counterpoint active, the most-wounded hero is healed.
- [ ] When a neighbour chord deals damage with Fanfare active, that damage is increased.
- [ ] A matching-duplicate stack is one hero column and does not add another ensemble member.

## Implementation Notes

Before implementation, decide provisional effect amounts, tie-breaking for equally wounded heroes, and the interaction between Fanfare and baton amplification. Decide how the active set and passive are communicated; add any resulting UI criteria only after that decision.

## Out of Scope

- Ensemble music and final balance tuning.
- Jazz, Brass and Rock recipes.

## Files

Planned areas, subject to design: `src/core/run_state.gd`, `src/core/harmony_table.gd`, `src/core/line.gd`, `data/`, and focused tests under `tests/unit/core/`.

## QA Test Cases

N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.

## Test Evidence

**Story Type**: Integration
**Required evidence**: Automated tests are advisory at `qa.level: minimal`; observe player-visible behavior in the running game and retain evidence.
**Status**: [ ] Not yet created

## Dependencies

- Depends on: `production/epics/ensembles/story-001-first-slice-roster.md`, `production/epics/the-procession/story-003-harmony-table.md`
- Unlocks: `production/epics/ensembles/story-003-placeholder-arrangements.md`
