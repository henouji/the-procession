# Crescendo

> **Status**: Designed (pending review)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped, Solo mode
> **Author**: user + Claude
> **Last Updated**: 2026-12-11
> **Last Verified**: 2026-12-03
> **Implements Pillar**: Pillar 3: Swell to the Finale

## Summary

Crescendo is the run-long swell meter. Chords fired add points and fallen hero columns cost points; as it climbs, the sky warms from K0 toward K3. It adds no music layers; the baton adds no octave layer either.

> **Quick reference** — Layer: `Feature` · Priority: `Post-MVP` (inferred from the brief — no systems index at this tier) · Category: `Visual + Gameplay` · Key deps: `Harmony table, Conductor, The Line / Fights (fall event), World view`

## Overview

Crescendo is the run-long swell meter. Every chord that fires adds to the meter. As it climbs, the sky warms step by step on the Conductor's beat clock.

- **Player interaction**: automatic and passive. The player never operates it; they feed it by arranging neighbours so chords fire.
- **Lifetime**: the whole run (3 fights). Only a new run resets it.
- **Fantasy**: the band you built brings warmth back to the world.
- **Why it exists**: it rewards chord-rich arrangements with visible progress toward the finale.
- **Terminology**: the existing `stem_thresholds` and `stems_on` names now represent visual sky tiers, not audio stems.

## Detailed Design

### Core Rules

1. **Meter**: an integer, 0 or more, that lasts the whole run. `start_run` sets it to 0, resets every visual tier and sets the sky to K0.
2. **Gain**: each chord fired adds `gain_per_chord` (1). A chord in a baton-doubled bar counts once. The chord that kills the last enemy still counts. The count carries on past full.
3. **Loss**: each hero column that falls subtracts `loss_per_fall` (3), floored at 0.
4. **Visual tiers**: 3 tiers; no music layers are added.
   - Tier *n* fades in from the next downbeat over `fade_beats` (4, one bar) once the meter reaches `stem_thresholds[n]` (6, 12, 18).
   - It fades out over the same time once the meter drops below its threshold minus `release_margin` (2), avoiding flutter.
5. **Sky**: the sky step is `world_floor + stems_on`. At the K0 floor that is K0 with no tier and K3 with all three. It crossfades over `fade_beats`. The sky never goes past K5 here; K6 is reserved for a future finale, which is not yet designed.
6. **Persistence**: tiers and the sky keep their level through camp, the Arrangement screen and the end screens. Only `start_run` resets them.
7. **Not the player's**: no input. The player affects it only by arranging chords and keeping musicians alive.

### States and Transitions

| State | Meter | Tiers on | Sky | Enters when | Leaves when |
|---|---|---|---|---|---|
| Hushed | below 6 | 0 | K0 | run start | meter reaches 6 |
| Stirring | 6–11 | 1 | K1 | meter ≥ 6 | meter ≥ 12, or < 4 |
| Rising | 12–17 | 2 | K2 | meter ≥ 12 | meter ≥ 18, or < 10 |
| Swelling | 18+ | 3 | K3 | meter ≥ 18 | meter < 16 |

Going up uses the threshold, going down uses threshold minus `release_margin`. Each step takes `fade_beats`.

### Interactions with Other Systems

- **Harmony table → Crescendo**: `chord_fired` (one per chord per bar). Crescendo owns the points.
- **Fights / The Line → Crescendo**: a hero column falling. *Provisional: the code has no fall signal for Crescendo to listen to yet; story 011 must add or find one.*
- **Conductor → Crescendo**: downbeats and beat length time the sky fades; Crescendo does not change the music.
- **Crescendo → world/sky**: publishes the target sky step; `world_view` owns drawing it and the crossfade.
- **Crescendo → meter UI** (`crescendo_meter.gd`): `meter_changed(value)`; the bar's full scale becomes the top threshold (18), with ticks at 6 and 12.
- **Baton**: none. Its sky dimming is separate and sits on top of this step.

## Formulas

The **meter** formula is defined as:

`meter' = max(0, meter + gain_per_chord × chords − loss_per_fall × falls)`

**Variables:**
| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| meter | int | 0 – unbounded | calculated | points held this run; starts at 0 |
| chords | int | 0 – 4 per bar | calculated | chords fired this bar (a baton-doubled bar counts each once) |
| falls | int | 0 – 4 | calculated | hero columns fallen since the last update |
| gain_per_chord | int | ≥ 1 | data file (`crescendo`) | points per chord (1) |
| loss_per_fall | int | ≥ 0 | data file (`crescendo`) | points lost per fallen musician (3) |

**Output Range:** 0 and up; floors at 0, never caps.
**Example:** meter 18, one fall, one chord → max(0, 18 − 3 + 1) = 16.

The **visual tier state** formula is defined as, for each tier *n* in 1..3:

`on[n] = true if meter ≥ T[n]; false if meter < T[n] − release_margin; otherwise unchanged`; `stems_on = count(on)`

**Variables:**
| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| T[n] | int | strictly increasing, T[1] > release_margin | data file (`crescendo.stem_thresholds`) | meter points that bring tier n in (6, 12, 18) |
| release_margin | int | 0 – (T[1] − 1) | data file (`crescendo.release_margin`) | points below T[n] before tier n leaves (2) |
| on[n] | bool | – | calculated | whether tier n is on or fading in |

**Output Range:** `stems_on` 0–3.
**Example:** meter 18 turns all three on. A fall to 15 turns tier 3 off (15 < 16); tiers 1–2 stay on. A chord to 16 leaves tier 3 off (16 < 18).

The **sky step** formula is defined as:

`sky_step = min(world_floor + stems_on, 5)`

**Variables:**
| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| world_floor | int | 0–5 | data file (`world.step`) | sky step before any tier (0 at a run start) |
| stems_on | int | 0–3 | calculated | from the tier state formula |

**Output Range:** K0–K3 at floor 0; capped at K5.
**Example:** floor 0, 2 tiers → K2.

The **fade time** formula is defined as:

`fade_seconds = fade_beats × beat_length`, with `beat_length = 60 / bpm`

**Variables:**
| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| fade_beats | float | > 0 | data file (`crescendo.fade_beats`) | beats a sky tier takes to move (4) |
| bpm | float | > 0 | Conductor | tempo (120) |

**Output Range:** 2.0 s at 120 BPM.
**Boundaries:** meter 0 → no tiers, K0; a fall at meter 0 stays 0; gain 0 never moves the meter.

## Edge Cases

- **If the meter is 0 and a hero column falls**: it stays 0.
- **If a chord and a fall land in the same bar**: events apply in the order they arrive, and tier state is re-evaluated after each.
- **If one fall crosses multiple tier exit points**: every affected tier starts fading out at once; they do not queue.
- **If a fade is interrupted by a reversal**: it turns around from its current level over the full `fade_beats`; it never jumps.
- **If the chord that kills the last enemy fires**: it still counts, as in the thin version.
- **If a baton-doubled bar fires a chord twice**: it counts once.
- **If the whole band falls**: the meter and tiers stay as they are behind the loss screen. The run ends; nothing retreats further.
- **If a new run starts mid-fade**: running fades are cancelled, every tier resets at once and the sky returns to K0.
- **If the Conductor clock is paused** (a beat pause between fights): levels hold where they are and fades resume with the clock. *Provisional: the thin version's tween ignores the pause; story 011 must follow this rule.*
- **If `stem_thresholds` is not strictly increasing, or `T[1]` ≤ `release_margin`**: the load asserts and refuses to start.
- **If `world_floor + stems_on` passes K5**: it clamps to K5. K6 is reserved for a future finale's own rule.

## Dependencies

No other system has a GDD at `minimal` (the game brief is the record), so there is nothing to cross-check for bidirectional consistency. Each entry names the code that owns the interface.

**Depends on (upstream)**

| System | Hard/soft | Interface | Owner |
|---|---|---|---|
| Harmony table | Hard | `chord_fired` signal, one per chord per bar | `HarmonyTable` |
| Conductor | Hard | downbeats, `get_beat_length`, clock pause/resume | `src/core/conductor.gd` |
| The Line / Fights | Hard (new) | a musician-fell event (does not exist yet) | story 011 adds it |
| World view (sky) | Soft | `world.step` floor and K0–K6 colour pairs | `src/ui/world_view.gd` |

**Depended on by (downstream)**

| System | Interface |
|---|---|
| Meter UI | `meter_changed(value)`; full scale and ticks come from the stem thresholds |
| World view (sky) | the target sky step |
| Future finale (not yet designed) | may want K6; this GDD caps at K5 |

**Provisional**: the art bible's "sky step = march floor + live harmony layers" rule is not built in the code yet. This GDD takes the K-steps from it and sets the floor to 0 at a run start.

## Acceptance Criteria

**Logic (automated unit test)**

1. **GIVEN** a new run, **WHEN** `start_run` is called, **THEN** meter = 0, all 3 visual tiers are reset and the sky step is K0. (R1)
2. **GIVEN** meter 0, **WHEN** one chord fires, **THEN** meter = 1; **WHEN** a chord fires in a baton-doubled bar, **THEN** it adds 1, not 2. (R2, meter formula)
3. **GIVEN** meter 18, **WHEN** one hero column falls, **THEN** meter = 15; **GIVEN** meter 2, **WHEN** one falls, **THEN** meter = 0, not −1. (R3, boundary)
4. **GIVEN** meter 5, **WHEN** a chord fires, **THEN** tier 1 starts fading in on the next downbeat; **GIVEN** meter 6 with tier 1 on, **WHEN** the meter drops to 5, **THEN** tier 1 stays on, and it starts fading out only at 3. (R4, hysteresis boundary)
5. **GIVEN** meter 18 with 3 tiers on, **WHEN** a fall takes it to 15, **THEN** tier 3 fades out and tiers 1–2 stay on; **WHEN** a chord then takes it to 16, **THEN** tier 3 stays off. (tier state example)
6. **GIVEN** floor 0, **WHEN** 0, 1, 2 and 3 tiers are on, **THEN** the sky step is 0, 1, 2 and 3; **GIVEN** floor 4 and 3 tiers, **THEN** it clamps to 5. (R5, sky formula, cap)
7. **GIVEN** 120 BPM and `fade_beats` 4, **THEN** a fade lasts 2.0 s; **GIVEN** a clock pause mid-fade, **THEN** the level holds until resume. (fade formula, edge case)
8. **GIVEN** `stem_thresholds` of (6, 6, 18) or `T[1]` ≤ `release_margin`, **WHEN** the config loads, **THEN** it asserts. (edge case)
9. **GIVEN** a tier fading in at 50%, **WHEN** the meter drops below its exit point, **THEN** the level moves down from 50% with no jump. (edge case)

**Integration**

10. **GIVEN** a harmony table firing chords, **WHEN** the meter crosses 6, 12 and 18, **THEN** each visual tier starts on the next downbeat and no music layer is added.
11. **GIVEN** a 3-fight run with the meter at 12, **WHEN** play passes through camp and the Arrangement screen, **THEN** the meter, 2 tiers and K2 are unchanged. (R6)
12. **GIVEN** the whole band falls, **THEN** the meter and tiers hold behind the loss screen; **WHEN** restart is tapped, **THEN** the meter, tiers and sky reset at once. (edge case, R1)

**Visual / feel (retained screenshot)**

13. A screenshot of the March at K0, K1, K2 and K3, each with the matching tiers on, in `production/qa/evidence/story-011-crescendo-built-out/`; the sky is visibly warmer at each step. (R5)
14. The meter bar shows ticks at 6 and 12 and its full scale at 18. (UI)

**Playtest question, not a pass/fail**: can an untold player tell the sky is warming within one fight?

**Gaps**: R7 (no input) has no criterion; it is a constraint, not a behaviour. Criteria 3 and 5 depend on the fall signal story 011 adds.
