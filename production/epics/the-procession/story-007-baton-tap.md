# Story 007: Baton tap

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Feature
> **Type**: Visual/Feel
> **Estimate**: M
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 5

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Features item 5, Controls and Avoid:*

- [ ] One tap anywhere during a fight snaps to the next downbeat and amplifies that bar
- [ ] No timing grade: no perfect/great/miss
- [ ] The baton glows (white core, hue halo, black keyline) when armed and when it fires
- [ ] The amplified bar is visibly and audibly distinct
- [ ] The tap has a cost or a limit so choosing the bar is a decision, not a reflex
- [ ] The tap works on touch and mouse
- [ ] A retained screenshot of the amplified bar is in `production/qa/evidence/`, and a sign-off in `production/qa/evidence/story-007-baton-tap-evidence.md`

---

## Implementation Notes

This answers the prototype's passivity problem ("just watching the fight"). Check with `/prototype --spike` first if the cost/limit is unclear. The feel half (timing, weight) is deferred to a playtest.

---

## Out of Scope

- Rhythm-accuracy grading (anti-pillar)
- A second mid-fight input

---

## Files

- src/core/baton.gd
- src/ui/baton_fx.gd
- src/core/line.gd
- src/core/harmony_table.gd
- src/core/run_state.gd
- src/core/note_player.gd
- src/ui/run_demo.gd
- data/config.json
- data/config-notes.md

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: a retained screenshot in `production/qa/evidence/` + sign-off in `production/qa/evidence/story-007-baton-tap-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-001-conductor-beat-clock.md`, `story-004-fights.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 7/7 passing (none deferred)
**Deviations**: Advisory, logged as TD-017 to TD-020: RunState/HarmonyTable reference cycle; the killing note of a doubled bar sounds undoubled; no keyboard/gamepad tap or reduce-motion option; no window size in project.godot (predates the story).**Test Evidence**: `production/qa/evidence/story-007-baton-tap/` and `production/qa/evidence/story-007-baton-tap-evidence.md`; tests waived at qa.level minimal
**Reviewed by**: self, no independent review
**Follow-up idea (not built)**: an on-beat tap also adds charge. Deferred to a later story, to spike with /prototype first; it conflicts with the "no rhythm grading" rule if only timed taps count.

## Calls beyond the design
- Charge: 3 chords fill the baton (`data/config.json`); stops at full; the killing chord adds none; a queued tap is dropped if the fight ends first; charge bars empty when the doubled bar starts; first tap in fight 1 ready after bar 3 · kept 2026-12-02
- Doubling: chord stall doubled; enemy damage and camp healing unaffected; Echo in the doubled bar reaches 4x (`line.gd`, `harmony_table.gd`) · kept 2026-12-02
- Sound: octave-up extra voice, voices 8 to 16, no sound on tap or ready (`note_player.gd`, `data/config.json`) · kept 2026-12-02
- Input: left click or touch only; no feedback on an early tap; no reduce-motion option (`baton_fx.gd`) · kept 2026-12-02
- Look: bottom centre, 3 Brass charge bars, white halo, dim ghost while charging, sky darkened 35%, flick/land/conduct motion (`baton_fx.gd`, `data/config.json`) · kept 2026-12-02
- Words: "Chords %d / %d", "Tap to double a bar", "Next bar", "x%d" (`data/config.json`) · kept 2026-12-02
