# Story 019: Hero stacks and switching

> **Epic**: The Procession
> **Status**: In Progress
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-12

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Core loop; Your systems: The Line and Hero reward

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] A band has at most four hero columns; matching duplicates join the same column with no designed duplicate cap.
- [ ] Each duplicate adds that hero's base health to the column's shared current and maximum health.
- [ ] Damage and healing affect shared health; healing cannot exceed maximum health, and excess damage does not spill into another column.
- [ ] A stack and its remaining health persist between fights. Starting a new run resets all stacks and health.
- [ ] After a fight, offer two choices. When available, prefer one matching duplicate and one different hero; a matching hero may be offered again to enable stacking.
- [ ] A matching offer upgrades its existing column. A different hero fills an empty column or replaces a player-selected column, discarding the replaced stack and starting the new hero at base health.
- [ ] Reordering moves a hero column with its stack and shared health intact.
- [ ] Each active column performs one action on its assigned beat; duplicates do not add combat actions.
- [ ] When shared health reaches zero, the entire column falls and becomes a silent rest. Damage does not spill to another column; the run is lost when the whole band falls.
- [ ] Unit tests cover duplicate health, damage/healing boundaries, replacement, run reset, and one-action-per-column behavior.
- [ ] Observe reward and reordered-band screens in the running game and retain screenshots in `production/qa/evidence/`.

---

## Implementation Notes

This replaces the live one-different-stacked-hero reward behavior and Story 016's separate back-row presentation. Stories 002 and 006 remain historical records. Preserve the current `GameAudio`/`ChipSynth` and run-long Crescendo architecture; this story does not add a separate `NotePlayer`, beat clock, or fight-local crescendo.

---

## Out of Scope

- Reworking the existing run-long Crescendo system
- Permanent upgrades between runs
- Balance tuning

---

## Files

- `src/core/line.gd`
- `src/core/reward.gd`
- `src/core/run_state.gd`
- `src/core/harmony_table.gd`
- `src/audio/game_audio.gd`
- `src/ui/reward_screen.gd`
- `src/ui/reorder_screen.gd`
- `src/ui/line_view.gd`
- `src/ui/run_demo.gd`
- `data/config.json`
- `tests/unit/core/line_stack_test.gd`
- `tests/unit/core/reward_stack_test.gd`

---

## QA Test Cases

N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: automated unit tests for logic and retained screenshots of the reward and reordered-band screens in `production/qa/evidence/`

**Status**: [ ] Incomplete — unit tests are added but not run; screenshots are pending because the pinned Godot 4.7.2 executable is unavailable.

---

## Dependencies

- Depends on: `production/epics/the-procession/story-002-the-line.md`, `production/epics/the-procession/story-004-fights.md`, `production/epics/the-procession/story-005-reorder.md`, `production/epics/the-procession/story-006-chord-hero-reward.md`
- Unlocks: None
