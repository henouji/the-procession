# Story 008: Web and Windows export

> **Epic**: The Procession
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: M
> **Build step**: core
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:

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

---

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
