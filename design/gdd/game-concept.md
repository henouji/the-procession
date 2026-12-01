# Game Concept: The Procession

*Created: 2026-12-02*
*Status: Draft*

---

## Elevator Pitch

> It's a side-scrolling dark fantasy roguelike where you arrange a funeral
> procession of cursed musician-heroes so that neighbours harmonize, then watch
> your band fight to the beat of the song your line order plays.

*10-second test:* "Arrange a marching band of doomed heroes; who stands next to
whom decides the music and the fight."

---

## Core Identity

| Aspect | Detail |
| ---- | ---- |
| **Genre** | Roguelike auto-battler, side-scrolling; musical party builder |
| **Platform** | Week 1: Web (browser) and Windows desktop. Later: Android (landscape, touch). Input designed touch-first so the port needs no redesign |
| **Target Audience** | Synergy-hunting party builders who like dark fantasy (see Target Player Profile) |
| **Player Count** | Single-player |
| **Session Length** | One run: 10-15 min (full vision); MVP run of 3 fights: ~5 min |
| **Monetization** | None yet (goal: hobby) |
| **Estimated Scope** | Small (4-6 weeks, solo) for the full vision; MVP in 1 week |
| **Comparable Titles** | Patapon, Darkest Dungeon 2, Super Auto Pets, Loop Hero, Peglin. Sales figures: not researched |

---

## Core Fantasy

You are the conductor of a doomed company, leading a funeral that dances. Your heroes are a funeral band
marching through a dying land, and their song is their strength. You never
swing a sword: you decide who walks beside whom, and the music you build out of
that order fights for you. When a hero falls, their instrument goes silent and
you hear the loss before you see it.

What the player can do here and nowhere else: build a party whose synergies are
something you *hear*, and lose them one voice at a time.

---

## Unique Hook

**Like Darkest Dungeon 2's rank positions, and also the march order is the
melody: neighbours whose notes harmonize fire chord synergies, and a death
changes the song.**

- Explainable in one sentence: yes (above).
- Connected to the core fantasy: the conductor's only tool is arrangement.
- Affects gameplay, not only aesthetics: the line order is the step sequencer
  that decides who acts on which beat and which chords fire.
- Feel reference: Patapon's side-on marching army and its Fever swell. Not its
  input: there is no rhythm-accuracy command input here.

*Alternative hooks considered:* drawn sigils (Glyphcaster), candle-as-life
(Wick), ricochet sling (Soulsling), skill-tile grid (Reliquary Grid), dice
faces (Hexdice). The Procession was chosen because it carries the team building
and synergy fantasies the player named, with the lowest input complexity.

---

## Player Experience Analysis (MDA Framework)

### Target Aesthetics (What the player FEELS)

| Aesthetic | Priority | How We Deliver It |
| ---- | ---- | ---- |
| **Sensation** (sensory pleasure) | 3 | Hit, note and light land on the same beat; the sky climbs from dusk dirge to celebration as the song swells |
| **Fantasy** (make-believe, role-playing) | 4 The conductor of a doomed funeral band that struts, a dirge swelling into celebration |
| **Narrative** (drama, story arc) | 6 | Emergent: each run is the story of who fell and when; the Mourning King as the destination |
| **Challenge** (obstacle course, mastery) | 2 | Finding an arrangement that survives; choosing the right bar to amplify |
| **Fellowship** (social connection) | N/A | Single-player |
| **Discovery** (exploration, secrets) | 5 | Unknown chord pairs; the Chord Book's blank entries |
| **Expression** (self-expression, creativity) | 1 | The line order is the build; every run plays a different song |
| **Submission** (relaxation, comfort zone) | 7 | The steady march between fights; no reflex pressure |

### Key Dynamics (Emergent player behaviors)

- Players will reorder the line between fights to chase a specific chord pair.
- Players will recruit for adjacency ("I need a bell next to my drummer"), not
  raw strength.
- Players will hold the baton tap for the bar just before a strong chord fires.
- After a death, players will rebuild around the gap rather than restart.
- Players will remember runs by the song they ended with.

### Core Mechanics (Systems we build)

1. **Conductor (beat clock):** one fixed-tempo clock, driven by a looping base
   track, that every other system follows.
2. **The Line (step sequencer):** 4-6 musician-heroes; on each beat the next
   hero in line plays its note and performs its action.
3. **Harmony table:** a fixed, data-driven table of neighbour pairs (by
   instrument/note, unordered) that fire chord synergies, shown with icon,
   sound and a band of light.
4. **Baton:** the single mid-fight input; a tap snaps to the next downbeat and
   amplifies that bar. No timing grade.
5. **Crescendo:** a meter fed by harmonies that builds across the whole run
   toward the Mourning King, adding music layers and returning colour to the
   world.
6. **March map:** fights separated by camp choices (recruit / rest / tune),
   with drag-to-reorder before each fight.

---

## Player Motivation Profile

### Primary Psychological Needs Served

| Need | How This Game Satisfies It | Strength |
| ---- | ---- | ---- |
| **Autonomy** (freedom, meaningful choice) | Who to recruit, where they stand, which bar to amplify; the build is the player's own | Core |
| **Competence** (mastery, skill growth) | Learning the chord table, reading fights, timing the baton choice | Supporting |
| **Relatedness** (connection, belonging) | Named musicians with their own voice; losing one is losing a sound | Supporting |

### Player Type Appeal (Bartle Taxonomy)

- [x] **Achievers** (goal completion, collection, progression) — How: beat the Mourning King; fill the Chord Book (secondary appeal)
- [x] **Explorers** (discovery, understanding systems, finding secrets) — How: discover chord pairs and broken arrangements (primary appeal; Quantic Foundry: Discovery + Design)
- [ ] **Socializers** (relationships, cooperation, community) — How: not served
- [ ] **Killers/Competitors** (domination, PvP, leaderboards) — How: not served; no PvP or leaderboards

### Flow State Design

- **Onboarding curve**: First fight starts with 3 musicians and one guaranteed
  chord pair already adjacent, so the first chord fires untaught. The second
  fight's camp prompts a reorder. The baton is introduced on fight 2.
- **Difficulty scaling**: Enemy health and count rise per march; the player's
  answer is better arrangement, not bigger numbers.
- **Feedback clarity**: Every chord shows its icon above the pair that fired
  it, plays its sound and draws a light band; the crescendo meter shows run
  progress.
- **Recovery from failure**: A run is short (5 min MVP, 10-15 min full); a
  death mid-run always gives a re-arrangement choice before the next fight;
  restart is one tap.

---

## Core Loop

### Moment-to-Moment (30 seconds)

One bar of music. Each beat, the next musician plays their note and acts (the
drummer guards, the horn strikes, the bell heals). Neighbours that form a pair
in the harmony table light up and fire a synergy. The player taps the baton to
amplify the next bar.

*Why it satisfies:* sound, hit and synergy land on the same beat, so feedback
is immediate and readable. The baton gives the one input meaning (which bar,
not how precisely). Depth comes from order: the same musicians in a different
line play a different song and fight differently.

### Short-Term (5-15 minutes)

One march: a fight, then camp. Each harmony that fires feeds the run-long
crescendo. After the fight: **recruit** a musician, **rest** to heal, or
(stretch) **tune** a hero's note to change which chords they make. Then reorder
the line. "One more run" starts when a key musician falls and the song thins.

### Session-Level (30-120 minutes)

Full vision: a run is about 6 marches and the Mourning King, 10-15 minutes, so
a session is 2-6 runs. Natural stopping point: the end of a run (victory or the
band wiped out). Reason to come back: an undiscovered chord, a lineup to try.

MVP: a run is 3 fights, about 5 minutes.

### Long-Term Progression

- **Within a run:** the band grows from 3 to up to 6 musicians; tuning deepens
  chords.
- **Across runs (full vision):** discovering chords fills the Chord Book and
  unlocks new instruments for the recruit pool. Options grow, power does not.
- **Done:** beat the Mourning King and complete the Chord Book.

### Retention Hooks

- **Curiosity**: blank Chord Book entries; untried pairs.
- **Investment**: a band you built this run, voice by voice.
- **Social**: none (single-player).
- **Mastery**: reaching the King's finale with a thinner band.

---

## Game Pillars

Reviewed at gate CD-PILLARS (creative-director): CONCERNS on the first draft;
the three required fixes were applied and the user locked the revised set.

### Pillar 1: Neighbours Make the Build
Who stands next to whom is the main decision; tuning a note serves the same
goal (making a neighbour pair work).

*Design test*: If we're debating a +damage item or a new positional effect,
this pillar says we choose the positional effect.

### Pillar 2: Every Death Changes the Song
Grief is the aesthetic: a fallen hero's instrument goes silent and the line
closes up. After a loss, the player always gets a re-arrangement choice before
the next fight.

*Design test*: If we're debating a revive or a way to adapt to the gap, this
pillar says we choose adapt.

### Pillar 3: Swell to the Finale
The song swells audibly: each harmony adds a layer, building across the whole
run toward the Mourning King; the payoff is the full song.

*Design test*: If we're debating front-loaded burst or stacking power, this
pillar says we choose stacking.

### Pillar 4: One Thumb, One Baton
Phone-first: the whole mid-fight input is one tap, which snaps to the next
downbeat.

*Design test*: If we're debating a new mid-fight control or keeping one tap,
this pillar says we keep one tap. Second test: is the tap a decision or a
reflex? If it's a reflex, redesign it.

*Healthy tensions:* 1 vs 2 (an arrangement you invested in, broken by death);
2 vs 3 (a thinning band makes the swell harder); 3 vs 4 (the tap is the only
lever on the swell); 1 vs 4 (no mid-fight reorder, so arrangement is committed).

### Anti-Pillars (What This Game Is NOT)

- **NOT a composer or free-form note editor**: it would compromise One Thumb,
  One Baton and the scope.
- **NOT a rhythm-accuracy game** (no perfect/great/miss grading; Patapon's feel,
  not its input): skill lives in the arrangement (Neighbours Make the Build),
  and device audio latency would make grading unfair.
- **NOT permanent stat upgrades across runs**: death must cost something within
  a run (Every Death Changes the Song). The Chord Book unlocks options, not power.
- **NOT a hand-composed per-level soundtrack**: the melody is generated from the
  line (Neighbours Make the Build). An ambient drone or boss bed underneath is allowed.
- **NOT music theory required**: harmonies are learned from icons and sound,
  never from knowing intervals.

---

## Visual Identity Anchor

Originally chosen at gate AD-CONCEPT-VISUAL as "Only the Music Has Color" (grey
world and bodies, colour only on the music). **Revised 2026-12-02 in
`/art-bible`** to lean on Patapon's techniques with a darkly playful tone. The
art bible (`design/art/art-bible.md` §1) is the authoritative version; this is
its summary.

**Visual rule:** The mourners are the darkest thing on screen, the song is the
brightest, and the world lives in between.

**Supporting principles**

1. **The song is the only light.** A saturated, flat world; only notes, chord
   bands and the baton glow (white core, hue halo, black keyline). Notes read
   by glyph first, hue second (colourblind-safe); a chord is a band of blended
   light between two neighbours.
2. **Every mourner is a funeral object that walks.** Bold, round, black
   silhouettes; each is one mourning prop plus one oversized instrument; faces
   covered, no eyes. Enemies are wide, low and jagged; the Mourning King is the
   only figure taller than the line. A death is a light going out.
3. **The frame breathes with the song.** The downbeat pulses the whole frame
   (scale and sky gradient, no white flash); each harmony is a step up, each
   death a step down. Heroes stay cutout parts that bob on the beat.

**Colour philosophy:** Note hues sit around the colour wheel in
circle-of-fifths order (7 or fewer). Across the run the palette climbs from
dusk dirge to jazz-funeral celebration, peaking at the Mourning King; the sky
never outshines the notes.

*Inspiration:* Patapon (coloured world behind black figures, beat-driven
frame; techniques only, not its one-eyed soldiers); Limbo and Badland
(silhouettes); New Orleans jazz funerals and the danse macabre (tone).

---

## Inspiration and References

| Reference | What We Take From It | What We Do Differently | Why It Matters |
| ---- | ---- | ---- | ---- |
| Patapon | Side-on marching army; music as the army's power; a Fever swell | No rhythm-accuracy commands; the build is the line order; the swell spans the run | Shows that a marching band can carry a whole combat game |
| Darkest Dungeon 2 | Party rank positions; loss that matters | Adjacency (pairs), not front/back ranks; loss is audible | Validates position as the core decision for this audience |
| Super Auto Pets / Loop Hero | Build, then watch the fight resolve | One strategic tap mid-fight; synergies are heard | Validates auto-combat where expression lives in the build |
| Peglin | A single satisfying gesture as the whole hook | The gesture is arrangement, not aiming | The player's own "a hook like this" reference |
| Slay the Spire | Synergy hunting across a run | Real-time side-scrolling, positional synergies | Validates run-long build discovery |

**Non-game inspirations**: New Orleans jazz funerals (the dirge that swells into
celebration); the medieval danse macabre procession; funeral marches and
tolling bells.

---

## Target Player Profile

| Attribute | Detail |
| ---- | ---- |
| **Age range** | 16-35 (guessed) |
| **Gaming experience** | Mid-core |
| **Time availability** | 10-15 minute sessions; several runs in a sitting |
| **Platform preference** | PC and browser first; phone later |
| **Current games they play** | Darkest Dungeon 2, Elden Ring, Monster Hunter |
| **What they're looking for** | Party building where synergies are discovered and felt, in a dark world |
| **What would turn them away** | Twitch reflexes or rhythm grading; music theory homework; sugary art that loses the funeral edge (the tone is darkly playful, see `design/art/art-bible.md` §1) |

---

## Technical Considerations

Reviewed at gate TD-FEASIBILITY (technical-director): **CONCERNS**. Feasible in
Godot; the risks are the beat clock and first-time export; scope is the
largest risk. Items marked [UNVERIFIED] depend on engine behaviour not covered
by `docs/engine-reference/godot/` (pinned 4.7) and are to be confirmed during
`/setup-engine`.

| Consideration | Assessment |
| ---- | ---- |
| **Recommended Engine** | Godot (user's preference; pinned 4.7 in engine reference, installed version not yet determined). `/setup-engine` confirms |
| **Key Technical Challenges** | One Conductor beat clock from a looping audio stream's playback position, with output-latency compensation [UNVERIFIED API accuracy]; web export audio behaviour [UNVERIFIED]; legible auto-combat at small sizes |
| **Art Style** | 2D flat silhouettes, cutout parts, tinted additive glow sprites, 3 parallax fog layers |
| **Art Pipeline Complexity** | Low (custom 2D shapes, no shading, no frame animation) |
| **Audio Needs** | Adaptive, hybrid model: one base loop is the clock; each musician plays a sampled note on its beat (pitch-shifted within one minor-pentatonic scale); crescendo stems added post-MVP, all started together and faded in |
| **Networking** | None |
| **Content Volume** | MVP: 4 musicians, 3 chord pairs, 2 enemy types, 3 fights. Full vision: 10+ musicians, ~6 marches + boss per run |
| **Procedural Systems** | Recruit offers and march order randomized per run; the melody is generated from the line |

**Architecture notes from the review:** gameplay data in Godot `Resource`
files (HeroDef, HarmonyPair, EnemyDef) keyed on unordered note pairs; run state
kept apart from definitions so combat logic is unit-testable; everything
subscribes to the Conductor's beat signal and nothing keeps its own time; pause
and resume re-sync the Conductor; a visual-offset slider as the latency
fallback; Compatibility renderer and sprite-based glow for broad hardware.

---

## Risks and Open Questions

### Design Risks
- Fights may feel passive: the player watches more than acts. The baton must be
  a real decision.
- Chords may be unreadable: in a pentatonic scale most pairs sound consonant,
  so synergies must be an explicit table shown with icon, sound and light.
- Death spiral: one early loss in a small band may snowball (mitigated by the
  guaranteed re-arrangement choice).

### Technical Risks
- Beat clock and audio/visual sync, especially in the browser build [UNVERIFIED].
- First-ever export pipeline (web and desktop this week; Android later, where
  the JDK/SDK/keystore setup is a known time sink).
- Drag-to-reorder behaviour on touch when the Android port comes [UNVERIFIED default].

### Market Risks
- Audience size for a musical dark fantasy auto-battler: not researched.
- Overlap with existing marching-music games (Patapon) and auto-battlers: not researched.

### Scope Risks
- Gate PR-SCOPE (producer): **UNREALISTIC** for the original week-1 ship tier
  (estimated 14-20 days for a first-time solo developer). Re-baselined to MVP
  in week 1 by the user.
- Rigor `full` process overhead (estimated 2-3 days of the week): the user chose
  to drop to `minimal` for this week (to be set with `/project-settings`).
- Audio content (base loop, note samples, later stems) is a content task that
  can take longer than its code; source is CC0 packs or self-made, with a
  licence note per asset.
- This estimate has no velocity history: confidence low.

### Open Questions
- Is arranging neighbours for chords fun? Answered by the MVP.
- Can a playtester say which chord fired and why without being told? Day-5 MVP test.
- Does the run-long crescendo read as progress? Answered by the stretch 2-layer swell.
- Is the baton a decision or a reflex in practice? MVP playtest.

---

## MVP Definition

**Core hypothesis**: Arranging musician-heroes so that neighbours harmonize is
fun, and players can read which chord fired and why.

**Required for MVP**:
1. Conductor beat clock driven by one looping base track
2. 4 musicians in a fixed 4-slot line acting one per beat, each playing its note
3. 3 harmony pairs with icon, sound and light band
4. 2 enemy types, 3 fights, win/lose and restart
5. Baton tap snapping to the next downbeat
6. Drag-to-reorder between fights
7. Web and Windows desktop builds

**Explicitly NOT in MVP** (defer to later):
- Crescendo stems beyond the base loop, and colour returning to the world
- Recruit, tune, 6-march runs, the Mourning King boss
- Chord Book codex and unlocks
- Cutout customization
- Android build

**Week 1 plan (producer and technical-director)**:
- Day 1: Godot setup; export an empty project to web and desktop; Conductor
  test (a beat-synced tone and pulsing sprite). Go/no-go at the end of the day.
- Days 2-5: the MVP as listed, tested in the browser every day.
- Days 6-7: stretch, only if the MVP is fun: a 2-layer swell, one rest stop, a
  boss that reuses an enemy with more health and a new pattern.

**Never cut:** beat clock, harmony, the tap, reorder, a working build.

### Scope Tiers (if budget/time shrinks)

| Tier | Content | Features | Timeline |
| ---- | ---- | ---- | ---- |
| **MVP** | 4 musicians, 3 chord pairs, 2 enemies, 3 fights | Conductor, line, harmonies, baton, reorder; web + desktop | 1 week |
| **Vertical Slice** | 5 musicians, ~6 chord pairs, 3 enemies + Mourning King, 6 marches | Recruit and rest, run-long crescendo (3-4 stems), basic Chord Book | Week 2-3 |
| **Alpha** | 8 musicians, more enemies | Tune, cutout customization, Android build | Week 3-4 |
| **Full Vision** | 10+ musicians, branching routes and biomes | Chord Book unlocks, polish, Play Store release | 4-6 weeks total |

**Cut order inside the vertical slice:** Chord Book → recruit (keep rest) →
3rd enemy → 6 marches to 4 → 4 stem layers to 2 → 5th musician.

---

## Next Steps

- [ ] Change rigor to `minimal` for this week (`/project-settings`)
- [ ] `/setup-engine godot`: install, pin the version, confirm the [UNVERIFIED] items above
- [ ] `/prototype design/gdd/game-concept.md`: day-1 spike, then the MVP
- [ ] If the MVP PROCEEDS: grow toward the vertical slice; raise rigor again when scaling to the full vision
- [ ] `/art-bible` from the Visual Identity Anchor before visual-asset work
