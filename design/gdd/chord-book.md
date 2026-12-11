# Chord Book

> **Status**: Designed
> **Author**: user + Copilot
> **Last Updated**: 2026-12-11
> **Last Verified**: 2026-12-11
> **Implements Pillar**: Pillar 1: Neighbours Make the Build

## Summary

The Chord Book is a collection of the band's discovered harmonies that persists between runs. Discovering the STOMP chord adds the Cantor to the recruit pool, widening future choices without increasing anyone's power.

> **Quick reference** — Layer: `Presentation` · Priority: `Post-MVP` · Key deps: `Harmony table, Chord hero reward, profile persistence`

## Overview

The player opens the Chord Book from camp to see which chords they have discovered and which recruit options those discoveries have unlocked. Chords are discovered by firing them in a fight; the record survives run restarts and application launches. The book is a record and an option-unlock surface only: it never changes hero stats or run power.

## Detailed Design

### Core Rules

1. A chord's stable profile ID is the two `HeroDef.id` values sorted alphabetically and joined with `+` (for example, `drummer+viol`). Pair order and display-name changes do not create a new discovery.
2. The first time a chord fires, add its ID to the profile and save immediately. Repeated fires are idempotent.
3. Discovering `drummer+viol` (STOMP) unlocks `cantor`. The default recruit pool remains Lutenist and Flutist; the locked pool contains Cantor. This mapping is data-driven so later roster additions can define their own chord-to-hero unlocks.
4. An unlocked hero joins the recruit candidates for the next offer draw and remains available in later runs. Existing reward rules still prevent offering a hero already in the band or already picked in that run.
5. The book lists every chord in the harmony table. Discovered entries show the chord name and pair; undiscovered entries remain blank. It also names currently unlocked recruit options.
6. Store only discovered chord IDs in `user://chord_book.json`; derive unlocks from the current chord-to-hero configuration. The versioned JSON object contains `version` and `discovered_chord_ids`.
7. A missing save means a new profile. A malformed or unsupported save is reported and left untouched; the profile remains read-only for that launch rather than silently overwriting player data.

### States and Transitions

| State | Entry condition | Exit condition | Behavior |
|---|---|---|---|
| Undiscovered | No matching ID in the loaded profile | The chord fires | Show a blank entry; hero is not unlocked |
| Discovered | First matching chord event is saved | Never removed by a run restart | Show chord name and pair; apply configured recruit unlocks |

### Interactions with Other Systems

- **Harmony table → profile**: `HarmonyTable.chord_fired` supplies the `HarmonyPair`; the profile derives its stable ID and persists first discovery.
- **Record → Chord Book**: `is_discovered(pair)` and the derived unlocked hero IDs are read-only UI inputs.
- **Record → reward**: `unlocked_hero_ids()` is supplied when drawing an offer; `Reward` adds matching entries from its configured locked pool.
- **RunState**: owns the record for the application session and connects each new run's harmony table to it. Restart resets run state, not the record.
- The UI does not write profile or reward state directly.

## Edge Cases

| Scenario | Expected behavior | Rationale |
|---|---|---|
| A chord fires more than once, including a killing blow | Save and unlock only on its first discovery | Avoid duplicate profile entries and unlocks |
| The same chord resource lists its heroes in reverse order | Resolve to the same sorted chord ID | `HarmonyPair` pairs are unordered |
| A previously discovered chord is removed from the current harmony table | Keep its ID in the profile; do not show an entry or unlock removed content | Content removal must not erase player history |
| A configured unlock references an unknown hero ID or chord ID | Report the invalid configuration; do not silently add an invalid recruit | Keep profile data and reward candidates valid |
| The save file is absent | Start with no discoveries and no discovery-based unlocks | Normal first launch |
| The save file is malformed or has an unsupported version | Report the load error and do not overwrite it | Protect existing player progress |

## Dependencies

| System | Direction | Nature of dependency |
|---|---|---|
| Harmony table | Chord Book depends on it | Supplies fired `HarmonyPair` resources and the configured pair list |
| Chord hero reward | Chord hero reward depends on profile unlocks | Adds configured unlocked heroes to offer candidates |
| RunState | RunState owns profile lifetime | Keeps profile across run restarts and forwards chord events |
| Chord record persistence | Chord Book depends on it | Reads/writes versioned `user://chord_book.json` data |

## Acceptance Criteria

1. **GIVEN** a profile with no discovered chords, **WHEN** the player opens the book, **THEN** every harmony-table entry is blank and no discovery-based recruit is offered.
2. **GIVEN** STOMP has not been discovered, **WHEN** an offer is drawn, **THEN** Cantor is not a candidate.
3. **GIVEN** STOMP fires for the first time, **WHEN** the chord event is handled, **THEN** `drummer+viol` is saved and Cantor is added to subsequent recruit offers.
4. **GIVEN** STOMP is already discovered, **WHEN** it fires again or a new run starts, **THEN** the profile contains one discovery and Cantor remains unlocked.
5. **GIVEN** a saved profile is loaded in a later application launch, **WHEN** the book opens, **THEN** STOMP shows its name and pair and Cantor remains available to the reward system.
6. **GIVEN** a malformed or unsupported profile file, **WHEN** the game loads, **THEN** it reports the error and leaves the original file unchanged.
7. **GIVEN** the Chord Book UI is open, **WHEN** it is viewed at the minimum and maximum supported resolutions, **THEN** its entries, unlock summary, and close control remain visible and usable.
8. A retained screenshot of the Chord Book is stored under `production/qa/evidence/story-012-chord-book-built-out/`.
