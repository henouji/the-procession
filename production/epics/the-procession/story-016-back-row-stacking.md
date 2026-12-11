# Story 016: Stacked hero stands behind, not on top

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-03

> **Historical implementation**: This records the previous different-hero back-row presentation. Story 019 replaces that stack model with matching duplicates in one hero column; do not treat the back-row rules below as the current design.

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Features: the line (4 columns plus a stacked chord hero); Look and references

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] In the March, a stacked hero stands in the same column as a back row: drawn behind the front musician, slightly raised and offset, with both pairs of feet reading as on the road
- [ ] The Camp screen uses the same front and back arrangement
- [ ] Where they overlap, the two figures are clearly separate, and each can still be named by its silhouette
- [ ] Both heroes' HP, note glyphs and Camp name plates are fully visible, and it's clear which hero each belongs to
- [ ] Both slots, including an empty back slot, can be dragged to and tapped, with targets of 64 px or more that don't overlap
- [ ] Chord bands, chord ribbons and act and hit feedback still point at the correct hero
- [ ] Which heroes play, when, and which chords fire are unchanged

---

## Implementation Notes

- This is a drawing and layout change only; `Line` keeps its "stacked" data.
- Draw all back-row heroes before the front row.
- Both rows are the same near-black, so overlap needs a separator, such as a slightly lighter back row or a thin outline. Check it against art bible §4's contrast rule.
- Replace the `stacked_rise` values (March 190, Camp 240) and keep the new offsets in `data/config.json`.
- Update the Camp hint "Stack a hero above a musician" to say "behind".

---

## Out of Scope

- Combat changes, such as the front row shielding the back row
- New hero art

---

## Files

- src/ui/line_view.gd
- src/ui/reorder_screen.gd
- data/config.json
- data/config-notes.md

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: retained screenshots of the March and Camp screens, with all four back slots filled and with some empty, in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-005-reorder.md`, `production/epics/the-procession/story-006-chord-hero-reward.md`, `production/epics/the-procession/story-014-art-bible-pass.md`
- Unlocks: None
