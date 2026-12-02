# Story 013: Flutist chord (Vigil)

> **Epic**: The Procession
> **Status**: Ready
> **Layer**: Feature
> **Type**: Config/Data
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 3 (harmony table)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From the story-006 decision (the Flutist has no chord) and `prototypes/procession-concept/main.gd` (VIGIL):*

- [ ] A VIGIL chord pairs the Bell-ringer and the Flutist, in either order, and heals every living musician by 4
- [ ] The chord is added through data only, with no code change
- [ ] The Flutist's offer card lists VIGIL when the Bell-ringer is in the band
- [ ] The reorder screen lists VIGIL when the two are neighbours
- [ ] In a fight VIGIL fires with the same popup, light band and sound as the other chords, shown in a retained screenshot

---

## Implementation Notes

- A new `HarmonyPair` file using the existing `heal_all` field, listed in `harmony.pairs` in `data/config.json`.
- 4 is the prototype's value, not a balanced one.

---

## Out of Scope

- KEEN (Lutenist + Violist): gives the Flutist nothing and needs new code
- Tuning other chords

---

## Files

- data/harmonies/vigil.tres
- data/config.json
- data/config-notes.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: waived at `qa.level: minimal`; a retained screenshot of the chord firing

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-006-chord-hero-reward.md`
- Unlocks: None
