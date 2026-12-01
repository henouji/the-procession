<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Is arranging musician-heroes so neighbours harmonize fun, and can players read which chord fired and why? -->
<!-- Date: 2026-12-02 -->

# The Procession: concept prototype

**Status:** concluded 2026-12-02. v1-v3 PROCEED; v4 (roguelike reward + stacking) PROCEED. See [REPORT.md](REPORT.md)

## Hypothesis

If the player reorders 4 musicians between fights so harmony pairs stand side by side, they
will feel like a conductor discovering a build. It holds if a tester who hasn't been told the
rules (a) deliberately reorders to chase a specific pair by fight 3, and (b) can say which chord
fired and why after a fight.

Riskiest assumption tested: arranging neighbours is fun, and readable from sound, light and the
chord's name alone. The harmony table is never shown as text.

## How to run

Open this folder (`prototypes/procession-concept/`) as its own project in Godot 4.7.2 and press
F5, or from this folder:

```
"E:/Tools/godot-4.7.2-mono/Godot_v4.7.2-stable_mono_win64/Godot_v4.7.2-stable_mono_win64_console.exe" --path . --windowed --resolution 1280x720
```

Controls: click two musicians to swap them, Space (or MARCH) to fight, R to restart.
The console prints each fight's order, chords fired, deaths and swaps: that is the observer's log.

Tuning aid: `... --headless --path . -- --sim --order=bell,drum,horn,viol` runs all three fights
instantly with one fixed order.

## Rules in the build (for the observer, not the tester)

- 4 musicians. Line plays back (left) to front (right), one musician per beat, 4-beat bar.
  Fallen musicians leave silent rests; the line closes up.
- Solo: Drummer Guard +4 ward · Hornist Strike 6 · Bell-ringer Mend 4 · Violist Lament 2 to all.
- Chords (neighbours, unordered), all through the Drummer, so at most 2 fire:
  Drum+Horn THUNDER 14 to front enemy · Drum+Bell REQUIEM WARD +8 ward, heal all 2 ·
  Drum+Viol DIRGE 5 to all.
- A chord shows its pair: popup "V + D  DIRGE" (glyphs in their colours), both musicians flash
  and bob together, and the light band holds for one beat before fading.
- Enemies hit the front musician. Survivors heal between fights; the dead stay dead.
- Sim (`-- --simall`): 8 of 24 fixed orders clear all three fights, all with 2 chords (Drummer in a
  middle slot). The starting order loses fight 2 unless the player reorders.

## Iterations

- **v1** (4 musicians, 3 chords): runs; "the beat is quite catchy, combos look awesome". But
  4 notes felt like they limited the melody.
- **v2** (6 musicians, +Lutenist Pluck, +Flutist Echo, 5 chords, 6-beat bar, 720 orders):
  rearranging felt like choosing between songs (yes), but the longer melody "sounds wrong", and
  the player could not really tell which pair made each chord.
- **v3** (back to v1's 4, by the player's choice) + readability: pair glyphs in the chord popup,
  both musicians flash together, band holds a beat. The v2 musicians are kept commented out in
  `main.gd`.
- **v4** (PROCEED: hero choice yes, team building yes, stacked sound yes but iterate later): chord heroes are the reward for winning a fight (pick 1 of 2 from Lutenist,
  Flutist, Cantor). A hero stacks above a ground musician: 4 columns = 4 beats, each column plays
  as one voice (stacked pair chords with itself, either can chord with the next column). Hits go
  to the front ground musician; a stacked one steps down if it falls. New: Cantor (Hymn: heal
  front 2), ANTHEM (Cantor+Horn), LULLABY (Cantor+Lute, enemies' next attack 1 beat later).
  Enemies scale per fight (HP x1 / 1.35 / 1.6, dmg x1 / 1.15 / 1.25). Balance deliberately rough:
  per-fight sim (`-- --simall`) says fight 1 100%, fight 2 58%, fight 3 35% of arrangements win.

## Findings

Hypothesis CONFIRMED, verdict PROCEED, from 1 internal playtester across 3 versions.

- Choosing a line order feels like choosing between songs, and order matters more than expected.
- The 4-beat groove at 120 BPM was the best moment. A 6-beat bar of 6 musicians "sounds wrong".
- Sound and light alone did not show which pair made a chord. A popup naming the pair
  ("V + D  DIRGE") did, so it belongs in the design.
- Open: the fight is passive ("just watching"), which the baton is meant to answer; it was not
  tested here.

Full details in [REPORT.md](REPORT.md).
