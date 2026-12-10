<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Game Brief: Procession UI Sample

## In your words
"a sample ui based on the art-bible"
1. Screens: March / combat HUD, Arrangement screen
2. Build in: Browser sketch

**Pitch:** Two screens of The Procession drawn as the art bible describes: black funeral mourners march under a sunset sky, and only their song glows.

**Genre:** UI sample for a side-scrolling musical auto-battler *(inferred (strong))*

**Controls:** On the March, Space or click taps the baton. On Arrangement, drag a hero or click two to swap them. Tab switches screens, up/down changes the swell step, P turns screen pulse on or off. *(guessed)*

**Question:** Can you tell figures, world and music apart at a glance, and say which neighbours made which chord? *(inferred (strong))*

**Hooks:** The line order is the melody, shown only through glyphs, bands of light and a ribbon banner.

**Intent:** no goal to reach *(provisional)* · soft or no failure *(provisional)*

## Look and references
- Look: flat vector cutout figures in Mourner Ink on a gradient sky (K0-K6), with three parallax layers. Notes have a white core, hue halo and black keyline. Chords are bands of light, and the baton is the one white diagonal. UI is funeral stationery: Ink cards with thick borders, Bone text, Brass for selection, swallowtail ribbons. Every figure is drawn, with no emoji, no eyes and no plain circles.
- References: `design/art/art-bible.md`, including its Patapon, Reiniger, Mary Blair and Victorian mourning stationery notes.
- View: 2D · Camera: fixed side-on; closer, on a raised stage, in Arrangement.

## First minute
The March opens with Drum, Horn, Bell and Viol strutting at 120 BPM. Each plays on its beat, and a glyph rises above its head. Drum and Horn start adjacent, so a band joins them and a THUNDER banner shows both glyphs. Tap the baton and it lands on the next downbeat. Press Tab, swap two heroes, see the faint bands change, and march again. *(guessed)*

## Challenge
None: this is a look sample. Enemies and HP bars are there to show their styling, and nothing can be lost. *(provisional)*

## Core loop
- Watch the line play and read the chords.
- Reorder it, and see and hear different chords.

## Goal & fail state
- A session is complete once you've seen both screens across the swell steps. No win or loss. *(provisional)*

## Features
- [x] March HUD: HP ribbons under feet, crimson enemy HP bars, layer pips, pause button, baton (ready, queued, dim)
- [x] Four distinct hero silhouettes and a jagged enemy clump
- [x] Note glyphs, chord bands and ribbon banners (THUNDER, REQUIEM WARD, DIRGE)
- [x] Arrangement screen: raised stage, glyph previews, 40% bands between harmonizing neighbours
- [x] Swell preview K0-K6 with parade props, beat pulse and a reduce-pulse toggle
- [ ] Simple generated tones, with mute *(guessed)*

## Keep
-

## Avoid
- No rhythm grading.
- UI never glows or pulses.
- No green-for-heal.

## Out of scope
- Real combat rules and balance
- Menu, reward, victory and defeat screens
- Godot code or any change to `src/`

## Build order
1. March screen on the beat
2. Arrangement screen
3. Swell steps and accessibility toggle

---
**Kill condition:** you can't say which pair made a chord. *(guessed)*
