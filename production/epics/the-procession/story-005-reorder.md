# Story 005: Reorder between fights

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-02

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
- src/ui/run_demo.gd
- src/core/line.gd
- src/core/harmony_table.gd
- data/config.json
- data/config-notes.md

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

---

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 6/6 passing (none deferred)
**Deviations**: Advisory — fractional figure-drawing literals in `src/ui/reorder_screen.gd:317-323` (copied from LineView); loose type declarations (`line.gd:130`, `harmony_table.gd:69` and `:124`, `reorder_screen.gd:113-114`, `run_demo.gd:42`); no keyboard/gamepad control of slots; touch relies on Godot's default touch-to-mouse setting, not verified on a device; layout assumes a 1280x720 window (project sets none). `line.gd`, `harmony_table.gd`, `config.json`, `config-notes.md` were touched beyond the original Files list and are now listed.
**Test Evidence**: waived at qa.level minimal; screenshots retained in `production/qa/evidence/story-005-reorder/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- `Line.swap_slots`: a swap into an empty slot moves the musician; a stacked hero left above a Rest steps down (`src/core/line.gd`) · kept 2026-12-02
- Camp look: opaque sky background, thick Brass selection border, text 18-36 px (`data/config.json` "reorder") · kept 2026-12-02; a later story will bring it in line with the art bible
- On-screen wording (`data/config.json` "reorder.text") · kept 2026-12-02
- Input: 12 px drag threshold, tap-same deselects, tap-empty clears; 1280x720 layout; no keyboard/gamepad on slots (`data/config.json` "reorder") · kept 2026-12-02
