# Story 006: Chord hero reward

> **Epic**: The Procession
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 6 (reward)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Core loop and Features item 6:*

- [ ] Winning a fight offers 2 chord heroes drawn from the pool; the player picks 1
- [ ] The pool is Lutenist (Pluck), Flutist (Echo) and Cantor (Hymn) with their chords (Anthem, Lullaby)
- [ ] The picked hero joins the band stacked on a column; the band grows 4 to 5 to 6 across 3 fights
- [ ] Each hero's name, action and chords are shown on the offer in text
- [ ] The offer draw uses a seeded random source and a larger pool can be added through data only

---

## Implementation Notes

Prototype v4 verdict PROCEED: picking a chord hero feels like a real choice and stacking feels like team building. A stacked pair's voicing still needs iterating (follow-up, not this story). Sustain (Requiem Ward) dominated late fights; do not tune it here.

---

## Out of Scope

- Rest and tune camp choices (Out of scope in the brief)
- Chord Book unlocks

---

## Files

- src/core/reward.gd
- src/ui/reward_screen.gd
- src/data/hero_def.gd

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

- Depends on: `production/epics/the-procession/story-004-fights.md`, `story-005-reorder.md`
- Unlocks: None
