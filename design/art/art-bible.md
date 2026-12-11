# Art Bible: The Procession

> **Status**: Draft
> **Owned By**: art-director
> **Last Updated**: 2026-12-12
> **Art Director Sign-Off (AD-ART-BIBLE)**: SKIPPED 2026-12-11 — solo mode

This working bible follows the current game concept's provisional visual
identity anchor. The earlier funeral-procession direction is superseded; world
props, character details, and the run destination remain open for design.

## 1. Visual Identity Statement

**Rule:** Keep musician-heroes darkest, the song brightest, and the world
between; let the adventurous band—not borrowed funeral imagery—own the frame.

- **Make the formation readable (Pillar 1: Neighbours Make the Build).**
  Distinguish each hero column and the neighbors that form a chord. **Test:**
  when silhouettes overlap or cluster, can a player still tell which heroes
  stand next to each other?
- **Make loss visible in the music (Pillar 2: Every Fallen Column Changes the
  Song).** A fallen column's musical light and activity stop, and the changed
  formation remains legible. **Test:** can a player identify which voice and
  column were lost without mistaking the event for a run ending?
- **Swell without obscuring play (Pillars 3 and 4: Swell to the Finale; One
  Thumb, One Baton).** Build visual energy with the musical swell while keeping
  the baton and essential combat information clear. **Test:** at the fullest
  swell, can a player still find and understand the next tap?

The value hierarchy is a draft constraint, not a finished palette: musician
silhouettes stay darkest, the world remains between them and the musical
highlights, and the song alone may glow. World colors and specific character
details remain undecided.

## 2. Mood & Atmosphere

The game is a stylized 2D world, not a physically lit scene. Flat color fields,
contrast, musical marks, and beat-timed motion carry mood. Exact area palettes,
lighting colors, and the broader color progression remain open.

| State | Emotional target | Lighting and contrast | Descriptors | Energy | Mood carrier |
|---|---|---|---|---|---|
| Main menu | Inviting anticipation before the band starts | Calm mid-value field; no combat pulse; musical cue is the only glow | curious, open, confident, rhythmic | Low | A clear view of the band or its musical identity; exact staging open |
| Arrangement / reward | Deliberate, rewarding choice | Stable flat fields; reduced motion; neighbor and candidate silhouettes remain distinct | focused, exploratory, readable, expectant | Low–medium | Formation and chord previews, without a combat pulse |
| Combat | Adventurous momentum as the band acts | Strong silhouette separation; beat pulse is brief and restrained; music remains the brightest element | lively, rhythmic, bold, rising | High | Notes and chord feedback connect to the acting columns |
| Column falls | A sharp loss, followed by adaptation | Brief reduction in musical light/activity; no flash or full-screen wash | abrupt, clear, consequential, recoverable | Brief dip | The missing column and its silenced voice are both visible |
| Fight victory | Release and a satisfying resolution | Hold the scene long enough to read the result; resolve the active music without a new world-color jump | relieved, triumphant, energetic, clear | High, then easing | Formation and result feedback; flourish treatment open |
| Run end | Clear closure, whether the run succeeds or ends | Contrast remains readable; outcome is conveyed without relying on color alone | conclusive, memorable, legible, distinct | Variable | Run result and final musical state; destination and staging open |

**Design tests**
- Can players distinguish setup, active combat, column loss, and fight result
  without relying on new lore or scenery?
- In grayscale, do musician silhouettes remain darkest and music remain
  brightest?
- Is the pulse perceptible without obscuring notes, heroes, or touch targets?
- Keep detailed staging and scene-specific lighting open until the world and
  run destination are designed.

## 3. Shape Language

**Heroes (Pillars 1 and 2)**
- Use bold, dark silhouettes and distinctive weapons. Identify a hero by
  body and weapon silhouette, not color alone.
- Keep each column distinct in the compact side-on formation. Archetype shapes,
  proportions, faces, and costume details remain open until concept art.
- Show a matching stack consistently, but do not let its marker obscure the
  hero or resemble a separate column.

**Formation and musical feedback (Pillars 1 and 4)**
- Keep column boundaries and neighbor relationships easy to parse; adjacency
  is gameplay information.
- Give notes distinct closed glyphs. Chord feedback must visually connect the
  relevant neighboring columns. Give the baton a simple, immediately
  recognizable tap shape.
- Music marks, UI icons, and character silhouettes must not be confused with
  each other.

**Threats, world, and UI**
- Enemy forms and world geometry are not yet designed. Distinguish threats from
  allies by silhouette, position, and motion; never depend on color alone.
- Keep environmental shapes simpler and lower in contrast than musician
  silhouettes and important combat information.
- Use a simple UI shape grammar that is visually distinct from note glyphs and
  hero silhouettes. Avoid glow except for music.

**Hierarchy and design tests**
1. Important combat information and musical feedback remain readable.
2. Music is the brightest visual element; musician silhouettes remain darkest.
3. UI and world detail support, but never obscure, the formation.
- At a provisional 48 px hero height, can a player distinguish the silhouette
  and weapon? Validate again at the smallest actual mobile rendering.
- Can a player see which columns are neighbors and which chord pair fired?
- At the fullest swell, are the baton and touch targets still clear?

## 4. Color System

**Value and light hierarchy**
- Musicians are the darkest major forms; the world stays between them and the
  brightest musical marks.
- Music uses a near-white core, a distinct hue halo, and a dark keyline.
- Music is the only glow. The world, UI, and non-musical effects do not use
  competing glow or white cores.
- Keep this hierarchy legible in grayscale. Exact luma and saturation limits
  are not set; establish them with the first color-key and device tests.

**Provisional palette roles** — the roles constrain future swatches; only the
musician-dark / music-bright relationship is locked. Choose exact world, note,
and UI swatches in a later color-key pass before asset production.

| Color role | Meaning and use | Status |
|---|---|---|
| Music core | Active note, chord, or baton cue; near-white and highest-value | Required; exact white point to validate |
| Music halos (up to 7 hues) | Note identity; hue supports, but never replaces, its glyph | Circle-of-fifths ordering is provisional; hues open |
| Music keyline | Separates musical marks from any background | Dark, high-contrast outline; exact swatch and width open |
| Musician ink | Keeps the band darkest and silhouettes readable | Near-black; exact swatch open |
| World base | Flat, saturated fields with value between ink and music | Exact hue/value range open |
| World accent | Adds area variety without becoming brighter than music | Exact hues and progression open |
| UI neutral / status accent | Keeps text, controls, and status legible without glow | Exact swatches and semantic mapping open |

**Semantic meaning**
- Note hue identifies musical notes, not their gameplay role. Glyph, label, or
  other non-color cue carries the meaning; exact note hues and gameplay
  semantics remain open.
- Use a distinct non-color cue for danger, reward, and status information.
  Final semantic colors remain open until UI and combat information are
  designed.
- Test the band, music marks, and touch-relevant UI over light and dark world
  fields. Use persistent glyphs and outlines so important cues survive
  grayscale and color-vision differences.

**Color progression**
- The current run-long Crescendo may warm the world. The palette and exact
  progression remain open and must preserve the musician-dark / music-bright
  hierarchy.
- Keep any downbeat pulse restrained, never a white flash, and provide a
  reduce-pulse option. Exact timing, scale, and color values remain open.

**Note hue set**
- Use no more than seven note hues, ordered by circle-of-fifths position as a
  provisional direction. The note set and exact hue spacing are not defined
  here.
- Give each note a persistent, distinct geometric glyph. A near-white core,
  hue halo, and dark keyline are the intended musical mark; exact swatches and
  minimum widths await testing at the target display size.
- Chords connect the relevant neighboring columns. The baton remains a clear
  single-tap cue; its exact shape is open.

**UI palette**
- UI must remain readable over the world and visually distinct from musical
  marks. Exact neutrals, selection, and status colors remain open.
- UI does not glow. Note hues appear only with their glyph, never as hue alone.
- Confirm text contrast and any luma limits on the target display; no numeric
  UI contrast budget is set yet.

**Design tests**
- Can every note identity be recognized with color removed?
- Are musician silhouettes, music marks, and critical UI distinguishable in
  grayscale?
- Do selected swatches remain legible against every tested world field?

## 5. Character Design Direction

**Player archetype:** The player leads the band through formation choices and
one clear baton tap; the conductor need not be a separate on-screen character.
Keep the baton action recognizable without defining its final shape here.

**Provisional hero concept**
- The heroes are members of one creature family: compact dark bodies, slender
  limbs, oversized angular masks, and expressive side-scrolling movement.
- Heroes carry weapons rather than instruments or gauntlets. Their attacks
  follow the beat; music comes from elsewhere. The weapon and pose help
  distinguish each hero without relying on color.
- **Spear bearer:** a running creature carrying a long, forward-facing spear,
  with a blue-gray mask and restrained teal and gold accents. A bright cyan
  visor is a flat, non-glowing accent subordinate to active music.
- A bright blue sky fading into pale mist and layered blue scenery are a
  provisional image-prompt direction, not a locked world palette or setting.
- This visual concept differs from the instrument-based roster in the game
  brief and existing implementation; their reconciliation is still open.

**Reusable image-generation prompt**

> Design an original **[hero role]** for a 2D side-scrolling game. A small, dark
> creature with a compact body, slender limbs, an oversized angular mask, and a
> dynamic running pose. It carries **[weapon]**, clearly recognizable in
> silhouette. Restrained teal and gold accents; bright cyan visor. Bold graphic
> shapes, clean edges, and expressive movement. Layered blue scenery fades into
> pale mist behind a dark foreground. Side-on game view, 16:9 composition. No
> instruments, gauntlets, text, or logos.

**Tell-apart at a glance**
- **Heroes:** bold, dark silhouettes with distinctive weapons. Body and
  weapon silhouettes identify each hero; exact archetypes remain open.
- **Reference-informed design:** use *Patapon 3* and *Ratatan* selectively for
  clear identities, readable silhouettes, and expressive poses,
  not as character templates. Keep species, proportions, faces, costumes, and
  weapon designs original and open.
- **Matching stacks:** show each match as an additional full hero entity, not
  just a number or badge. Keep matching heroes within one column footprint
  with a shared state; avoid suggesting an extra column, beat, or action.
  Exact placement remains open.
- **Recruit / switch candidates:** remain visually distinct from active
  columns; exact offer presentation is open.
- **Enemies and other characters:** their forms are undecided. Separate them
  from allies with silhouette, position, and motion, not color alone.
- **Fallen column:** communicate both the missing hero and the instrument voice
  that has stopped; the exact transition and timing remain open.

**Pose, expression, and animation**
- Use posture, weapon angle, and beat-timed movement to communicate personality
  and action. Facial features are optional and not yet decided.
- Keep performance readable at the game's side-on camera. The musical swell
  may add motion, but must not hide formation or touch targets.
- Prefer reusable part rotation and translation where it supports clarity;
  animation technique is a production choice, not a visual identity rule.

**Detail and legibility**
- The strongest identifying feature should remain visible in a solid-black
  thumbnail. Use 48 px tall as a provisional check, then verify at the
  smallest actual mobile rendering.
- Put character detail where it helps distinguish the silhouette or weapon.
  Do not depend on fine interior detail, color, or small text.
- Check musician contrast against every environment palette under consideration.

## 6. Environment Design Language

**World identity remains open**
- The game concept defines an adventurous band and a flat, saturated world,
  but has not chosen a location, culture, architecture, or run destination.
  Do not assume cemeteries, gothic motifs, or any specific cultural tradition.
- Let area identity emerge through distinct shape sets and color keys after
  the world is designed. Environmental storytelling should support the band
  and adventure without adding unapproved lore.

**Geometry and texture**
- Prefer broad, simple forms and flat color fields, as called for by the
  provisional visual anchor. Keep environmental silhouettes and detail lower
  in prominence than musicians, music cues, and combat information.
- Avoid texture, gradients, or small decorative detail when they reduce
  silhouette clarity or compete with the music. Any exception should have a
  clear readability purpose.
- **Test:** in a gameplay screenshot, can the player immediately find the hero
  columns, neighboring pairs, and musical cues?

**Density and storytelling**
- Keep the active formation and likely combat information area visually clear.
  Establish prop density only after camera framing and level layouts exist.
- Use environment changes to support the adventurous mood, but do not assume
  extra parade props or unrelated world changes at each music swell. World
  color may follow the current run-long Crescendo (Section 4).
- Keep props and landmarks distinct from hero weapons and note glyphs.

**Legibility check:** musician silhouettes stay darkest, the world stays
between them and the music, and the world remains quieter in shape and detail.
Validate this across each planned area before production.

## 7. UI/HUD Visual Direction

### Art view

**Keep essential combat information prominent**
- Use screen-space UI for controls, status, and information that must be read
  quickly. Diegetic presentation is optional and must not hide formation or
  combat cues.
- Show chord feedback with both the participating note glyphs and a concise
  label or equivalent non-color cue. The exact banner or placement is open.
- Make the single-tap baton action immediately recognizable. The status UI
  must not imply rhythm grading or precision timing.

**Typography and icons**
- Use a clear, high-legibility typeface with a distinct hierarchy for titles,
  labels, and numbers. Avoid decorative detail that harms small-screen reading.
- Use simple, high-contrast icons. Reserve note glyphs for musical identity;
  other UI icons must not resemble them.
- UI does not glow. Motion may acknowledge the beat, but it does not pulse
  continuously or compete with the music.

### UX view

**Interaction fit**
- Support touch-first formation changes between fights and the single baton tap
  during combat. Provide keyboard and gamepad alternatives on desktop.
- Give the baton an immediate queued/pressed response even when its effect
  resolves on the next downbeat; the tap must not appear ignored.
- Keep critical status and formation information out of likely thumb-covered
  regions. Validate placement on phone-sized screens.

**Readability and accessibility floor**
- Use 18 px body and number text at the 720p reference size, with no essential
  information below 16 px. Support text scaling and resolution changes.
- Keep note glyphs visible by default; color never carries note or status
  meaning alone.
- Provide a reduce-screen-pulse option. Avoid flashes and persistent pulsing.
- Verify that the player can tell which chord fired and which columns
  participated without relying on color alone.

**Open UX decisions:** exact HUD placement, health/status display, chord-label
duration, and platform-specific target sizes need prototype validation. No art
versus UX conflict has yet been formally accepted.

## 8. Asset Standards

### Art view

- **Source format:** SVG is preferred for scalable flat-color art; use one
  source per reusable character part, prop, glyph, or UI element. Fonts may be
  OTF/TTF, subject to licensing and platform support.
- **Naming:** `[category]_[name]_[part]_[variant].[ext]` in snake_case, matching
  `project.yaml` `naming.files`. Categories: `hero`, `enemy`, `env`, `ui`,
  `glyph`, `fx`; reserve `boss` for a designed boss. Examples:
  `hero_column_body_01.svg`, `glyph_note_01.svg`,
  `fx_music_halo_01.svg`, `ui_baton_button_01.svg`.
- **Resolution:** use 1280×720 as a provisional composition reference. Keep
  vector sources; a 2× raster/import scale is the current starting point, not
  a fixed memory requirement.
- **Light assets:** use a reusable music halo/core treatment. No glow is baked
  into heroes, the world, or UI.
- **Sky:** keep the existing runtime gradient for the run-long Crescendo; exact
  colors and broader progression remain open.
- **LOD:** one 2D asset set is sufficient initially. Check hero/weapon
  readability at the 48 px provisional thumbnail and at actual mobile sizes.
- **Export rules:** favor flat fills and simple shapes. Keep musical keylines
  robust at target resolution; avoid baked glow, shadow, or texture that
  competes with the song or weakens silhouettes.

### Technical view

- **Stated budgets:** 60 fps, 16.6 ms frame (`.claude/docs/technical-preferences.md`).
  **No draw-call budget set. No memory ceiling set.** Neither is assumed here.
  That file's platform line ("PC (3D…)") is stale for this 2D Web/Windows/Android
  game — fix via `/project-settings`.
- **Renderer:** Compatibility = OpenGL 3.3 / WebGL 2
  (`docs/engine-reference/godot/modules/rendering.md`).
- **Lines:** in 4.7, `CanvasItem` lines have no antialiasing feather and look
  thinner (`breaking-changes.md`). Bake note keylines and chord centre lines
  into sprites, or draw them wider.
- **Stretch:** new 4.7 projects default to `canvas_items` / `expand`
  (`breaking-changes.md`). 2× art is downscaled at 720p — check filtering and
  mipmaps. *[UNVERIFIED: exact filter/mipmap behaviour]*
- **SVG import:** rasterized to a texture at an import scale; not vector at
  runtime. *[UNVERIFIED against the pinned reference — confirm in the editor]*
- **Compression:** flat hard-edged art shows edge artifacts under lossy GPU
  compression → **lossless** for figures and glyphs. *[UNVERIFIED: Web and
  Android compression formats]*
- **Glow overdraw:** additive sprites stack. One glow sprite per note (core +
  halo in one tinted sprite). No overdraw budget set — provisional until
  `/perf-profile`.
- **Draw calls:** pack parts per category into shared atlases to aid batching.
  *[UNVERIFIED: batching behaviour in Compatibility on 4.7]*

### Decision (art vs technical, provisional)

| Ideal (art) | Constrained (technical) | Trade-off | Current direction |
|---|---|---|---|
| 2× raster: crisp at 1440p and on high-DPI phones | 1× (720p native): ¼ the texture memory; no memory ceiling is set and Android comes later | 2× costs 4× texture memory per asset; sources are SVG, so the import scale can change later without redrawing | Start at 2× for prototypes; revisit after profiling and before Android export |

## 9. Reference Direction

These references are selective technique guides, not templates. Retain the
current hierarchy: musicians darkest, the song brightest, and the world in
between. Music remains the only glow, with a near-white core, hue halo, and
dark keyline; note identity is glyph-first. Keep the downbeat pulse gentle and
avoid white flashes. The named character-design cues below may inform the
Procession's original cast, but do not copy exact characters, silhouettes,
props, palettes, interfaces, or graphic language. Do not infer a specific
world, culture, or lore from these references; the game's palette progression
remains open.

- **Patapon 3 — Provisional.** *Take:* compact, readable hero
  identities. *Avoid:* recognizable character proportions, facial marks,
  costume shapes, instrument designs, symbols, and interface treatments.
- **Ratatan — Provisional.** *Take:* expressive poses and varied silhouettes
  within a cohesive ensemble. *Avoid:* recognizable character designs,
  costume or instrument motifs, color schemes, staging, and graphic
  treatments.
- **Badland — Provisional.** *Take:* use layered silhouette contrast and
  negative space to separate foreground action from a readable world. *Avoid:*
  its monochrome, ominous mood, creature designs, and hazard-focused staging;
  The Procession should retain its brighter musical focus.
- **Monument Valley — Provisional.** *Take:* simplify forms and compositions so
  spaces read quickly on a small screen. *Avoid:* impossible-geometry puzzles,
  distinctive architectural motifs, and its specific visual compositions;
  this is not a prescription for the game's geography or props.
- **Gris — Provisional.** *Take:* let broad color changes help distinguish
  visual states or stages while preserving a coherent overall image. *Avoid:*
  its watercolor treatment, specific palette, and symbolic narrative
  associations; the game's palette progression remains undecided.
