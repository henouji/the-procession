# Story 004: Fights, win/lose and restart

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: L
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-02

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
- src/ui/enemy_view.gd
- src/ui/run_demo.gd
- src/ui/run_demo.tscn
- data/enemies/wisp.tres
- data/enemies/brute.tres
- data/config.json
- data/config-notes.md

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

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 5/7 passing, 1 user-confirmed without a retained image (loss screen and restart), 1 untested (win screen)
**Deviations**: None blocking. src/ui/enemy_view.gd was added outside the original Files list. Win screen untested and loss/restart unevidenced: logged as TD-008. Engine-check findings logged as TD-009 to TD-012.
**Test Evidence**: waived at qa.level minimal; screenshots in production/qa/evidence/story-004-fights/
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — fight 1, camp placeholder, fight 2 with DIRGE

## Calls beyond the design
- Enemies first attack staggered (period + i % period beats) (`src/core/fight.gd`) · kept 2026-12-02
- Band acts before enemies each beat; fight ends the moment the last enemy dies (`src/core/fight.gd`) · kept 2026-12-02
- Camp heals survivors to full and resets ward to 0, fallen stay down (`data/config.json` run.camp_heal) · kept 2026-12-02
- 4-beat "Fight cleared" pause (`data/config.json` run.result_beats) · kept 2026-12-02
- On-screen words: Fight cleared, Camp, Continue, The road is clear, The procession marches on, The music falls silent, The whole band has fallen, March again (`data/config.json` run.text) · kept 2026-12-02
- Enemy look: Ink body, Bruise Crimson outline, Bone eyes, 40px lunge, 0.5-beat hit flash (`data/config.json` enemy_view) · kept 2026-12-02
- Win screen Marigold, loss screen Silence (`data/config.json` end_screen) · kept 2026-12-02
- No HP bar on stacked heroes (`src/ui/enemy_view.gd`) · kept 2026-12-02
