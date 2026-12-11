# Story 017: Adventurous band visual direction

> **Epic**: The Procession
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-11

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
- [ ] The running game shows two adjacent musician columns firing a chord, one enemy, a simple background and clear chord feedback in retained screenshots at 1280x720. The user compares them with the current screen before the rest is built; the brief's restyle stop condition applies after two tries.

**Figures**
- [ ] Musician-heroes use bold, rounded, dark silhouettes with oversized instruments; the instrument and body silhouette distinguish each hero without relying on color.
- [ ] Hero columns and matching-stack indicators remain distinct at a provisional 48 px height and at the smallest mobile rendering. A stack indicator does not resemble another beat column.
- [ ] Enemies are distinguishable from allies by silhouette, position, and motion; color is not the sole cue.
- [ ] A fallen hero column reads as a silent rest without being mistaken for the end of the run.

**World and chord feedback**
- [ ] The background uses simple forms and remains lower in prominence than heroes, musical cues, and combat information. No location, culture, or specific scenery is assumed.
- [ ] The current run-long Crescendo may warm the world, but exact hues and progression remain open and the music stays the brightest visual element.
- [ ] Chord and note feedback uses distinct glyphs and remains legible in grayscale; color is not the only cue.

**HUD, names and exports**
- [ ] March, Camp, and fight screens retain readable controls, status, and chord feedback; drag, tap-to-swap, and baton interactions still work, with swap targets of 64 px or more.
- [ ] "Dirge" is renamed "Stomp" and "Requiem Ward" "Echo Ward" on screen and in the data; no funeral or mourning wording appears in player-visible text.
- [ ] Four hero columns stay readable at 1280x720 and at phone size; gameplay-facing values remain data-driven; Web and Windows exports include the new assets.

---

## Implementation Notes

- Build the style test first and stop: show the screenshots and let the user judge against the restyle stop condition (brief, Kill condition) before the remaining musicians, enemies, backdrop and HUD.
- Visual reference: `design/art/silhouette-mockup.png` is a loose mock-up, not a tracing source. Keep original characters and avoid copying specific characters, interfaces, or graphic language from references.
- Keep the game's hero-to-glyph assignments (story 003) and baton position (story 007). Land Story 019 first; it replaces the separate back-row hero model with matching duplicates in one column and changes the same screen files.
- Follow `design/art/art-bible.md`: the visual direction is provisional; exact species, props, setting, and palette remain open until the style test is reviewed.
- Preserve the current `GameAudio`/`ChipSynth` and run-long Crescendo architecture.
- Godot 4.7 `CanvasItem` lines have no antialiasing feather: draw outlines as polygons or wider (art bible §8). Check the cost of glow and grain on the web build.
- Colours, sizes and timings go in `data/config.json`, never hardcoded.

---

## Out of Scope

- Swell-driven sky changes and layer pips (story 011)
- A named boss or run destination
- Defining final hero species, props, setting, and palette
- Reworking the run-long Crescendo or audio architecture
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
- data/harmonies/stomp.tres
- data/harmonies/echo_ward.tres

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: retained screenshots of the style test and of each screen touched (March, Camp, a fight with a chord) in `production/qa/evidence/story-017-adventurous-band-visual-direction/`, plus a greyscale copy and a phone-sized copy of the chord screenshot

**Status**: [ ] User judgement still pending

Fresh 1280x720 style-test capture:
`production/qa/evidence/story-017-adventurous-band-visual-direction/01-style-test00000066.png`

---

## Dependencies

- Depends on: `production/epics/the-procession/story-019-hero-stacks-and-switching.md`, `production/epics/the-procession/story-003-harmony-table.md`, `production/epics/the-procession/story-007-baton-tap.md`
- Unlocks: None
