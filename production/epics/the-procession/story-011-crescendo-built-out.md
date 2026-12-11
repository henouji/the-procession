# Story 011: Crescendo, built out

> **Epic**: The Procession
> **Status**: In Progress
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Build step**: deepen — Crescendo
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-11

## Context

**GDD**: `design/gdd/crescendo.md`
**Requirement**: Brief Your systems: Crescendo

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] Built out as `design/gdd/crescendo.md` describes

---

## Implementation Notes

Pillar 3: Swell to the Finale. Grow thin story 009 into visual tiers and the world's colour returning as defined in `design/gdd/crescendo.md`. The later no-audio-layering decision replaces the original music-stem design.

### Progress

- Implemented the run-long meter, fall penalties, threshold hysteresis, and
  beat-timed sky fades with pause and restart handling.
- Implemented the K0-K3 sky progression, meter ticks, and carryover through camp
  and into the next fight.
- Removed Crescendo music stems and the baton's extra octave voice; normal
  music and sound cues remain.
- Remaining: verify the GDD's killing-blow chord and invalid-config cases, and
  the full three-fight/camp/Arrangement flow before marking the story complete.
- Godot reports resource-leak warnings on exit; the startup smoke check also
  reports resources still in use at shutdown.

---

## Out of Scope

- A named boss or run destination (separate decision)

---

## Files

src/core/crescendo.gd
src/core/conductor.gd
src/audio/game_audio.gd
src/ui/world_view.gd
src/ui/crescendo_meter.gd
src/ui/run_demo.gd
src/ui/reorder_screen.gd
src/ui/twilight_backdrop.gd
data/config.json
data/config-notes.md
tests/integration/crescendo/crescendo_test.gd

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: waived at `qa.level: minimal`

**Status**: Automated integration checks pass. The later no-audio-layering
decision supersedes the original stem-listening criterion.

- `tests/integration/crescendo/crescendo_test.gd`: thresholds, downbeat entry,
  fade reversals, paused clock, falls, camp, loss, restart and the absence of
  Crescendo and baton audio layers.
- `production/qa/evidence/story-011-crescendo-built-out/verified-K0.png` through
  `verified-K3.png`: unobscured March at the four settled sky steps, with meter
  ticks, captured before the subsequent audio-only change.

---

## Dependencies

- Depends on: `production/epics/the-procession/story-009-crescendo-thin.md`
- Unlocks: None
