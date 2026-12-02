# Story 010: Chord Book, thin

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S
> **Build step**: thin — Chord Book
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Your systems: Chord Book

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Your systems (later, built at its simplest here):*

- [ ] A screen lists every chord in the harmony table: discovered ones with name and pair, undiscovered ones as blank entries
- [ ] A chord is marked discovered the first time it fires
- [ ] The book opens from the camp screen
- [ ] No unlocks and no power: it is a record only
- [ ] A retained screenshot of the screen is in `production/qa/evidence/`

---

## Implementation Notes

Thin stand-in only; story 012 builds it out. The book unlocks options, never power (anti-pillar).

---

## Out of Scope

- Story 012: persistence across runs and unlocks

---

## Files

- src/core/chord_record.gd
- src/ui/chord_book.gd
- src/ui/chord_book.tscn
- src/core/run_state.gd
- src/ui/reorder_screen.gd
- src/ui/run_demo.gd
- data/config.json
- data/config-notes.md

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of each screen touched, in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-003-harmony-table.md`, `story-005-reorder.md`
- Unlocks: `story-012-chord-book-built-out.md`

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 5/5 passing (none deferred)
**Deviations**: Advisory, logged as TD-021 and TD-022: no gamepad "accept" mapping project-wide; a stage change does not close the book (not reachable today).
**Test Evidence**: `production/qa/evidence/story-010-chord-book-thin/`; tests waived at qa.level minimal
**Reviewed by**: self, no independent review

## Calls beyond the design
- Record: resets each run; lists `harmony.pairs` in config order; a killing-blow chord counts (`run_state.gd`, `chord_book.gd`) · kept 2026-12-02
- Buttons: "Chord Book" top left of camp, "Close" in the same spot; close by button, Escape or pad B; no background tap; camp selection survives (`reorder_screen.gd`, `chord_book.gd`) · kept 2026-12-02
- Layout: 3 columns, no scrolling; blank plates have no text; name and pair only; pair order from the pair file (`chord_book.gd`, `data/config.json`) · kept 2026-12-02
- Polish and words: no animation or sound; camp colours; Crescendo meter stays on top; "Chord Book", "Close", "%s + %s" (`data/config.json`) · kept 2026-12-02
