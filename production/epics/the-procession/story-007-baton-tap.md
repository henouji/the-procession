# Story 007: Baton tap

> **Epic**: The Procession
> **Status**: In Progress
> **Layer**: Feature
> **Type**: Visual/Feel
> **Estimate**: M
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 5

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Features item 5, Controls and Avoid:*

- [ ] One tap anywhere during a fight snaps to the next downbeat and amplifies that bar
- [ ] No timing grade: no perfect/great/miss
- [ ] The baton glows (white core, hue halo, black keyline) when armed and when it fires
- [ ] The amplified bar is visibly and audibly distinct
- [ ] The tap has a cost or a limit so choosing the bar is a decision, not a reflex
- [ ] The tap works on touch and mouse
- [ ] A retained screenshot of the amplified bar is in `production/qa/evidence/`, and a sign-off in `production/qa/evidence/story-007-baton-tap-evidence.md`

---

## Implementation Notes

This answers the prototype's passivity problem ("just watching the fight"). Check with `/prototype --spike` first if the cost/limit is unclear. The feel half (timing, weight) is deferred to a playtest.

---

## Out of Scope

- Rhythm-accuracy grading (anti-pillar)
- A second mid-fight input

---

## Files

- src/core/baton.gd
- src/ui/baton_fx.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: a retained screenshot in `production/qa/evidence/` + sign-off in `production/qa/evidence/story-007-baton-tap-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-001-conductor-beat-clock.md`, `story-004-fights.md`
- Unlocks: None
