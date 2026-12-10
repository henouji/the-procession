# Story 017: Animal silhouette restyle

> **Epic**: The Procession
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-03

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 7

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

**Style test (build first, then stop for the user's judgement)**
- [ ] The running game shows the bear (Drum) and heron (Viol) adjacent and firing a chord, one enemy, the twilight backdrop and a chord ribbon, in retained screenshots at 1280x720. The user compares them with the current screen before the rest is built; the brief's restyle stop condition applies after two tries

**Figures**
- [ ] The seven musicians are black animal silhouettes: hare (Flute), fox (Lute), tortoise (Bell), frog (Cantor), bear (Drum), heron (Viol), elephant (Horn). Each has two glowing eyes and a warm rim, is 96-140 px tall at 720p, and is nameable in solid black at 48 px
- [ ] Instruments and notes glow in their pitch colours, and every pitch keeps its own note shape
- [ ] Enemies (Wisp, Brute) are jagged, blue-black with a cold rim and glowing eyes, face left, and each kind has its own outline; no round one-eyed bodies
- [ ] A fallen musician still becomes a silent rest, and the state reads clearly in the new look

**World and chord feedback**
- [ ] The backdrop is a twilight gradient from indigo to burnt orange with a low sun, layered hazy hills, distant arches, towers and banners, and light paper grain, at one fixed configured step (swell-driven change stays in story 011)
- [ ] Chord bands and notes are solid shapes that stay visible against the sky in a greyscale copy of the screenshot; ribbons are cream with dark lettering and show both note shapes

**HUD, names and exports**
- [ ] Plates, buttons, meters, HP ribbons and chord ribbons on the March, Camp and fight screens are restyled; drag, tap-to-swap and the baton work as before, with swap targets of 64 px or more
- [ ] "Dirge" is renamed "Stomp" and "Requiem Ward" "Echo Ward" on screen and in the data; no funeral or mourning wording appears in player-visible text
- [ ] Eight figures in four columns stay readable at 1280x720 and shrunk to phone size; colours and sizes are in `data/config.json`; Web and Windows exports still include the new files

---

## Implementation Notes

- Build the style test first and stop: show the screenshots and let the user judge against the restyle stop condition (brief, Kill condition) before the remaining musicians, enemies, backdrop and HUD.
- Visual reference: `design/art/silhouette-mockup.png` (a loose mock-up: do not trace it). Original characters only: no one-eyed round warriors, tribal masks or totems.
- Keep the game's hero-to-glyph assignments (story 003) and baton position (story 007). Land story 016 first: it changes the same screen files.
- `design/art/art-bible.md` describes the earlier funeral-themed look: its silhouette, palette and sky rules may carry over, its funeral content does not. A rewrite waits for the style test.
- Godot 4.7 `CanvasItem` lines have no antialiasing feather: draw outlines as polygons or wider (art bible §8). Check the cost of glow and grain on the web build.
- Colours, sizes and timings go in `data/config.json`, never hardcoded.

---

## Out of Scope

- Swell-driven sky changes and layer pips (story 011)
- The Hush King (renamed boss, not built)
- Rewriting the art bible
- Menu and end-screen restyles beyond what the screens above need

---

## Files

- src/ui/animal_shapes.gd
- src/ui/twilight_backdrop.gd
- src/ui/style_test.gd
- src/ui/style_test.tscn
- src/ui/line_view.gd
- src/ui/chord_popup.gd
- src/ui/stationery.gd
- src/ui/enemy_view.gd
- src/ui/world_view.gd
- src/ui/reorder_screen.gd
- src/ui/run_demo.gd
- src/ui/baton_fx.gd
- src/ui/crescendo_meter.gd
- data/config.json
- data/config-notes.md
- data/harmonies/dirge.tres
- data/harmonies/requiem_ward.tres

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: retained screenshots of the style test and of each screen touched (March, Camp, a fight with a chord) in `production/qa/evidence/story-017-animal-silhouette-restyle/`, plus a greyscale copy and a phone-sized copy of the chord screenshot

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-016-back-row-stacking.md`, `production/epics/the-procession/story-003-harmony-table.md`, `production/epics/the-procession/story-007-baton-tap.md`
- Unlocks: None
