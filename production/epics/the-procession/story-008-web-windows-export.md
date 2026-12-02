# Story 008: Web and Windows export

> **Epic**: The Procession
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: M
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 7

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal). First-ever export; web audio and beat sync are unverified. Use the Compatibility renderer.

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md` Features item 7 and Kill condition:*

- [ ] Export presets exist for Web and Windows Desktop
- [ ] Both builds start and play a full 3-fight run
- [ ] In the browser build the beat, notes and chord lights stay in sync across a full run (or the visual-offset setting fixes any drift)
- [ ] Audio starts after the first user input in the browser
- [ ] A retained smoke note lives in `production/qa/smoke-[date].md`

---

## Implementation Notes

Do a day-1 style spike early: export an empty project plus a beat-synced tone to both targets before the rest depends on it.

---

## Out of Scope

- Android build (Out of scope in the brief)

---

## Files

- export_presets.cfg
- project.godot
- .gitignore
- src/core/conductor.gd
- src/ui/run_demo.gd
- data/config.json
- data/config-notes.md

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: smoke check pass in `production/qa/smoke-*.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-001-conductor-beat-clock.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-02
**Criteria**: 5/5 passing (none deferred)
**Deviations**: Advisory, logged as TD-023 to TD-025: start screen and clock fix beyond a config story (approved); project.yaml still points at the .NET Godot; no specialist engine check on the new code. Closes TD-020 and the export-filter half of TD-002.
**Test Evidence**: `production/qa/smoke-2026-12-02.md` and `production/qa/evidence/story-008-web-windows-export/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Start screen on Windows and web: "Tap to begin", display serif 48, 60% Ink veil, whole screen is the button (`run_demo.gd`, `data/config.json`) · kept 2026-12-02
- The beat clock counts at most 100 ms since the last audio mix (`conductor.gd`, `data/config.json`) · kept 2026-12-02
- Window scales with canvas_items, 16:9 kept; web without threads; release builds (`project.godot`, `export_presets.cfg`) · kept 2026-12-02
- Excluded: production, prototypes, docs, design, tests, studio-tests, tools; font licence shipped; presets committed to git (`export_presets.cfg`, `.gitignore`) · kept 2026-12-02
