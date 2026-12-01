<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Is arranging musician-heroes so neighbours harmonize fun, and can players read which chord fired and why? -->
<!-- Date: 2026-12-02 -->

# Concept Prototype Report: The Procession

> **Date**: 2026-12-02
> **Prototype Path**: Engine (Godot 4.7.2, GDScript)
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

"If the player reorders 4 musicians between fights so harmony pairs stand side by side, they
will feel like a conductor discovering a build. We will know this is true if a player who has not
been told the rules (a) deliberately reorders to chase a specific pair by fight 3, and (b) can say
which chord fired and why after a fight."

---

## Riskiest Assumption Tested

Arranging neighbours so chords fire is an interesting decision, **and** a player can read which
pair made a chord from icon, sound and light alone, without being taught the harmony table.

It proved out with one qualification: the decision half held in every version. The readability
half failed with sound and light alone (v2: "not really") and held once a popup named the pair in
text (v3).

---

## Approach

A single-scene Godot project, all logic in one script (`main.gd`), built and iterated in one
session across three versions:

- The line is a step sequencer: each beat, the next musician (back to front) plays a note
  generated in code and performs a solo action.
- Neighbours listed in a harmony table fire a chord when the second one plays: both notes sound
  together, a coloured light band joins them, and the chord's name pops up.
- Enemies hit the front musician. Click two musicians to swap them between fights. 3 fights.
- A headless simulator (`-- --simall`) plays every possible line order through all three fights,
  used to tune balance between plays.

**Path chosen:** Engine
**Reason for path:** the hypothesis depends on hearing and seeing chords land on the beat, which a
paper prototype cannot show; Godot 4.7.2 was already installed and is the shipping engine.

**Shortcuts taken (intentional):**
- Coloured shapes and letter glyphs; no art. Tones synthesized in code; no audio assets, no base
  music loop.
- Beat clock is a plain frame timer, not synced to an audio stream's playback position, with no
  latency compensation.
- No baton tap (it tests a different risk), no crescendo, recruit, rest, tune or Chord Book.
- Hardcoded constants block, no tests, no menus beyond the reorder screen, no export.

---

## Result

Three versions, each played by the user:

- **v1: 4 musicians (Drummer, Hornist, Bell-ringer, Violist), 4-beat bar, 3 chords all through
  the Drummer.** Ran first time from VS Code F5. "There's a beat there and it's quite catchy,
  seeing the combos look awesome." The user felt 4 musicians "will limit how a melody can be
  played."
- **v2: 6 musicians (+ Lutenist: Pluck, + Flutist: Echo, the next musician acts twice), 6-beat
  bar, 5 chords with at most 4 firing at once.** Rearranging felt like choosing between songs:
  "Yes." But "longer sounds wrong," and asked whether they could tell which pair made each chord:
  "not really."
- **v3: back to v1's 4 at the user's choice ("just the 4"), with readability fixes:** the chord
  popup names the pair ("V + D  DIRGE", each letter in its musician's colour), both musicians
  flash and bob together, and the light band holds for one beat. Readability: "Yes, there's a
  pop up on screen."

Debrief:
- **Hypothesis:** CONFIRMED.
- **Best moment:** the groove itself, the band marching on the beat while the fight resolves.
- **Worst moment:** not knowing who made a chord (v2, fixed in v3), and just watching the fight.
- **Surprise:** order mattered more than expected.
- **Verdict:** PROCEED.

Simulator observations (every order kept fixed for all three fights):
- **v1 and v3:** 8 of 24 orders clear the run. All 8 have 2 chords adjacent (the Drummer in a
  middle slot), and no single-chord line wins. The starting order loses fight 2 unless the player
  reorders.
- **v2, before tuning:** enemies still on a 4-beat cadence against a 6-beat bar won only 6 of 720
  runs, all with the sustain chords.
- **v2, after tuning:** 205 of 720 orders won. Win rate by chords adjacent: 0 → 0%, 1 → 4%,
  2 → 37%, 3 → 74%, 4 → 80%.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine |
| Iterations to playable | 1 (two parse errors fixed before the first play; ran first time from VS Code F5) |
| Prototype duration | 1 session (same day), 3 played versions |
| Playtesters | 1 internal (the user, who saw the build change between versions); 0 external |
| Feel assessment | The 4-beat bar at 120 BPM with one musician per beat is catchy. A 6-beat bar of 6 different timbres with nothing underneath "sounds wrong". The chord name fading within ~1 beat, with up to 4 chords a bar, could not be read |
| Hypothesis verdict | CONFIRMED (readability only with the pair named in text) |

---

## Recommendation: PROCEED

The core loop works: one player reordered on purpose, felt they were choosing between songs, and
found that order mattered more than expected; a single swap flips a fight from loss to win in the
simulator too. The 4-beat groove was the best moment, and the chord's sound plus light plus popup
is what made v1 feel "awesome." Readability failed without the pair named, and passed with it, so
the fix is known and cheap.

The two open risks go forward as named questions, not blockers:
- **Passivity.** "Just watching the fight" was a worst moment, which the baton is meant to answer.
- **Thin evidence.** One internal playtester, so one session with an untold player is still worth
  running before heavy content work.

---

## If Proceeding

- **Core tuning values discovered:**
  - 4 musicians, 4-beat bar, 120 BPM, one musician per beat.
  - Solos: Guard +4 ward, Strike 6, Mend 4, Lament 2 to all.
  - Chords: Thunder 14 to the front enemy, Requiem Ward +8 ward / heal all 2, Dirge 5 to all.
  - Enemies: Wisp 30 HP, 2 dmg per bar; Brute 160 HP, 16 dmg per bar.
  - Ward cap 20. The chord band holds for 1 beat, then fades over 0.6 s.
  - At this size, 8 of 24 orders win a 3-fight run.
- **Assumptions confirmed:**
  - Line order as the build is a real decision.
  - Synergies you hear and see on the beat are satisfying ("combos look awesome").
  - The first chord firing untaught (one pair adjacent at the start) works as onboarding.
  - "The line closes up" after a death works mechanically.
- **Assumptions disproved:**
  - Sound and light alone do not teach which pair made a chord. The popup naming the pair must be
    part of the design, not polish.
  - More musicians in the line does not mean a better melody: the 6-beat bar broke the groove.
    The concept's "4-6 musicians in the line" needs rethinking. Keep the bar at 4 (or a multiple
    of 4) and grow variety by other means, for example a larger roster to choose from.
- **Emergent mechanics:**
  - Fallen musicians become silent rests rather than shortening the bar. A shrinking bar made the
    survivors act faster, and a lone healer stalled a fight forever. The rest is also audibly
    "every death changes the song."
  - A hub instrument (all chords through one musician) gives one winning shape, so harmony tables
    should form more than one hub.
  - The Flutist's Echo (buff the next in line) is a strong purely positional effect, worth keeping
    for Pillar 1 if the roster grows.

**Next steps:**
1. Run one session with an untold player: does the popup make the pairs readable for them too?
2. A spike on the baton tap, the passivity question (`/prototype --spike`).
3. At `workflow: minimal`: `/create-stories` from the design record, then `/dev-story` on the first
   story, carrying the learnings above into the stories. The design record at this tier is
   `design/game-brief.md`, which does not exist yet; the concept doc holds the design today.

CD-PLAYTEST review: skipped (solo review mode).

---

## v4: Roguelike reward and team building (added 2026-12-02, verdict PROCEED)

Reopened after the v3 verdict to test the user's idea: grow the band past 4 without breaking the
4-beat groove, and make the new musicians the run's reward.

**What was built:**
- **Columns:** 4 columns = 4 beats. Each column holds a ground musician and, optionally, one
  "chord hero" stacked above.
- **A column plays as one voice:** both musicians act on its beat. A stacked pair chords with
  itself, and either musician can chord with anyone in the next column.
- **Hits:** they go to the front ground musician. If that musician falls, the one stacked above
  steps down.
- **The reward:** chord heroes come from winning a fight, a pick of 1 from 2 offered. The pool is
  the Lutenist (Pluck), the Flutist (Echo) and a new Cantor (Hymn: heal the front musician).
  The Cantor adds two chords: ANTHEM (Cantor+Horn: front hit plus ward) and LULLABY
  (Cantor+Lute: delays every enemy's next attack).
- **The run:** 4 → 5 → 6 musicians across 3 fights, with enemies scaling per fight
  (HP x1 / 1.35 / 1.6, damage x1 / 1.15 / 1.25).

**Result (the user's answers):**
- Picking a chord hero feels like a real choice: **yes**.
- Deciding where to stack them feels like team building: **yes**.
- A stacked pair sounds right on the beat: **yes, but it needs iterating later**.
- Verdict: **PROCEED**.

**Simulator** (`-- --simall`, each fight judged on its own across every band the player could have
by then, starting at full health). Balance was left deliberately rough at the user's request
("don't balance yet, the idea is an MVP of the roguelike element and the team building").
- **Fight 1:** 24 arrangements, all win. It's a teaching fight.
- **Fight 2:** 1,440 arrangements, 58% win. Every hero pick is viable (52-64%).
- **Fight 3:** 12,960 arrangements, 35% win. Lute+Flute wins 24%, Lute+Cantor 48%.
- About two thirds of fight-3 winners use a stacked chord.
- Requiem Ward is in about 90% of winning fight-3 lines. Sustain dominates whenever enemy damage
  rises, as it did in v2.

**Carry into design:**
- Stacking solves "more voices" without lengthening the bar. 6-beat bars broke the groove;
  4 columns with 2 voices kept it.
- Recruiting chord heroes after a win is the roguelike spine: the band grows, and every new hero
  re-poses the arrangement question (Pillar 1). This brings the concept's recruit step, cut from
  the original MVP, back into the MVP.
- **Follow-ups:**
  - How a stacked pair sounds (voicing and mix of two instruments on one beat).
  - Sustain dominance (Requiem Ward).
  - A larger hero pool, so offers vary more than 2 of 3.

---

## Lessons Learned

- **What assumptions were broken by actually building this?**
  - The concept assumed that a fixed harmony table shown with icon, sound and light would be
    learnable. Without the pair's names on screen, it was not.
  - It also assumed a longer line would mean more melody; it meant less groove.
  - And it assumed a band that loses a member just plays a shorter loop. In practice that made
    survivors faster and could stall fights forever.
- **What surprised us that didn't show up in the brainstorm?**
  - How much a single swap matters.
  - That the groove, rather than the synergy math, was the best moment.
- **What would we test differently next time?**
  - Use an untold external player from the first build: the user saw every version, which weakens
    the readability evidence.
  - Run the full-permutation simulator before the first play: it found the stalled-fight bug and
    the one-chord-dominates balance in seconds.

---

> *Prototype code location: `prototypes/procession-concept/`*
> *This code is throwaway. Never refactor into production.*
