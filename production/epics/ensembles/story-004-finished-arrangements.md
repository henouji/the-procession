# Story 004: Finished ensemble arrangements

> **Epic**: Ensembles
> **Status**: Blocked — BLOCKED: music direction, source and acceptance criteria are undecided
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: L
> **Build step**: deepen — Ensemble set bonuses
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

- [ ] The Piano-Violin Duo has a finished original arrangement in place of its placeholder.
- [ ] The Mariachi-inspired ensemble has a finished original arrangement in place of its placeholder.
- [ ] Each arrangement stays synchronized with the Conductor's beat clock.
- [ ] In the Duo arrangement, a fallen member's instrument track becomes silent while the remaining arrangement continues.
- [ ] In the Mariachi-inspired arrangement, a fallen member's instrument track becomes silent while the remaining arrangement continues.

## Implementation Notes

Agree on music direction, original source, ownership, deliverable format and listening acceptance before making this story Ready. Do not infer completion from placeholder playback.

## Out of Scope

- Additional ensemble styles.
- Music-theory knowledge as a player requirement.

## Files

Audio asset paths and any configuration changes are to be determined after music direction and source are approved.

## QA Test Cases

N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: Observe the running game, retain a screenshot in `production/qa/evidence/`, and retain listening/sign-off evidence for both arrangements.
**Status**: [ ] Not yet created

## Dependencies

- Depends on: `production/epics/ensembles/story-003-placeholder-arrangements.md`
- Unlocks: None
