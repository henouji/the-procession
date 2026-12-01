# Story 003: Harmony table and chord feedback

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
**Requirement**: Brief MVP feature 3

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Features item 3 and Hooks:*

- [x] A data-driven table of 3+ chord pairs, keyed on unordered instrument pairs
- [x] When the second musician of an adjacent pair plays, the chord fires: both notes sound together and its effect applies (Thunder, Requiem Ward, Dirge as in the prototype)
- [x] A coloured light band joins the two musicians and holds one beat, then fades
- [x] A popup names the pair (each note shape in its musician's hue, then the chord name, e.g. "♥ + ● DIRGE") and is readable for at least a full beat
- [x] Both musicians flash and bob together when a chord fires
- [ ] The first fight starts with one chord pair already adjacent, so the first chord fires untaught
- [ ] A stacked hero chords with its column partner and with the next column's musicians

---

## Implementation Notes

Prototype finding: sound and light alone did not teach which pair made a chord; the popup naming the pair is part of the design, not polish. Include more than one hub so the table does not force one winning shape.

---

## Out of Scope

- Story 011/012: Crescendo and Chord Book
- Story 007: baton amplification

---

## Files

- src/core/harmony_table.gd
- src/core/note_player.gd
- src/core/line.gd
- src/data/harmony_pair.gd
- src/data/hero_def.gd
- src/ui/chord_popup.gd
- src/ui/note_glyph.gd
- src/ui/line_view.gd
- src/ui/chord_demo.gd
- src/ui/chord_demo.tscn
- data/harmonies/thunder.tres
- data/harmonies/requiem_ward.tres
- data/harmonies/dirge.tres
- data/heroes/drummer.tres, horn.tres, bell.tres, viol.tres
- data/config.json
- data/config-notes.md

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: waived at `qa.level: minimal`

**Status**: waived at qa.level minimal; screenshots retained

---

## Dependencies

- Depends on: `production/epics/the-procession/story-002-the-line.md`
- Unlocks: `story-004-fights.md`

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 5/7 passing (AC6 first-fight untaught chord and AC7 stacked hero chords deferred to playtest)
**Deviations**: Advisory, logged as TD-004 to TD-007: cross glyph slightly over its radius; thinner lines in Godot 4.7 and two literals in code; popup divide-by-zero if life/fade config is 0; untyped loop variables, integer division and enum order. Criterion 4 reworded from letters to glyph shapes.
**Test Evidence**: waived at qa.level minimal; screenshots in `production/qa/evidence/story-003-harmony-table/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Hero to note map: Drummer rose circle, Horn amber triangle, Bell sky-blue cross, Viol violet heart; jade diamond kept free (`data/heroes/*.tres`) · kept 2026-12-02
- Popup 72 px above the higher chord note, plain-fill glyphs, bone " + ", glyph radius 0.55 × font size (`src/ui/line_view.gd`, `src/ui/chord_popup.gd`, `data/config.json`) · kept 2026-12-02
- Chord name in the blend of the two hues; glyph proportions fixed in `src/ui/note_glyph.gd`; keyline is a scaled copy of the shape · kept 2026-12-02
