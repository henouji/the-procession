# Story 003: Placeholder ensemble arrangements

> **Epic**: Ensembles
> **Status**: Blocked — BLOCKED: arrangement, fall-muting and Crescendo interaction are undecided
> **Layer**: Feature
> **Type**: Visual/Feel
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

- [ ] A complete Piano-Violin Duo plays its own placeholder ensemble arrangement instead of the base music during the fight.
- [ ] A complete Mariachi-inspired ensemble plays its own placeholder ensemble arrangement instead of the base music during the fight.
- [ ] When a required member falls, that hero's instrument track becomes silent and the remaining ensemble arrangement continues.
- [ ] A member falling does not remove the ensemble's passive bonus during that fight.
- [ ] A different lineup is evaluated for ensemble selection between fights.
- [ ] The beat clock and existing chord timing remain synchronized with the music.

## Implementation Notes

Resolve interaction with run-long Crescendo stems and sky, fall-muting timing, nonmember columns, track fallback and missing-audio reporting before implementation. Coordinate with Story 011 and preserve the Conductor's single clock; do not assume replacement music may restart or reset Crescendo.

## Out of Scope

- Finished original arrangements; see Story 004.
- Jazz, Brass and Rock arrangements.

## Files

Planned areas, subject to audio design: `src/core/conductor.gd`, `src/core/crescendo.gd`, `src/core/run_state.gd`, `src/audio/`, `data/config.json`, and focused tests under `tests/unit/core/`.

## QA Test Cases

N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: Observe the running game and retain a screenshot in `production/qa/evidence/`; retain a listening/sign-off record for both arrangements and instrument fall-outs. Automated tests are advisory at `qa.level: minimal`.
**Status**: [ ] Not yet created

## Dependencies

- Depends on: `production/epics/ensembles/story-002-ensemble-passives.md`, `production/epics/the-procession/story-011-crescendo-built-out.md`
- Unlocks: `production/epics/ensembles/story-004-finished-arrangements.md`
