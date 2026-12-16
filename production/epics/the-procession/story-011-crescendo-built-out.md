# Story 011: Crescendo, built out

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Build step**: deepen — Crescendo
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-17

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
- Verified (2026-12-11): the killing-blow chord counts in a real fight 1 (STOMP
  reports after the fight ends, stage RESULT); a chord in a baton-doubled bar
  counts once; invalid configs are rejected. The validation moved to the static
  `Crescendo.config_error(config)` so it can be tested; `_init` still asserts on
  it, so behaviour is unchanged.
- Verified the full three-fight / camp / Arrangement / win / restart flow both
  headlessly and in a windowed run of the real game (see Test Evidence).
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
- `tests/integration/crescendo/crescendo_test.gd` (2026-12-11 additions): invalid
  configs (6, 6, 18), falling thresholds and T[1] ≤ release_margin rejected,
  default and shipped configs accepted; real-fight STOMP counts once in a
  baton-doubled bar (seen failing against a `gain × effect_scale` mutation);
  killing-blow STOMP counts after the fight has ended; a whole 3-fight run at
  meter 12 holds 2 tiers and K2 through both camps, a reward pick, an Arrangement
  swap and the win screen.
- `production/qa/evidence/story-011-crescendo-built-out/05-flow-*.png` through
  `12-flow-restart-K0.png`, `flow-log.txt`, `flow-stamp.txt`: the real game run
  windowed at 1280x720 from meter 12, through fight 1, camp 1 (reward,
  Arrangement swap), fight 2, camp 2, fight 3, the win screen and restart. The
  meter rose 12 → 15 from live chords, the sky held K2 throughout, and restart
  reset it to 0/K0 at once. Only stills were captured; how the fades feel in
  motion is still a human check.

---

## Dependencies

- Depends on: `production/epics/the-procession/story-009-crescendo-thin.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-17
**Criteria**: 1/1 passing (confirmed by the user)
**Deviations**: None
**Test Evidence**: `tests/integration/crescendo/crescendo_test.gd`; `production/qa/evidence/story-011-crescendo-built-out/` (test waived at qa.level minimal)
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — windowed run through 3 fights, 2 camps, win and restart (`05-flow-*.png` to `12-flow-*.png`)

## Calls beyond the design
- Meter look: top-right card, "Crescendo" label, 140x12 px bone bar, 18 px text (`data/config.json` `crescendo`, `src/ui/crescendo_meter.gd`) · kept 2026-12-17
