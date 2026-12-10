# Story 011: Crescendo, built out

> **Epic**: The Procession
> **Status**: In Progress
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Build step**: deepen — Crescendo
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-03

## Context

**GDD**: `design/gdd/crescendo.md` (not written yet: run `/design-system crescendo` before this story is built)
**Requirement**: Brief Your systems: Crescendo

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] Built out as `design/gdd/crescendo.md` describes

---

## Implementation Notes

Pillar 3: Swell to the Finale. Expected to grow thin story 009 into several stem layers and the world's colour returning; the design doc decides.

---

## Out of Scope

- The Mourning King (separate decision)

---

## Files

src/core/crescendo.gd
src/core/conductor.gd
src/ui/world_view.gd
src/ui/crescendo_meter.gd
src/ui/run_demo.gd
src/ui/reorder_screen.gd
src/ui/twilight_backdrop.gd
data/config.json
data/config-notes.md

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: waived at `qa.level: minimal`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/the-procession/story-009-crescendo-thin.md`
- Unlocks: None
