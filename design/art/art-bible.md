# Art Bible: The Procession

> **Status**: Draft
> **Owned By**: art-director
> **Last Updated**: 2026-12-02
> **Art Director Sign-Off (AD-ART-BIBLE)**: SKIPPED 2026-12-02 — solo mode

`/art-bible` writes these nine sections in this order and replaces each
section's `[To be designed]` line as that section is approved. A section still
holding its placeholder is incomplete; a later run fills only those.

## 1. Visual Identity Statement

Revises the concept's anchor ("Only the Music Has Color") toward Patapon's
techniques (coloured world, black figures, beat-pulsing frame, flat graphic
shapes), with a darkly playful tone. The techniques are taken; the identity is not.

**Rule:**
> **"The mourners are the darkest thing on screen, the song is the brightest, and the world lives in between."**

- A value order: black figures < mid-tone world < white-core music.
  Any asset can be checked against it in a greyscale screenshot.

**P1. The Song Is the Only Light** (Pillar 1: Neighbours Make the Build)
- Only notes, chord bands and the baton glow: near-white core + saturated hue
  halo + black keyline, so they read on any sky.
- Note identity = glyph first, hue second. Hues follow circle-of-fifths order.
- A chord = a band of blended light between two adjacent heroes.
- The world may be saturated, never luminous. No other element gets a white
  core or bloom.
- **Test:** if it's unclear whether something should glow, it glows only if it
  is a note, a chord or the baton. Otherwise it stays flat.

**P2. Every Mourner Is a Funeral Object That Walks** (Pillar 2: Every Death Changes the Song)
- Bold, round, graphic black silhouettes. Each one = one mourning prop + one
  oversized instrument.
- Faces always covered (veil, hood, mask, top hat). **No eyes**; personality
  is carried by posture, props and the strut.
- Starting body shapes for concept art (not final): Drum = squat urn,
  Horn = tall stovepipe hat, Bell = bell-skirted veiled widow, Viol = narrow
  coffin-lid shape.
- Enemies are wide, low, jagged. The Mourning King is the only figure taller
  than the line.
- Death = a light goes out: the instrument glow dies, the figure flattens to a
  hollow outline, then the line closes up.
- **Test:** if a silhouette is unclear, pick the version a player can name in
  solid black at thumbnail size, from prop + instrument alone (also serves
  Pillar 4: phone screen, thumb over it).

**P3. The Frame Breathes With the Song** (Pillar 3: Swell to the Finale)
- The downbeat drives a whole-frame pulse: scale bump + sky-gradient lift. No
  full-screen white flash.
- Each harmony layer added = one visible step up (sky saturation and
  brightness, glyph trails, figure bounce). Each death = one step down.
- Across the run the palette climbs from dusk dirge to jazz-funeral
  celebration, peaking at the Mourning King.
- The baton tap snaps to the next downbeat and shows no accuracy grading.
- **Test:** if a screen effect is in question, keep it only if it is tied to
  the beat or to layers gained or lost. Never pulse on non-music events.

**Carried constraints** (resolved in Sections 4 and 7)
- At full swell, sky brightness and saturation stay below the notes'. This is
  a hard cap, checked on greyscale screenshots.
- Pulses are scale- and gradient-based, not luminance flashes. A
  "reduce screen pulse" accessibility toggle is required.

**Not Patapon:** tall, veiled, eyeless funeral objects strutting in a
single-file second line, each with an instrument bigger than itself, linked by
bands of light. Not round one-eyed soldiers marching as an army.

**Tone:** darkly playful. A funeral that dances (danse-macabre sway, jazz-funeral
strut), never grim stillness.

## 2. Mood & Atmosphere

**Lighting model:** figures are flat black, so the sky gradient (zenith →
horizon) is the only "lighting". Mood is carried by the sky step (K0–K6, hex
values in Section 4), the beat pulse, which light sources are present (notes,
chords, baton) and figure motion.

**Concept:** the song drags the sun back up. A run plays sunset in reverse.

**Swell steps on the sky**
- Sky step = march floor + live harmony layers, clamped K0–K5 in normal
  marches. **K6 is reserved for the Mourning King.** *(Provisional: the floor
  per march and the layer count are confirmed when the harmony system is
  designed.)*
- Layer gained → horizon rises one keyframe over 1 beat, starting on the
  downbeat. Layer lost (a death) → down one keyframe over 1 beat. The sky never
  jumps.

| Step | Temp | Sky | Glyph trails | Figure bounce | Mid-layer parade props |
|---|---|---|---|---|---|
| K0 | cold | slate dusk | none | sway only | none |
| K1 | cool | violet dusk | none | small | none |
| K2 | cool | mauve | short | small | streamers (furled) |
| K3 | pivot | rose-mauve | short | medium | streamers out |
| K4 | warm | rose | long | medium | umbrellas up |
| K5 | warm | apricot | long | high | umbrellas twirl on beat |
| K6 | hot | marigold (King only) | long + chord echoes | high | full parade crowd |

**States** (energy 1–10)

| State | Emotional target | Lighting | Descriptors | Energy | Mood carrier |
|---|---|---|---|---|---|
| Main menu | the held breath before the first note; a funeral you want to attend | K0, cool, low contrast, no pulse | hushed, expectant, wry, velvet | 2 | the line sways idle; the **baton is the only light**; tapping Start is the first downbeat |
| Arrangement | calm deliberation, tuning up backstage | sky held from the fight's end, S halved, pulse off (frozen tableau) | still, considered, intimate, ticking | 3 | camera tightens, line steps onto a raised stage; unlit glyph previews over heads; harmonizing neighbours show a 40% chord band; slow metronome sway |
| Recruit offer | sly courtship; a stranger asks to join | held sky; Brass dominant in UI | tempting, curious, warm, cheeky | 4 | candidate stands at the roadside, outside the line; one preview note per bar; a visible gap shows where it would go |
| March / combat | swagger under threat | follows swell K0–K5; highest figure-to-horizon contrast | strutting, syncopated, defiant, rising | 5–9 (scales with step) | whole-frame downbeat pulse; glyphs rise above heads; chord bands join neighbours |
| Hero death | a sudden ache, then the band plays on | drops one step; no slow-mo, no flash, no extra pulse | guttering, hollow, abrupt, bittersweet | dip of one step | halo greys and gutters out over ½ beat; figure becomes a hollow outline for 1 bar; line closes on the next downbeat; their prop (hat, veil) stays on the road |
| March victory | release and brag | all chord bands lit for 1 bar; temporary +1 step (cap K5) | brassy, jubilant, cocky | 8 | strut flourishes (hat tips, umbrella twirls) on the beat |
| Mourning King | awe and defiance at the biggest funeral | floor K4, can reach K6; hottest, most saturated (still capped) | monumental, hot, ceremonial, defiant | 9–10 | huge flat **black eclipsed sun** with a flat marigold rim (no glow); King moves in half-time against the strut |
| Run victory | raucous tenderness | hold K6 | triumphant, raucous, tender | 10, easing out | King flattens to a hollow outline; eclipse turns flat marigold (≤70% luma, no bloom): the sun is back |
| Run defeat | the last note fades; dignified, a little funny | sky drains to "Silence" (S ≤10%), **the only fully desaturated state** | drained, hushed, wry, final | 1 | last note hangs 1 bar, then goes out; an empty hat on the road |

**Distinctness check:** every state differs from every other on at least two
of: sky key, pulse on/off, camera framing, which light is present.

## 3. Shape Language

**Light geometry: three lights, three shapes** (P1 / Pillar 1)
- Notes = closed glyphs (Section 4). Chords = horizontal bands between two
  adjacent heroes. Baton = a single diagonal stroke, the only diagonal light.
- **Test:** if it glows, its shape says which of the three it is.

**Heroes: vertical, rounded, upright** (P2 / Pillar 2)
- Reads as alive, dignified, playful: curves = friendly, vertical = standing
  tall in grief.
- Each hero = funeral object (urn, stovepipe hat, veiled bell-skirt, coffin lid)
  + oversized instrument + covered head.
- **One trait per archetype = the instrument silhouette**, built from a big
  primitive: Drum = circle at the belly, Horn = flared cone, Bell = dome,
  Viol = hourglass. The prop is the secondary cue.
- Proportions: height ≥1.5× width. Exception: Drum ≥1.1× (squat guard).
- **Not Patapon:** no plain circle/oval bodies, no eyes, no faces, no repeated
  matching soldiers. Every hero silhouette is unique; if an instrument appears
  twice in the line, the two differ by prop.
- **Thumbnail test** (Pillar 4): nameable in solid black at **48 px tall**,
  from instrument + prop alone.

**Enemies: wide, low, jagged** (P2)
- Reads as crawling, smothering: the hush that drags.
- Width ≥1.2× height, low centre of mass, asymmetric, ≥3 sawtooth points on the
  top edge. Face left, toward the line. Arrive in clumps.
- Concept starting points (not final; narrative decides): brambles, hunched
  crowds, crows.
- **Sawtooth edges are reserved for enemies and the King's crown.** Nothing
  else in the world is spiky.

**Mourning King: the hybrid** (P3 / Pillar 3)
- Height ≥1.5× the tallest hero; the only figure taller than the line.
  Symmetrical vertical spire.
- Veil (mourner grammar) + jagged crown (enemy grammar).
- *Open (narrative call):* he carries no instrument — he is the silence the song
  plays against.

**Line and adjacency** (Pillar 1)
- Single file, even gaps. Proximity + the chord band make "who is my
  neighbour" readable at a glance.
- Death (Pillar 2): the hollow outline holds the gap for 1 bar, then the line
  closes up. Vertical heroes keep the gap legible.

**Environment geometry: three parallax layers**
- **Far:** long, low horizontals (cemetery hills, rooflines). Lowest contrast.
- **Mid:** evenly spaced verticals (cypress, tomb roofs, iron lamp posts) that
  pass like **bar lines**.
- **Near/ground:** a flat road band.
- Rounded arches and blunted finials echo the heroes. No keylines; ≤2 tones per
  prop; less detail than figures (world 1–2 features vs figure 3–5).
- **Street lamps are always unlit** — the song is the only light.
- Parade props (streamers, umbrellas) appear on the mid layer as the swell rises.

**UI shape grammar: "funeral stationery"**
- Echoes the world but is its own language: mourning-card plates (rounded
  rectangles, corner radius 6–8% of height, thick black border), swallowtail
  ribbon banners, flat brass rules.
- Horizontal emphasis, so UI never reads as a figure (vertical) or a note
  (glyph). UI never uses the note glyph shapes as near-white filled icons.
- Never glows, never pulses. Touch-target sizes: Section 7.

**Hierarchy: what draws the eye**
1. Light (white-core notes, chords, baton)
2. Hero silhouettes against the horizon
3. Enemy silhouettes
4. UI (minimal during fights)
5. World (recedes: low contrast, simple shapes, no keylines)
- Notes rise *above* heads into the upper half of the screen, away from the
  thumb (Pillar 4). The line sits in the lower third.

**Emotional summary:** round + upright = we are alive and we dance. Low +
jagged = the silence creeping in. The King = silence wearing a mourner's veil.

## 4. Color System

"Luma" = Rec.709 value (0.2126R + 0.7152G + 0.0722B, 8-bit sRGB, as % of
255) — what a greyscale screenshot shows. S = HSV saturation. Lumas were
hand-calculated; verify once with a picker before production.

**Value bands (the greyscale check; hard rule)**

| Element | Luma |
|---|---|
| Figures (heroes, enemies, King) | ≤10% |
| World layers | 22–60% |
| Sky base (any step) | ≤64% |
| Sky at pulse peak | **≤70% (hard cap)** |
| UI text (Bone) | ≤85% |
| Note / chord / baton cores | **≥92%** |

- A figure is ≥15 luma points darker than whatever is directly behind it.
- Saturation cap: sky S ≤50% at every step; note halos S ≥75%.
- Greyscale pass: at K6 + pulse peak, brightest non-core pixel ≤70% and every
  note core ≥92% (gap ≥22 points).
- UI is exempt from the world's value order on these terms: it sits above the
  world but never reaches note-core brightness.

**Primary palette**

| # | Name | Hex | Luma | Role |
|---|---|---|---|---|
| 1 | Mourner Ink | #121014 | 6% | all figures, note keylines, death outlines |
| 2 | Dusk Slate | #3B3F5C | 25% | dirge sky base, far layer (cool anchor) |
| 3 | Ash Mauve | #6B5A70 | 37% | world props, ground tint (neutral middle) |
| 4 | Parade Marigold | #CC9C68 | 64% | peak sky, revealed sun (warm anchor; the swell's destination) |
| 5 | Bruise Crimson | #7A2333 | 21% | danger, HP loss (saturated but dark) |
| 6 | Brass | #B08D45 | 56% | reward, recruit, selection (UI only) |
| 7 | Bone | #D8CFBF | 81% | UI text and neutrals (UI only) |

**Semantics and why**
- **Music is light.** Every positive effect is delivered by a note. Its
  *colour* is the note's hue (hue follows pitch, not role); its *role* is
  carried by shape: guard = arc shield, strike = spike, heal = rising ring,
  drain = inward spiral. **No green-for-heal convention.**
- **Danger is darkness.** Enemies and their attacks are Ink + Bruise Crimson,
  never luminous: silence eats the light. Tell = crimson cut-out cracks + a
  shape change (rearing, spikes extending). Danger always reads *darker*, so it
  survives greyscale and colourblindness.
- **Death is colour leaving.** Halo greys, core goes out, figure becomes a
  hollow Ink outline (reads on every sky step; a grey one would vanish at K5–K6).
- **Reward is Brass**: the band's metal. Solid, not light — never competes with notes.

**Sky ramp** (per-step temperature; zenith / horizon)

| Step | Zenith | Horizon (luma, S) | Temp |
|---|---|---|---|
| K0 | #23243A | #4E4A66 (30%, 28%) | cold |
| K1 | #2B2B48 | #5E5470 (35%, 25%) | cool |
| K2 | #3A3354 | #7A5E78 (40%, 23%) | cool |
| K3 | #4A3858 | #946474 (44%, 32%) | pivot |
| K4 | #5E3E5C | #AC7470 (50%, 35%) | warm |
| K5 | #72465C | #BE8A68 (57%, 45%) | warm |
| K6 (King only) | #844C5A | #CC9C68 (64%, 49%) | hot |
| Silence (defeat) | #1E1E24 | #4A4A52 (29%, 10%) | dead |

- **Pulse:** horizon lift ≤+6 luma per downbeat, decaying within the beat
  (K6 + 6 = 70% = cap). Reduce-pulse toggle: lift 0, scale ≤1%.
- **Parallax:** far layer = horizon hue −6 to −10 luma; mid layer = horizon
  hue −14 to −20 luma; no world layer below 22%. At K0 this compresses layers
  on purpose (the dirge is flat).

**Note hue set**
- 5 MVP notes (minor pentatonic), placed by circle-of-fifths position F0–F4,
  **72° apart (±15°)**. A 6th/7th note respaces the hues (cheap: glyphs are
  the primary cue; hues are data).
- Letter names are an A-minor example; audio sets the key.
- Every note = core #FFFDF5 (≥92%) + saturated halo + Ink keyline (≥2 px at 720p).
- **Glyphs are plain geometric** (most distinct at small size).

| Position | Example note | Halo | Halo luma | Glyph |
|---|---|---|---|---|
| F0 | C (♭3) | Rose #FF5C86 | 51% | ● circle |
| F1 | G (♭7) | Amber #FFC43D | 78% | ▲ triangle |
| F2 | D (4) | Jade #4BE36A | 73% | ◆ diamond |
| F3 | A (1, tonic) | Sky Blue #3DB8FF | 64% | ✚ cross |
| F4 | E (5) | Violet #B07CFF | 57% | ♥ heart |
| F5 / F6 (future) | reserved | — | — | ☾ crescent / ★ star |

- **Chord band:** near-white centre line (≥92%) + gradient from one note's halo
  to the other's.
- **Baton:** white core + white halo (#FFF6E8) — the only colourless light, and
  the only diagonal one.
- Highest-risk pair on the sky: Amber note on K5–K6 (similar hue). Saved by S
  (76% vs ≤49%), the white core and the keyline.

**UI palette (diverges from the world)**
- Ink plates at 85–90% opacity; Bone text; Brass = reward/selection (thicker
  brass border, not glow); Bruise Crimson = danger/HP loss; Ash Mauve = disabled.
- Note hues appear in UI **only with their glyph**, never as hue alone.
- UI never glows, never pulses, never exceeds 85% luma.

**Colourblind failures and backups**

| Pair | Fails for | Backup cue |
|---|---|---|
| Rose (F0) vs Jade (F2) | protan, deutan | glyph ● vs ◆; pitch |
| Amber (F1) vs Jade (F2) | protan, deutan | glyph ▲ vs ◆ (luma gap weak; glyph carries it) |
| Sky Blue (F3) vs Violet (F4) | protan | glyph ✚ vs ♥ |
| Jade (F2) vs Sky Blue (F3) | tritan | glyph ◆ vs ✚ |
| Amber (F1) vs Violet (F4) | tritan | glyph ▲ vs ♥; luma 78 vs 57 |
| Bruise Crimson vs K4–K6 rose sky | protan | value (danger is darker); crack shape tell |
| Brass vs Marigold sky | all | Brass only ever sits on Ink plates |

- Glyphs are always on, so no colourblind mode is needed. Offer an optional
  "large glyph / thick keyline" setting.
- Verify K0, K3 and K6 screenshots in a colour-vision-deficiency simulator.

**Enemy vs hero without colour** (both Ink)
- Shape: wide, low, jagged vs tall, rounded, upright.
- Facing: enemies face left; heroes march right.
- Light: heroes always carry a glowing instrument; enemies never emit light.
- Motion: heroes strut on the beat; enemies lurch on the off-beat (visual
  only; confirm it doesn't read as a gameplay signal).
- Position: heroes in even single file; enemies in clumps.

**Cultural note:** the jazz-funeral / second-line imagery comes from a specific
New Orleans Black cultural tradition. Use generic gothic and parade motifs,
avoid caricature, and get a sensitivity read once concept art exists.

## 5. Character Design Direction

**Player archetype:** the player *is* the procession. The conductor is never a
figure; their only on-screen presence is **the baton light** (Section 3's
diagonal white stroke). Serves Pillar 4: the input is the only "you" on screen.

**Tell-apart at a glance** (no colour needed)

| Category | Read |
|---|---|
| Heroes (allies) | tall, rounded, marching right, instrument lit, even single file |
| Recruit candidate | a hero shape standing *still* at the roadside, outside the line; instrument lights once per bar (preview note) |
| Enemies | wide, low, jagged, facing left, in clumps, never lit; crimson cracks only as an attack tell |
| Mourning King | only figure taller than the line; symmetrical; veil + jagged crown |
| Fallen hero | hollow Ink outline for 1 bar, then gone; their prop stays on the road |

**Part construction** (Pillar 2)
- Every hero = 4 cutout parts: **body (funeral object) + head covering +
  instrument + one prop**.
- Customization = part swaps (hats, veils, instrument variants), never
  recolours — figures are always Ink.
- Duplicate rule: two heroes sharing an instrument must differ by head
  covering or prop.

**Pose and expression: no faces, so posture is everything** (Pillar 3)
- Expression = **head tilt, shoulder line, instrument angle** (head down =
  dirge; head up + instrument raised = swagger).
- Beat-locked motion set:

| Motion | Timing | Shows |
|---|---|---|
| Strut cycle | 1 step per beat | marching |
| Act pose | on the hero's beat | instrument lifts toward its role: Horn thrusts, Bell rings upward, Drum braces, Viol draws back |
| Hit recoil | ½ beat | damage taken |
| Death | ½-beat sag, then hollow | falling |

- The swell scales pose amplitude: slight sway at K0 → big hat-tips and kicks
  at K5–K6.
- Enemies lurch off-beat (visual only): the band always looks more musical
  than its enemies.
- **Test:** if an animation can't be built from part rotation/translation, cut
  or redesign it. No frame-by-frame drawing.

**LOD philosophy: detail lives on the edge**
- Figures are flat Ink with no interior lines, so **all detail is on the
  silhouette edge**. A notch, brim or flare that doesn't change the outline
  does not exist.
- Reference sizes at 720p: heroes **96–140 px** tall; King ≥1.5× the tallest
  hero; enemies ≤0.8× hero height.
- Smallest edge feature **≥4 px at 720p** (smaller vanishes on a phone).
- Edge features: 3–5 per hero, 1–2 per world prop (Section 3).
- Gate: Section 3's 48 px thumbnail test — shrink, fill black, name it.

**Legible against the environment**
- World ≥22% luma vs figures ≤10%; world has no keylines (Sections 3–4).
- No world element uses hero head-covering shapes (hats, veils, hoods), so no
  lamp post or cypress reads as a mourner.

## 6. Environment Design Language

**Architecture: the architecture of mourning**
- A dying land that has become one long cemetery: rolling burial hills,
  mausoleums, roadside shrines, shuttered townhouses with iron balconies,
  cypress rows, iron street lamps. Mourning is the only thing still built; the
  procession is the last ritual still moving.
- Section 3 shapes: rounded arches, blunted finials, no spikes (spikes belong
  to enemies).
- Visuals only. The world's lore (who lived here, why it is dying) belongs to
  narrative.

**Texture philosophy: flat colour, no texture**
- Flat fills only, ≤2 tones per prop. No painted texture, grain, PBR or
  gradients. **The sky is the one exception**, a gradient by design.
- Why: (1) the value order (Section 4) holds only if every element has one
  known luma — texture adds stray highlights that compete with notes; (2) the
  chosen flat graphic look; (3) cheap to produce solo, light on the
  Compatibility renderer and phones.
- **Test:** if a surface seems to need texture to be interesting, add a
  silhouette edge feature instead.

**Prop density per area**

| Area | Density | Rule |
|---|---|---|
| March road | sparse–medium | mid-layer verticals (cypress, lamps, tomb roofs) spaced so **~1 passes per bar** at march scroll speed — the scenery keeps time; far layer 1–2 landmarks per screen |
| Arrangement stage | near empty | one framing element (crooked arch, canopy); the line is the subject |
| Recruit roadside | one landmark | a single shrine or milestone where the candidate stands |
| Mourning King's ground | sparse, monumental | eclipsed sun dominates; mid layer thins; far layer only huge horizontals (vast tomb terrace) |

- **Action band stays clear:** no near- or mid-layer element overlaps the
  line's band in the lower third. Figures always sit against open sky or plain
  ground.
- **Marches vary shape sets, never palette.** Each march may have its own
  architecture (town, hill cemetery, bridge of tombs); colour belongs to the
  swell (Section 4).

**Environmental storytelling (no text)**
- **The world joins the parade** as the swell rises: shuttered, empty town at
  low steps → streamers unfurl → umbrellas open → at K6 a crowd of mourner
  silhouettes fills the mid layer. The song is bringing the land back.
- **Street lamps are always unlit**: light belongs only to the music.
- **Loss stays on the road**: a fallen hero's hat or veil is left behind and
  scrolls away with the road.
- **The King's land is the one fully mourning place**: draped, veiled, still,
  until the band arrives.

**Legibility check vs Section 5:** world is flat, unoutlined, ≥22% luma, 1–2
edge features per prop, never uses head-covering shapes; figures are Ink with
3–5 edge features. Figures always read against it.

## 7. UI/HUD Visual Direction

### Art view

**Diegetic first: the world is the HUD**
- **Swell:** the sky step carries the feeling (plus layer pips — see Decisions).
- **Chord fired:** the chord band + a **swallowtail ribbon banner** unfurling
  with the chord name.
- **Hero HP:** a thin mourning-ribbon bar **under each hero's feet**, moving
  with the figure.
- **Enemy HP:** a small bar on the enemy (see Decisions).
- **Baton:** the white diagonal stroke; lit when ready, a dim ghost when not.
- **Screen-space:** only the pause button and menus.

**Typography: "engraved mourning stationery"**
- Titles: condensed display serif with funeral-card flourishes (playful
  Victorian register).
- Numbers and body: clean humanist sans.
- Bone on Ink; Brass = reward; Bruise Crimson = danger.

**Icons:** flat single-colour silhouettes, edge-only detail (the figure rule).
Note glyphs are used only for notes.

**UI animation:** cards slide/flip, ribbons unfurl; 150–250 ms ease-out. A
transition may *start* on a downbeat; UI never pulses (Section 3).

### UX view

**Interaction fit**
- Arrangement: drag to reorder on touch; select + arrow keys / gamepad on
  desktop. Touch targets **≥64 px at 720p** (~9 mm on a phone); heroes
  (96–140 px) are valid drag targets.
- **Baton tap shows as queued** until the downbeat it snaps to (e.g. the baton
  flicks up instantly and lands on the downbeat). A snapped tap with no instant
  response reads as ignored.
- **Chord banner shows both note glyphs + the chord name, held ≥1 bar** (the
  prototype test: the player can say which chord fired and why).

**Readability and accessibility floor (720p reference)**
- Display serif only at **≥28 px**; body and numbers **≥18 px**; nothing
  below **16 px**. Text-size option; UI scales with resolution.
- "Reduce screen pulse" toggle (Section 4). One downbeat pulse per bar, ≤+6
  luma, is far below flash-safety limits.
- Colour never alone: note glyphs always on; UI note hues only with glyphs.

### Decisions (art vs UX conflicts, decided 2026-12-02)

| Conflict | Art position | UX position | Decided |
|---|---|---|---|
| Enemy HP | crimson cracks spread with damage | cracks are already the attack tell (two meanings) and can't show amount; small bar | **UX: small crimson-on-Ink bar above each enemy.** Cracks stay the attack tell only. |
| Swell readout | sky only, fully diegetic | adjacent steps (K2 vs K3) are too close to count; add pips | **UX: sky + a row of layer pips** (one per live harmony layer) in a top corner, away from the thumb. |
| Hero HP placement | ribbon under the feet | lower third is under the phone thumb; put it above the head | **Art: under the feet.** Accepted trade-off: on phones the thumb may cover it. Revisit at the Android port. |

## 8. Asset Standards

### Art view

- **Source format:** SVG (flat vector), one file per cutout part, for figures,
  props and UI plates. Fonts: OTF/TTF.
- **Naming:** `[category]_[name]_[part]_[variant].[ext]`, snake_case
  (`project.yaml` `naming.files`). Categories: `hero`, `enemy`, `boss`, `env`,
  `ui`, `glyph`, `fx`. Examples: `hero_drum_body_01.svg`,
  `hero_drum_instr_01.svg`, `enemy_bramble_body_01.svg`,
  `env_cypress_mid_01.svg`, `ui_plate_card_01.svg`,
  `glyph_note_f0_circle.svg`, `fx_glow_halo.png`.
- **Resolution:** reference screen 1280×720. Raster at **2×** (1440p
  equivalent): a hero part ≤280 px tall at 2×.
- **Light assets:** **one white soft glow texture, tinted at runtime** by note
  hue — one asset for all notes, chords and the baton.
- **Sky is never an image:** a runtime gradient driven by Section 4's K0–K6 hex
  values.
- **LOD:** none (one 2D asset set, scaled). Section 3's 48 px thumbnail test is
  the only LOD check.
- **Export rules:** flat fills only; Ink at exact hex #121014; no baked glow,
  shadow or gradient in figure or world art; note keylines baked into the sprite.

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

### Decision (art vs technical, decided 2026-12-02)

| Ideal (art) | Constrained (technical) | Trade-off | Decided |
|---|---|---|---|
| 2× raster: crisp at 1440p and on high-DPI phones | 1× (720p native): ¼ the texture memory; no memory ceiling is set and Android comes later | 2× costs 4× texture memory per asset; sources are SVG, so the import scale can change later without redrawing | **2× now; revisit at the Android port** (may import at 1× from the same SVGs) |

## 9. Reference Direction

Each reference serves a different section. **Take** = one specific technique;
**Avoid** = what would make it read as a copy.

| Source | Take | Avoid |
|---|---|---|
| **Patapon** (2007) — frame and beat only | Black figures against a coloured mid-tone world (§1 value order). One whole-frame response per downbeat (§1 P3). Flat, untextured graphic shapes (§6). | §1 "Not Patapon": no round/oval bodies, no eyes, no faces; no tribal spear army of matching soldiers; no drum-command input, drum-icon prompts, or accuracy/"fever" combo meter (baton is ungraded). No white frame-border flash (our pulse is scale + sky, ≤+6 luma, §4). Do not borrow its figure design — that comes from Reiniger. |
| **Lotte Reiniger**, *The Adventures of Prince Achmed* (1926) — figure construction | Hinged cutout parts animated only by rotating/translating them (§5: 4 parts, no frame-by-frame). Character read from the outline alone: posture, head tilt, how props are held (§5 pose, §3 silhouettes). | Lace/filigree cut-outs *inside* the figure and hairline edge detail (break no-interior-lines, ≥4 px features, 48 px test — §3, §5). No fairy-tale or orientalist costume. No tinted-film monochrome; the sky ramp is ours. |
| **Mary Blair** colour keys / colour scripts — colour | Colour planned as a script, one key per emotional beat in sequence — how to author K0–K6 (§2, §4). Flat untextured colour fields. A warm/cool pivot at the story's turn (K3). | Candy-bright saturation and pure-white fields (world S ≤50%, luma ≤70%; only notes get a white core — §4). No cute faces, eyes or nursery whimsy. Do not adopt her hues; ours are fixed in §4. |
| **New Orleans jazz funeral / second line** — mood arc and environment | Procession structure: a band in single file, onlookers joining as it passes = the world joining the parade (§6, §2 mid-layer crowd). Dirge-to-celebration arc = the K0→K6 swell (§1, §2). Parasols/umbrellas raised and twirled on the beat (§2, K4–K5). | **Any caricature of people.** No specific cultural regalia (Social Aid & Pleasure Club sashes or fans, grand-marshal dress, Black Masking Indian suits), no named bands or real places. Generic gothic and parade motifs only (§4 cultural note). Sensitivity read once concept art exists. |
| **Victorian mourning stationery** (black-bordered cards, memorial cards, engraved type) — UI | Thick black border on a plain card, border weight carrying meaning (ours: thicker Brass border = selected, §4). Engraved condensed display serif with restrained flourishes. Swallowtail ribbon banners (§7). | Dense ornamental frames and fine engraving at small sizes (nothing <16 px; display serif ≥28 px — §7). No sepia or aged-paper texture. No skull/hourglass memento-mori clip art. No glow or pulse (§3). |

**Not used:** Limbo / Badland (Reiniger covers silhouettes; Limbo's grim
monochrome conflicts with "darkly playful"). Danse macabre (overlaps the jazz
funeral; its sway is already in §1's tone). Darkest Dungeon 2 / Elden Ring
(painterly texture conflicts with §6's flat-colour rule).

**Remaining risk:** Patapon and Reiniger both point at black silhouettes on
colour, marching right. Check the first concept pass at 48 px side by side
with Patapon screenshots: the funeral prop and oversized instrument must be
what a viewer names first.
