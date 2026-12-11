# Game Concept: The Procession

*Created: 2026-12-02*
*Status: Draft*

---

## Elevator Pitch

> A side-scrolling roguelike auto-battler where you lead a band of
> musician-heroes and arrange up to four hero columns. Switch heroes or stack
> matching duplicates to strengthen them during a run, then watch the band fight
> to an adventurous chiptune shaped by its formation.

*10-second test:* "Build and upgrade a band of adventurers. Their order shapes
the music—and the fight."

---

## Core Identity

| Aspect | Detail |
| ---- | ---- |
| **Genre** | Roguelike auto-battler, side-scrolling; musical party builder |
| **Platform** | Week 1: Web (browser) and Windows desktop. Later: Android (landscape, touch). Input designed touch-first so the port needs no redesign |
| **Target Audience** | Roguelike players who enjoy assembling, upgrading and rearranging a musical party (see Target Player Profile) |
| **Player Count** | Single-player |
| **Session Length** | One run: 10-15 min (full vision); MVP run of 3 fights: ~5 min |
| **Monetization** | None yet (goal: hobby) |
| **Estimated Scope** | Small (4-6 weeks, solo) for the full vision; MVP in 1 week |
| **Comparable Titles** | Patapon, Darkest Dungeon 2, Super Auto Pets, Loop Hero, Peglin. Sales figures: not researched |

---

## Core Fantasy

You lead a band of musician-heroes on a dangerous adventure. You decide who
plays in each column, who stands beside whom, and which heroes to strengthen
with matching duplicates. Their formation makes the song that accompanies
their fight. When a hero column falls, its voice drops out.

Build a roguelike party whose synergies you can hear, and whose evolving sound
tells the story of the run.

---

## Unique Hook

**Formation is both the build and the melody: neighbouring heroes trigger
audible chord synergies, while matching duplicates strengthen a hero's column.
Losing a column changes the song.**

- Explainable in one sentence: yes (above).
- Connected to the core fantasy: the conductor builds, upgrades and arranges
  the band.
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
| **Sensation** (sensory pleasure) | 3 | Hit, note and light land on the same beat; the run-long song swell makes musical progress visible and audible |
| **Fantasy** (make-believe, role-playing) | 4 | Leading a band of musician-heroes through a dangerous adventure |
| **Narrative** (drama, story arc) | 6 | Emergent: each run is the story of the band built, upgraded and lost along the way; the destination remains to be designed |
| **Challenge** (obstacle course, mastery) | 2 | Finding an arrangement that survives; choosing the right bar to amplify |
| **Fellowship** (social connection) | N/A | Single-player |
| **Discovery** (exploration, secrets) | 5 | Unknown chord pairs; the Chord Book's blank entries |
| **Expression** (self-expression, creativity) | 1 | The line order is the build; every run plays a different song |
| **Submission** (relaxation, comfort zone) | 7 | The steady march between fights; no reflex pressure |

### Key Dynamics (Emergent player behaviors)

- Players will reorder the line between fights to chase a specific chord pair.
- Players will choose between switching heroes for adjacency and stacking
  matching duplicates to strengthen a column.
- Players will hold the baton tap for the bar just before a strong chord fires.
- After a death, players will rebuild around the gap rather than restart.
- Players will remember runs by the song they ended with.

### Core Mechanics (Systems we build)

1. **Conductor (beat clock):** one fixed-tempo clock, driven by a looping base
   track, that every other system follows.
2. **The Line (step sequencer):** up to 4 hero columns; on each beat the next
   active column plays its note and performs its action. Matching duplicates
   stack in their hero's column and add shared health; they do not add actions.
3. **Harmony table:** a fixed, data-driven table of neighbour pairs (by
   instrument/note, unordered) that fire chord synergies, shown with icon,
   sound and a band of light.
4. **Baton:** the single mid-fight input; a tap snaps to the next downbeat and
   amplifies that bar. No timing grade.
5. **Crescendo:** a run-long meter fed by harmonies that adds music layers and
   warms the world; the existing Crescendo system remains the audio foundation.
6. **March map:** fights separated by hero switching or duplicate-stack reward
   choices, with drag-to-reorder before each fight.

---

## Player Motivation Profile

### Primary Psychological Needs Served

| Need | How This Game Satisfies It | Strength |
| ---- | ---- | ---- |
| **Autonomy** (freedom, meaningful choice) | Who to switch in, stack and position; which bar to amplify; the build is the player's own | Core |
| **Competence** (mastery, skill growth) | Learning the chord table, reading fights, timing the baton choice | Supporting |
| **Relatedness** (connection, belonging) | Named musicians with their own voice; losing one is losing a sound | Supporting |

### Player Type Appeal (Bartle Taxonomy)

- [x] **Achievers** (goal completion, collection, progression) — How: complete a run and fill the Chord Book (secondary appeal); the later run destination is undecided
- [x] **Explorers** (discovery, understanding systems, finding secrets) — How: discover chord pairs and broken arrangements (primary appeal; Quantic Foundry: Discovery + Design)
- [ ] **Socializers** (relationships, cooperation, community) — How: not served
- [ ] **Killers/Competitors** (domination, PvP, leaderboards) — How: not served; no PvP or leaderboards

### Flow State Design

- **Onboarding curve**: First fight starts with 3 musicians and one guaranteed
  chord pair already adjacent, so the first chord fires untaught. The second
  fight's camp prompts a reorder. The baton is introduced on fight 2.
- **Difficulty scaling**: Enemy health and count rise per march; the player
  responds through arrangement and matching-stack upgrades.
- **Feedback clarity**: Every chord shows its icon above the pair that fired
  it, plays its sound and draws a light band; the crescendo meter shows run
  progress and stack counts remain identifiable.
- **Recovery from failure**: A run is short (5 min MVP, 10-15 min full); a
  death mid-run always gives a re-arrangement choice before the next fight;
  restart is one tap.

---

## Core Loop

### Moment-to-Moment (30 seconds)

One bar of music. Each beat, the next active hero column plays its note and acts (the
drummer guards, the horn strikes, the bell heals). Neighbours that form a pair
in the harmony table light up and fire a synergy. The player taps the baton to
amplify the next bar.

*Why it satisfies:* sound, hit and synergy land on the same beat, so feedback
is immediate and readable. The baton gives the one input meaning (which bar,
not how precisely). Depth comes from order: the same musicians in a different
line play a different song and fight differently.

### Short-Term (5-15 minutes)

One march: a fight, then a reward choice. Each harmony that fires feeds the
run-long crescendo. After the fight, choose offered heroes to switch in or
stack matching duplicates, then reorder the line. Stacks strengthen their
columns; details of the reward draw remain open.

### Session-Level (30-120 minutes)

Full-vision run length and destination are provisional. Natural stopping
point: the end of a run (victory or the band wiped out). Reason to come back:
an undiscovered chord, a lineup or stack strategy to try.

MVP: a run is 3 fights, about 5 minutes.

### Long-Term Progression

- **Within a run:** up to 4 hero columns can be rearranged, switched or
  strengthened with matching duplicate stacks. Stacks do not persist between
  runs.
- **Across runs (full vision):** discovering chords fills the Chord Book and
  unlocks new instruments for the recruit pool. Options grow, power does not.
- **Done:** complete the run and the Chord Book; the later run destination is
  undecided.

### Retention Hooks

- **Curiosity**: blank Chord Book entries; untried pairs.
- **Investment**: a band you built this run, voice by voice.
- **Social**: none (single-player).
- **Mastery**: completing a run with a resourceful arrangement and upgrades.

---

## Game Pillars

Reviewed at gate CD-PILLARS (creative-director): CONCERNS on the first draft;
the three required fixes were applied and the user locked the revised set.

### Pillar 1: Neighbours Make the Build
Who stands next to whom is a main decision; switching and stacking heroes also
shape the build.

*Design test*: Does a reward give the player a meaningful choice about the
band's arrangement or a hero's stack?

### Pillar 2: Every Fallen Column Changes the Song
A fallen hero column's instrument goes silent. After a loss, the player gets
a re-arrangement choice before the next fight.

*Design test*: If we're debating a revive or a way to adapt to the gap, this
pillar says we choose adapt.

### Pillar 3: Swell to the Finale
The run-long song swell builds through the existing Crescendo system.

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
  a run (Every Fallen Column Changes the Song). The Chord Book unlocks options,
  not power.
- **NOT a hand-composed per-level soundtrack**: the melody is generated from the
  line (Neighbours Make the Build). An ambient drone or boss bed underneath is allowed.
- **NOT music theory required**: harmonies are learned from icons and sound,
  never from knowing intervals.

---

## Visual Identity Anchor

The draft art bible (`design/art/art-bible.md`) defines the current provisional
adventurous-band direction. Exact species, props, setting, palette, and run
destination remain open until the style test is reviewed.

**Visual rule:** The musicians are the darkest thing on screen, the song is the
brightest, and the world lives in between.

**Supporting principles**

1. **The song is the only glow.** Notes, chord bands and the baton use a
   near-white core, hue halo and dark keyline. Glyph and placement carry
   musical meaning; color never stands alone.
2. **Keep the band readable.** Use bold, rounded, dark musician silhouettes
   with oversized instruments. Keep columns, matching stacks and neighbors
   distinct; a fallen column loses its musical light and activity.
3. **Swell without obscuring play.** The run-long Crescendo may warm the world,
   while the exact color progression remains open. Beat motion stays restrained
   and never obscures the baton, formation or combat information.

**Colour philosophy:** Note hues use at most seven provisional identities;
glyphs remain primary, and the world never outshines the notes.

*Inspiration:* See the selective technique references and exclusions in the
Art Bible; they do not prescribe characters, lore or setting.

---

## Inspiration and References

| Reference | What We Take From It | What We Do Differently | Why It Matters |
| ---- | ---- | ---- | ---- |
| Patapon | Side-on marching army; music as the army's power; a Fever swell | No rhythm-accuracy commands; the build is the line order; the swell spans the run | Shows that a marching band can carry a whole combat game |
| Darkest Dungeon 2 | Party rank positions; loss that matters | Adjacency (pairs), not front/back ranks; loss is audible | Validates position as the core decision for this audience |
| Super Auto Pets / Loop Hero | Build, then watch the fight resolve | One strategic tap mid-fight; synergies are heard | Validates auto-combat where expression lives in the build |
| Peglin | A single satisfying gesture as the whole hook | The gesture is arrangement, not aiming | The player's own "a hook like this" reference |
| Slay the Spire | Synergy hunting across a run | Real-time side-scrolling, positional synergies | Validates run-long build discovery |

**Non-game inspirations:** Original chiptune instrumentation; further visual
and musical references for the adventurous direction are undecided.

---

## Target Player Profile

| Attribute | Detail |
| ---- | ---- |
| **Age range** | 16-35 (guessed) |
| **Gaming experience** | Mid-core |
| **Time availability** | 10-15 minute sessions; several runs in a sitting |
| **Platform preference** | PC and browser first; phone later |
| **Current games they play** | Darkest Dungeon 2, Elden Ring, Monster Hunter |
| **What they're looking for** | Roguelike party building where synergies are discovered and felt, and the band grows through run-only upgrades |
| **What would turn them away** | Twitch reflexes or rhythm grading; music theory homework. Precise visual details remain provisional in the Art Bible |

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
| **Art Style** | 2D flat silhouettes, cutout parts and restrained musical glow; environment layers and setting remain open |
| **Art Pipeline Complexity** | Low (custom 2D shapes, no shading, no frame animation) |
| **Audio Needs** | The base loop remains the beat clock; `ChipSynth` supplies hero-specific chiptune notes and gameplay sounds, while the run-long Crescendo stays synchronized with the Conductor |
| **Networking** | None |
| **Content Volume** | MVP: 4 hero columns, 3 chord pairs, 2 enemy types, 3 fights. Full vision: a larger hero pool, up to 4 active columns, ~6 marches + a later boss per run |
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

**Core hypothesis**: Arranging musician-heroes so that neighbours harmonize,
stacking matching duplicates and switching heroes are meaningful choices, and
players can read which chord fired and why.

**Required for MVP**:
1. Conductor beat clock driven by one looping base track
2. Up to 4 hero columns, each acting once per beat; matching duplicates stack
   in one column and add shared health
3. 3 harmony pairs with icon, sound and light band
4. Player-selected hero switching and duplicate-stack rewards after fights
5. Shared column health, with fallen columns becoming silent rests and damage
   not spilling between columns
6. 2 enemy types, 3 fights, win/lose and restart
7. Baton tap snapping to the next downbeat
8. Drag-to-reorder stacked hero columns between fights
9. Web and Windows desktop builds

**Explicitly NOT in MVP** (defer to later):
- Crescendo stems beyond the base loop, and colour returning to the world
- Permanent upgrades across runs
- Recruit, tune, 6-march runs, and a named boss or run destination
- Chord Book codex and unlocks
- Cutout customization
- Android build

**Week 1 plan (producer and technical-director)**:
- Day 1: Godot setup; export an empty project to web and desktop; Conductor
  test (a beat-synced tone and pulsing sprite). Go/no-go at the end of the day.
- Days 2-5: the MVP as listed, tested in the browser every day.
- Days 6-7: stretch, only if the MVP is fun: a 2-layer swell or one rest stop.

**Never cut:** beat clock, harmony, stacking and switching, the tap, reorder,
a working build.

### Scope Tiers (if budget/time shrinks)

| Tier | Content | Features | Timeline |
| ---- | ---- | ---- | ---- |
| **MVP** | Up to 4 hero columns, 3 chord pairs, 2 enemies, 3 fights | Conductor, stacked hero columns, switching, harmonies, baton, reorder, shared health; web + desktop | 1 week |
| **Vertical Slice** | Up to 4 hero columns, ~6 chord pairs, 3 enemies, 6 marches | Hero switching and duplicate stacks, run-long Crescendo, basic Chord Book | Week 2-3 |
| **Alpha** | Larger hero and enemy pools | Tune, cutout customization, Android build | Week 3-4 |
| **Full Vision** | Expanded hero pool, branching routes and biomes | Chord Book unlocks, polish, Play Store release | 4-6 weeks total |

**Cut order inside the vertical slice:** Chord Book → recruit (keep rest) →
3rd enemy → 6 marches to 4 → 4 stem layers to 2 → additional hero options.

---

## Next Steps

- [ ] Change rigor to `minimal` for this week (`/project-settings`)
- [ ] `/setup-engine godot`: install, pin the version, confirm the [UNVERIFIED] items above
- [ ] `/prototype design/gdd/game-concept.md`: day-1 spike, then the MVP
- [ ] If the MVP PROCEEDS: grow toward the vertical slice; raise rigor again when scaling to the full vision
- [ ] Review the draft Art Bible and style test; create per-asset specs after the visual direction is approved
