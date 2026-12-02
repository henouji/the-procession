# Game Brief: The Procession

## In your words
"lets do design/game-brief.md" (hint to /brainstorm). Concept picked earlier: The Procession, "arrange a funeral procession of cursed musician-heroes so neighbours harmonize, then watch your band fight to the beat." From playtest: "seeing the combos look awesome"; "just the 4"; "don't balance yet, the idea is an MVP of the roguelike element and the team building."

**Pitch:** Arrange a marching band of doomed heroes: who stands next to whom decides the music and the fight.

**Genre:** Side-scrolling dark-fantasy roguelike auto-battler / musical party builder.

**Controls:** Drag or click to reorder musicians between fights; one tap on the baton mid-fight snaps to the next downbeat and amplifies that bar. Touch-first. *(guessed)*

**Question:** Is arranging neighbours so chords fire fun for a full 3-fight run, and can an untold player say which chord fired and why? *(inferred (strong): prototype question carried forward)*

**Hooks:** The line order is the melody: neighbouring musicians form chord synergies you hear and see on the beat, and each death silences a voice and changes the song.

**Intent:**

## Look and references
- Look: 2D flat silhouettes and cutout parts. The mourners are the darkest thing on screen, the song is the brightest. Notes, chord bands and the baton glow (white core, hue halo, black keyline), and the frame pulses on the downbeat. Every figure drawn, no emoji, no plain circles. Detail in `design/art/art-bible.md`.
- References: Patapon (marching band, beat-pulsed frame), Darkest Dungeon 2 (position matters, loss matters), Super Auto Pets / Loop Hero (build, then watch), Peglin (one satisfying gesture).
- View: 2D · Camera: fixed side-on, parallax fog layers.

## First minute
Three musicians march in with one chord pair already adjacent. The first fight starts. On the 4-beat bar each musician plays its note, the pair fires, a light band joins them and a popup names the pair ("V + D DIRGE"). The hook pays off at that first chord. *(guessed)*

## Challenge
Fight 2 is the first real trouble: the starting order loses unless the player reorders. A loss costs the run. Enemy HP and damage rise each fight, and the Mourning King comes later. *(guessed)*

## Core loop
- Fight: the line plays itself on the beat and chords fire from neighbours, with a baton tap to amplify a bar.
- Win: pick 1 of 2 offered chord heroes.
- Reorder and stack the band (4 columns, one optional stacked hero each), then march to the next fight.

## Goal & fail state
- Win: clear 3 fights (MVP run, about 5 min).
- Lose: the whole band falls. Fallen musicians become silent rests. Restart is one tap.

## Features
- [x] Conductor beat clock (4-beat bar, 120 BPM, driven by a looping base track)
- [x] The line: 4 columns, one musician per beat, plus a stacked chord hero
- [x] Harmony table: 3+ chord pairs with icon, sound, light band and a popup naming the pair
- [x] Fights: 2 enemy types, 3 fights, win/lose, one-tap restart
- [x] Baton tap snapping to the next downbeat
- [x] Reorder between fights, and a pick-1-of-2 chord hero reward
- [x] Web and Windows builds

## Your systems
- Conductor · in the slice
- The Line · in the slice
- Harmony table · in the slice
- Baton · in the slice
- Recruit reward · in the slice
- Crescendo (run-long swell) · later
- Chord Book · later

## Keep
-

## Avoid
- No rhythm-accuracy grading, no perfect/miss.
- No composer or free-form note editor.
- No permanent stat upgrades across runs.
- No music theory required.
- No lines longer than 4 beats (the 6-beat bar broke the groove).

## Out of scope
- Crescendo stems and colour returning to the world
- Rest, tune, 6-march runs, the Mourning King
- Chord Book and unlocks
- Android build
- Multiplayer, saves, balance tuning (deliberately rough)

## Build order
1. Conductor plus the 4-beat line with chords and the pair popup (riskiest: sync and readability)
2. Reorder and the fight loop, win/lose and restart
3. Chord hero reward and stacking
4. Baton tap (the passivity answer)
5. Web and Windows export

---
**Kill condition:** If an untold player still cannot say which chord fired after the popup, or the baton stays a reflex after two tries. *(guessed)*

**Who it's for / what they feel:** Synergy-hunting party builders who like dark fantasy; they feel like a conductor of a doomed funeral band.

**Games you love / don't:** Love Patapon (the march and the swell), Darkest Dungeon 2 (position and loss). Don't want rhythm grading.
