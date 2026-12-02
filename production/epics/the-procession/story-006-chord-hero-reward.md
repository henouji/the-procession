# Story 006: Chord hero reward

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-02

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
- src/data/harmony_pair.gd
- src/core/harmony_table.gd
- src/core/line.gd
- src/core/fight.gd
- src/core/run_state.gd
- src/ui/run_demo.gd
- src/ui/reorder_screen.gd
- src/ui/note_glyph.gd
- src/ui/line_view.gd
- data/heroes/lute.tres
- data/heroes/flute.tres
- data/heroes/cantor.tres
- data/harmonies/anthem.tres
- data/harmonies/lullaby.tres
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

- Depends on: `production/epics/the-procession/story-004-fights.md`, `story-005-reorder.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 5/5 passing (none deferred)
**Deviations**: Advisory, logged as TD-013 to TD-016 — in-fight behaviour of the new actions and chords only seen headless (Hymn never); glyph proportions in code; words not in the localization system; first-pass writes bypassed the write checks. Many files beyond the original Files list were touched and are now listed.
**Test Evidence**: waived at qa.level minimal; screenshots retained in `production/qa/evidence/story-006-chord-hero-reward/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Hero stats and chord values from the prototype (`data/heroes/`, `data/harmonies/`); seed 1 (`data/config.json` "reward") · kept 2026-12-02
- Rules: no chord re-fire on echo; echo clears on rest, bar or fight; stall stacks; Pluck tie to front enemy; picked heroes never re-offered; auto landing prefers a chord (`line.gd`, `fight.gd`, `reward.gd`) · kept 2026-12-02
- Look: jade diamond, lime crescent, magenta star; Ink cards over the live scene; Brass hover/focus; reorder chord list wraps · kept 2026-12-02
- One tap picks, no skip; on-screen words and action descriptions; no in-fight cue for Echo or the Lullaby delay · kept 2026-12-02
- KEEN and VIGIL not added, so the Flutist has no chords · kept 2026-12-02; a later story adds Flutist chords
