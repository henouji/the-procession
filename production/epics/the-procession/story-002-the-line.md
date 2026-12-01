# Story 002: The Line: 4 columns with a stacked hero

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: L
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 2

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Features item 2 and Goal & fail state:*

- [ ] The line has 4 columns; each holds one ground musician and optionally one stacked chord hero
- [ ] On each beat the next column plays its note and acts; a stacked pair both act on that beat
- [ ] Solos: Drummer guards, Horn strikes, Bell heals, Viol drains (values in the data file)
- [ ] Enemy hits go to the front ground musician; if it falls, the stacked hero steps down
- [ ] A fallen musician becomes a silent rest; the bar stays 4 beats and the line closes up visually
- [ ] The whole band falling ends the fight as a loss
- [ ] Musician stats and actions come from data resources, not literals

---

## Implementation Notes

Prototype finding: a shrinking bar made survivors act faster and a lone healer stalled fights, so deaths leave rests, never shorten the bar. Tuning values from `prototypes/procession-concept/REPORT.md` (rewrite, never copy the prototype code).

---

## Out of Scope

- Story 003: chords between neighbours
- Story 004: enemies and fight flow
- Story 005: reordering

---

## Files

- src/core/line.gd
- src/data/hero_def.gd
- data/heroes/drummer.tres
- data/heroes/horn.tres
- data/heroes/bell.tres
- data/heroes/viol.tres
- data/config.json
- data/config-notes.md

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: waived at `qa.level: minimal`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-001-conductor-beat-clock.md`
- Unlocks: `story-003-harmony-table.md`, `story-004-fights.md`

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 6/7 passing (1 deferred: the line closing up visually, until the line is drawn)
**Deviations**: None
**Test Evidence**: waived at qa.level minimal
**Reviewed by**: self, no independent review

## Calls beyond the design
- Musician HP Drummer 30, Horn 18, Bell 16, Viol 18 (`data/heroes/*.tres`) · kept 2026-12-02
- Viol drain = 2 damage to every enemy, no band heal (`src/data/hero_def.gd`, `src/core/line.gd`) · kept 2026-12-02
- Ward cap 20 (`data/config.json`) · kept 2026-12-02
- Bell heals the most wounded by HP ratio, stacked heroes included (`src/core/line.gd`) · kept 2026-12-02
- Front = highest living ground column; ground acts before stacked; overkill does not carry (`src/core/line.gd`) · kept 2026-12-02
- Hero data lives in `data/heroes/` · kept 2026-12-02
