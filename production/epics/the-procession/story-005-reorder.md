# Story 005: Reorder between fights

> **Epic**: The Procession
> **Status**: Ready
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 6 (reorder)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal). Touch-first: drag and click must both work.

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Features item 6 and Controls:*

- [ ] Between fights a reorder screen shows the 4 columns and their stacked heroes
- [ ] The player swaps two musicians by drag or by clicking both
- [ ] The player places a stacked hero above a ground musician
- [ ] The screen shows which chord pairs the current order would fire, named in text
- [ ] After a death the player always gets a reorder before the next fight
- [ ] A retained screenshot of the screen is in `production/qa/evidence/`

---

## Implementation Notes

Look follows `design/art/art-bible.md`. A single swap flipping a fight from loss to win was the prototype's key finding; make the swap fast.

---

## Out of Scope

- Story 006: the reward pick
- Mid-fight reorder (arrangement is committed once a fight starts)

---

## Files

- src/ui/reorder_screen.gd
- src/ui/reorder_screen.tscn

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of each screen touched, in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-004-fights.md`
- Unlocks: `story-006-chord-hero-reward.md`
