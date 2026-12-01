# Story 010: Chord Book, thin

> **Epic**: The Procession
> **Status**: Ready
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S
> **Build step**: thin — Chord Book
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:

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

- src/ui/chord_book.gd
- src/ui/chord_book.tscn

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

- Depends on: `production/epics/the-procession/story-003-harmony-table.md`, `story-005-reorder.md`
- Unlocks: `story-012-chord-book-built-out.md`
