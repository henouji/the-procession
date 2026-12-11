# Game Brief: The Procession

## In your words
"lets do design/game-brief.md" (hint to /brainstorm). Concept picked earlier: The Procession, "arrange a funeral procession of cursed musician-heroes so neighbours harmonize, then watch your band fight to the beat." From playtest: "seeing the combos look awesome"; "just the 4"; "don't balance yet, the idea is an MVP of the roguelike element and the team building."
2026-12-02: "theme hint, the theme we're going for is like this video https://www.youtube.com/watch?v=Ty98RIcrO7c"; asked which direction: "the art style". Picked: funeral-object musicians, Claude vectors for the style test, a dusk sky that warms.
2026-12-02: "remove the \"funeral idea\""; asked what the musicians should be: "animals?". Chose to drop the funeral wording too and keep the title. This replaces the funeral-object pick above.
2026-12-02: after comparing felt puppets, mascot suits, cut-paper puppets and a Patapon-style prompt, picked "silhouettes".
2026-12-11: shifted to an adventurous band direction; exact hero species, props, world, and run destination remain open.

**Pitch:** Lead an adventurous band of musician-heroes: who stands next to whom decides the music and the fight.

**Genre:** Side-scrolling adventure roguelike auto-battler / musical party builder.

**Controls:** Drag or click to reorder musicians between fights; one tap on the baton mid-fight snaps to the next downbeat and amplifies that bar. Touch-first. *(guessed)*

**Question:** Is arranging neighbours so chords fire fun for a full 3-fight run, and can an untold player say which chord fired and why? *(inferred (strong): prototype question carried forward)*

**Hooks:** The line order is the melody: neighbouring musicians form chord synergies you hear and see on the beat, and losing a hero column silences its voice and changes the song.

**Intent:**

## Look and references
- Look: 2D flat silhouettes and cutout parts. Keep musician-heroes darkest, the song brightest, and the world between. Notes, chord bands and the baton glow; their glyphs and placement make musical feedback readable. The Art Bible sets this provisional hierarchy; exact hero species, props, faces, scenery, palettes and run destination remain open.
- References: Ratatan (the starting point; not its characters, scenery, lettering or HUD), Patapon (marching band, beat-pulsed frame, graphic silhouettes against a colored world; not its one-eyed warriors, masks or totems), Darkest Dungeon 2 (position matters, loss matters), Super Auto Pets / Loop Hero (build, then watch), Peglin (one satisfying gesture).
- View: 2D · Camera: fixed side-on, parallax scenery layers.

## First minute
Three musicians march in with one chord pair already adjacent. The first fight starts. On the 4-beat bar each musician plays its note, the pair fires, a glowing band joins them and a popup names the pair. The hook pays off at that first chord. *(guessed)*

## Challenge
Fight 2 is the first real trouble: the starting order loses unless the player reorders. A loss costs the run. Enemy HP and damage rise each fight; a later boss remains to be designed. *(guessed)*

## Core loop
- Fight: the line plays itself on the beat and chords fire from neighbours, with a baton tap to amplify a bar.
- Win: choose from two offers, preferably one matching duplicate and one different hero when both are available. A matching duplicate upgrades its column.
- Reorder the band of up to 4 hero columns, then march to the next fight.
- Matching duplicates stack in their hero's column with no fixed cap. Each duplicate adds that hero's base health to the column's maximum and current shared health. Damage and healing affect shared health; healing cannot exceed the maximum and excess damage does not spill into another column.
- A stack stays intact until its column falls. Health and stacks carry between fights but reset for a new run.
- A different hero fills an empty column or replaces a column chosen by the player. Replacing a hero discards its entire stack; the new hero starts without those upgrades.

## Hero roster and ensemble set bonuses

**Status:** Concept draft. The relationship to the existing seven-hero cast and MVP placement remain open.

The four-column line is selected from a larger hero pool. An ensemble grants its passive team bonus when all its required heroes are fielded at the start of a fight. A hero may belong to multiple ensembles. Ensemble activation does not require adjacency and remains separate from neighbor-pair chords; the bonus effects below may respond to those chord events. With four active columns, ensembles are distinct build routes and their bonuses do not stack.

A completed ensemble replaces the base music with its own ensemble-style arrangement for the fight. If a member falls, that hero's instrument track goes silent, but the ensemble bonus and remaining arrangement stay active until the fight ends. Ensemble selection changes through lineup choices between fights. How these arrangements interact with Crescendo remains open.

| Ensemble | Required heroes | Passive bonus (draft) |
|---|---|---|
| Piano-Violin Duo | Pianist + Violinist | **Counterpoint:** When a neighbor chord fires, heal the most-wounded hero. |
| Mariachi-inspired | Trumpeter + Violinist + Guitarist + Bassist | **Fanfare:** Neighbor chords deal increased damage. |
| Jazz Quartet | Pianist + Bassist + Drummer + Trumpeter | **Jam Session:** When a neighbor chord fires, delay enemy attacks by one beat. |
| Brass Band | Trumpeter + Trombonist + Tuba player + Drummer | **Brass Wall:** Start each fight with team-wide ward. |
| Rock Band | Guitarist + Bassist + Drummer + Pianist/Keyboardist | **Encore:** Strengthen the team's offensive solo actions. The Pianist also fills the keyboard role in this recipe. |

The current recipe set implies eight distinct hero roles: Pianist/Keyboardist, Violinist, Guitarist, Bassist, Drummer, Trumpeter, Trombonist, and Tuba player. Hero names, species, visuals, exact effect values, and balance remain open. It is also undecided whether this roster replaces or adapts the existing cast, and whether ensemble bonuses belong in the MVP.

## Goal & fail state
- Win: clear 3 fights (MVP run, about 5 min).
- Lose: the whole band falls. Fallen hero columns become silent rests. Restart is one tap.

## Features
- [x] Conductor beat clock (4-beat bar, 120 BPM, driven by a looping base track)
- [x] The current line: 4 columns, one musician per beat, plus an optional stacked hero. Matching-duplicate stacks are approved, not implemented.
- [x] Harmony table: 3+ chord pairs with icon, sound, light band and a popup naming the pair
- [x] Fights: 2 enemy types, 3 fights, win/lose, one-tap restart
- [x] Baton tap snapping to the next downbeat
- [x] Reorder between fights, and a pick-1-of-2 chord hero reward (web and Windows builds done)
- [ ] Matching-duplicate stacks with shared column health and player-selected hero switching
- [ ] Art restyle: musicians, enemies, backgrounds, effects, lettering, HUD and menu screens in the new look, and rename Dirge to Stomp and Requiem Ward to Echo Ward

## Your systems
- Conductor · in the slice
- The Line · in the slice
- Harmony table · in the slice
- Baton · in the slice; amplifies gameplay without adding an octave audio layer
- Hero reward · an earlier recruit version is in the slice; matching stacks and switching are approved, not implemented
- Ensemble set bonuses · proposed; roster integration and MVP scope remain open
- Crescendo (run-long visual swell) · in progress; adds no music layers
- Chord Book · later

## Keep
-

## Avoid
- No rhythm-accuracy grading, no perfect/miss.
- No composer or free-form note editor.
- No permanent stat upgrades across runs.
- No music theory required.
- No lines longer than 4 beats (the 6-beat bar broke the groove).
- No funeral or mourning theme.

## Out of scope
- Rest, tune, 6-march runs, a later boss
- Chord Book and unlocks
- Android build
- Multiplayer, saves, balance tuning (deliberately rough)

## Build order
1. Conductor plus the 4-beat line with chords and the pair popup (riskiest: sync and readability)
2. Reorder and the fight loop, win/lose and restart
3. Chord hero reward and stacking
4. Baton tap (the passivity answer)
5. Web and Windows export
6. Style test in the running game: two neighbouring musicians that fire a chord, one enemy, one background, one chord banner (riskiest: can we draw it well enough, and do chords and sides still read)
7. Remaining musicians and enemies
8. Remaining backgrounds, effects, lettering, HUD and screens

---
**Kill condition:** If an untold player still cannot say which chord fired after the popup, or the baton stays a reflex after two tries. *(guessed)*

**Restyle stop condition:** Keep the current look if, after two tries at the style test, an untold player cannot say which chord fired and why, or cannot tell band from enemies at a glance, or you would not choose it over the current screen. *(guessed)*

**Who it's for / what they feel:** Roguelike players who enjoy assembling, upgrading and rearranging a musical party; they feel like the conductor of a band whose formation shapes its music and fights. *(guessed)*

**Games you love / don't:** Love Patapon (the march and the swell), Darkest Dungeon 2 (position and loss). Don't want rhythm grading.
