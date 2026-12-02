# Story 014: Art bible pass: March HUD and Arrangement screen

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Look and references

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

**Backdrop**
- [ ] A runtime gradient from the K0–K6 data values (art bible §4), at one fixed configured step, replaces the flat sky; three flat parallax layers sit at 22% luma or more, with unlit street lamps, about one mid-layer prop per bar and nothing overlapping the line
- [ ] The downbeat lifts the horizon by 6 luma points at most (never above 70%) with a small scale bump and no flash; a "Reduce screen pulse" toggle on the camp screen removes the lift and keeps scale at 1% or less

**Figures**
- [ ] Drum, Horn, Bell, Viol and every stacked chord hero have distinct Ink (#121014) silhouettes with a covered head and no eyes; the four base heroes carry their art bible §2 prop and instrument; each is nameable in solid black at 48 px tall
- [ ] Heroes are 96–140 px tall at 720p, and the whole figure, instrument included, is at least 1.5× as tall as wide (Drum 1.1×)
- [ ] Each hero has a strut and an act pose made only by rotating and translating parts
- [ ] Enemies are wide, low, jagged, face left, are never lit and have no eyes; each kind has its own outline, and crimson cracks show only as the attack tell

**HUD and Arrangement**
- [ ] Plates, buttons and meters are Ink cards with thick borders, Bone text and Brass for selection, and never glow or pulse; no text is under 16 px, and the display serif is used only at 28 px or more
- [ ] Chord popups are swallowtail ribbons with both note glyphs and the chord name, held at least one bar; hero HP is a ribbon under the feet, and enemy HP a crimson-on-Ink bar above the enemy
- [ ] Arrangement shows a raised stage, a closer camera, a half-saturation held sky, unlit glyph previews and 40% chord bands between harmonizing neighbours that update on every swap
- [ ] Drag and tap-to-swap, note glyphs, chord flash, hit feedback and the baton work as before, with swap targets of 64 px or more

---

## Implementation Notes

- Build in order: backdrop, figures, then HUD and Arrangement.
- Instruments are held upright or close to the body to meet the whole-figure ratio (decided 2026-12-02).
- Keep the game's hero-to-glyph assignments (story 003) and baton position (story 007).
- Chord hero silhouettes are new design work: the art bible does not define them.
- Visual reference: `prototypes/procession-ui-sample/` (not yet played; its glyph assignments differ and its hero proportions miss the ratio). Do not copy or import its code.
- Colours, sizes and timings go in `data/config.json`, never hardcoded.
- Godot 4.7 `CanvasItem` lines have no antialiasing feather: draw outlines as polygons or wider (art bible §8).

---

## Out of Scope

- Swell-driven sky changes and layer pips (story 011)
- A pause button (new behaviour, not restyling)
- Menu, reward-card and end-screen restyles

---

## Files

- src/ui/world_view.gd
- src/ui/mourner_shapes.gd
- src/ui/stationery.gd
- src/ui/run_demo.gd
- src/ui/line_view.gd
- src/ui/enemy_view.gd
- src/ui/reorder_screen.gd
- src/ui/chord_popup.gd
- src/ui/crescendo_meter.gd
- src/ui/baton_fx.gd
- data/config.json
- data/config-notes.md
- assets/fonts/noto_serif_display.ttf
- assets/fonts/noto_serif_display.ttf.import
- assets/fonts/OFL.txt

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of each screen touched (March, Arrangement) in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-005-reorder.md`, `production/epics/the-procession/story-007-baton-tap.md`, `production/epics/the-procession/story-009-crescendo-thin.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 10/10 passing (none deferred); criterion 6 with an accepted gap
**Deviations**: Advisory: grey enemy hit flash against "never lit" (kept by user); fight card sits under the offer header and toggle focus looks like On (left by user); outline shapes and road-mark sizes written in code; `assets/fonts/OFL.txt` not in the export include filter (story 008), no export run; Brute 110 px exceeds the art bible's 0.8x hero height. Out of scope: `.godot/global_script_class_cache.cfg` updated by import.
**Test Evidence**: `production/qa/evidence/story-014-art-bible-pass/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Sky fixed at step K3 (`world`, `config.json`) · kept 2026-12-02
- Props are cypress, iron lamp and tomb roof; hills and two mausoleums far behind (`world_view.gd`) · kept 2026-12-02
- One prop per bar; far layer 0.25x, road 1.6x (`world`) · kept 2026-12-02
- Pulse fades over 1 beat and moves the world and figures, not the UI (`world.pulse`, `world_view.gd`) · kept 2026-12-02
- Backdrop scrolls only in fights and the result pause (`run_demo.gd`) · kept 2026-12-02
- Mid props hide near the line (62 px zone, 60 px fade); far hills still show behind it (`world.line_clearing`) · kept 2026-12-02
- Baton dim still darkens the sky fully (`world_view.gd`) · kept 2026-12-02
- Seven hero designs, including Lute headstone, Flute parasol, Cantor bonnet and wreath staff (`mourner_shapes.gd`) · kept 2026-12-02
- Wisps crow-like, Brute a bramble mass (`mourner_shapes.gd`) · kept 2026-12-02
- Heroes 102-122 px; stacked row 20 px higher than before (`figures`, `line_view`) · kept 2026-12-02
- A foot lands when a musician plays; act pose 0.75 beat; figures still off the march (`line_view.gd`, `figures`) · kept 2026-12-02
- Enemies rear 8 degrees with crimson cracks 1 beat before attacking (`enemy_view`) · kept 2026-12-02
- Chord names are Bone, replacing story 003's hue blend (`chord_popup.gd`) · kept 2026-12-02
- Display serif is Noto Serif Display, weight 700, width 70 (`stationery`) · kept 2026-12-02
- Cards are slightly see-through Ink; chord ribbons have Brass rules (`stationery`) · kept 2026-12-02
- Hero HP ribbons show lost health as dark, not crimson (`stationery.gd`) · kept 2026-12-02
- Ribbons last 4.5 beats, stack upward when overlapping, draw over HUD cards (`harmony`, `line_view.gd`) · kept 2026-12-02
- Baton card 240 x 60; empty charge pips have a Bone frame (`baton_view`) · kept 2026-12-02
- Fight title and ward share one card (`enemy_view.gd`) · kept 2026-12-02
- Camp camera zoom 1.12; raised stage in two muted plum tones (`reorder`) · kept 2026-12-02
- Camp chord-list header is Bone, replacing story 005's Brass (`reorder_screen.gd`) · kept 2026-12-02
- Name and HP cards under each musician; empty slots read "Rest" (`reorder_screen.gd`) · kept 2026-12-02
- Pulse toggle top left, "Reduce screen pulse: On/Off", not saved between launches (`reorder`, `reorder_screen.gd`) · kept 2026-12-02
