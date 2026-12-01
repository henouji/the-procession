## Technical Debt Register
Last updated: 2026-12-02
Total items: 7 | Estimated total effort: S + S + S + S + S + S + S

| ID | Category | Description | Files | Effort | Impact | Priority | Status | Added | Sprint |
|----|----------|-------------|-------|--------|--------|----------|--------|-------|--------|
| TD-001 | Code Quality | Line._init asserts on config.json and does not guard malformed JSON (parse_string returns null; assert is stripped in release builds) — from production/epics/the-procession/story-002-the-line.md | src/core/line.gd | S | Low | — | Open | 2026-12-02 | Backlog |
| TD-002 | Architecture | Line reads ward_cap from config.json itself; inject it instead for testability. Exports also need a `*.json` filter or FileAccess returns null — from production/epics/the-procession/story-002-the-line.md | src/core/line.gd, data/config.json | S | Med | — | Open | 2026-12-02 | Backlog |
| TD-003 | Code Quality | Untyped `for column in` loops in Line._front_column and _mend_most_wounded; type as `column: int` — from production/epics/the-procession/story-002-the-line.md | src/core/line.gd | S | Low | — | Open | 2026-12-02 | Backlog |
| TD-004 | Code Quality | Note cross glyph pokes ~5% past its radius; comment says every outline fits inside it — scale the cross or reword the comment — from production/epics/the-procession/story-003-harmony-table.md | src/ui/note_glyph.gd | S | Low | — | Open | 2026-12-02 | Backlog |
| TD-005 | Code Quality | Godot 4.7 draws canvas lines without a feather, so the popup outline (2.0 px) and band core may look thin; 2.0 and HALO_ALPHA are literals in code, not config — from production/epics/the-procession/story-003-harmony-table.md | src/ui/chord_popup.gd, src/ui/line_view.gd, data/config.json | S | Low | — | Open | 2026-12-02 | Backlog |
| TD-006 | Code Quality | Popup divides by zero if popup life or fade config is 0 (rise_px / life, / fade); clamp with maxf — from production/epics/the-procession/story-003-harmony-table.md | src/ui/chord_popup.gd | S | Low | — | Open | 2026-12-02 | Backlog |
| TD-007 | Code Quality | Untyped loop variables `column`/`stacked` and an integer division (slot / 2) raise warnings; enum GlyphShape sits below the exports in hero_def.gd — from production/epics/the-procession/story-003-harmony-table.md | src/ui/line_view.gd, src/data/hero_def.gd | S | Low | — | Open | 2026-12-02 | Backlog |
