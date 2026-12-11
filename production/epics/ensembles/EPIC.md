# Epic: Ensembles

**Goal:** Build a band whose members unlock an ensemble bonus and an ensemble-style arrangement.
**Source:** `design/game-brief.md` — Hero roster and ensemble set bonuses; Core loop.
**Status:** Design draft; stories blocked pending decisions below.
**Scope:** First slice: Piano-Violin Duo and Mariachi-inspired ensemble, with placeholder music first. Finished original arrangements follow in this epic.
**Out of scope:** Jazz Quartet, Brass Band and Rock Band in the first slice; balance tuning; permanent upgrades.

## Design and decisions

- The Duo requires Pianist and Violinist. The Mariachi-inspired ensemble requires Trumpeter, Violinist, Guitarist and Bassist.
- At fight start, a complete set grants its passive without requiring adjacency. The set and bonus last through the fight even if a member falls. Existing neighbour chords remain separate.
- Counterpoint heals the most-wounded hero on a neighbour chord. Fanfare increases neighbour-chord damage.
- A complete set replaces the base music with its ensemble-style arrangement. A fallen member's instrument track becomes silent while the remaining arrangement continues.
- Members may be shared across recipes; the first two recipes cannot both be complete in the four-column line.

**Provisional implementation direction, not an approved change to the brief:**

- Retain the current cast; map the existing Violist and Hornist to Violinist and Trumpeter only if their identities and instruments are approved. Add Pianist, Guitarist and Bassist to the reward pool; keep the starting line unchanged. Story 019 supplies switching.
- For an initial non-final configuration, heal 1 health per chord with Counterpoint; pick the living column missing the most health, resolving ties front to back and never exceeding maximum health. Add 1 damage to each damaging chord with Fanfare before the baton's multiplier. Keep both values data-driven and do not treat them as balanced.
- Keep the Conductor as the single beat-clock owner. Select an ensemble arrangement or the normal base track between fights; use independently controllable instrument layers sharing the same beat grid. Preserve the run-long Crescendo meter, sky and synchronized swell layers when selecting a different arrangement.
- Mute a fallen member's arrangement layer as soon as the fall is reported. The Duo's nonmember columns retain their existing solo sounds but do not add instrument tracks to the Duo arrangement. Log a named error for unavailable required placeholder audio rather than silently pretending the ensemble track is playing.
- Show the active ensemble name and passive on the between-fight arrangement screen; use existing chord feedback during combat. Exact UI treatment remains to be designed.

These are recommendations for resolving the open design, not decisions already recorded in the brief. Complete and approve those decisions before marking the relevant stories Ready.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | First-slice ensemble roster | Integration | Blocked — cast and availability undecided | N/A |
| 002 | Ensemble recognition and passives | Integration | Blocked — buff details and roster identity undecided | N/A |
| 003 | Placeholder ensemble arrangements | Visual/Feel | Blocked — audio and Crescendo interaction undecided | N/A |
| 004 | Finished ensemble arrangements | Visual/Feel | Blocked — placeholder playback and music acceptance undecided | N/A |

## Dependencies and review

- Story 001 builds on `production/epics/the-procession/story-019-hero-stacks-and-switching.md`.
- Story 003 must preserve the agreed Conductor and run-long Crescendo behavior; coordinate with `production/epics/the-procession/story-011-crescendo-built-out.md`.
- Existing-story findings and proposed corrections are recorded separately in the session's story-validity review; existing story files and their epic table have not been changed.
- No epics index exists at `production/epics/index.md`.
