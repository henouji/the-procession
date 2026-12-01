# config.json notes

- `conductor.bpm`: beats per minute of the base loop and the beat clock (120).
- `conductor.beats_per_bar`: beats in one bar; the base loop is exactly one bar long (4).
- `conductor.visual_offset_ms`: milliseconds subtracted from the audio position to compensate output latency; positive delays beats (default 0).
- `line.ward_cap`: maximum ward the line can hold; Guard cannot raise it above this (20).

# data/heroes/*.tres notes

Each file is a `HeroDef` (src/data/hero_def.gd): `shape` 0 circle, 1 triangle, 2 diamond (reserved), 3 cross, 4 heart; `color` is the note hue; `action` 0 Guard, 1 Strike, 2 Mend, 3 Drain; `power` is the ward/damage/heal amount; `max_hp` is full health.

- `drummer.tres`: Guard +4 ward, 30 HP; Rose circle.
- `horn.tres`: Strike 6 to the front enemy, 18 HP; Amber triangle.
- `bell.tres`: Mend 4 to the most wounded musician, 16 HP; Sky Blue cross.
- `viol.tres`: Drain 2 to every enemy, 18 HP; Violet heart.

# harmony and chord feedback (story 003)

- `harmony.pairs`: list of HarmonyPair .tres paths forming the harmony table; add a path to add a chord.
- `harmony.first_fight_line`: hero ids back to front (column 0 first) for the first fight; exactly one adjacent pair (viol then drummer = DIRGE).
- `harmony.band_hold_beats`: beats the light band stays at full strength (1).
- `harmony.band_fade_beats`: beats the band takes to fade out after the hold (0.5).
- `harmony.band_width_px`: thickness of the band's coloured halo (14).
- `harmony.band_keyline_px`: extra thickness of the black keyline around the band (3).
- `harmony.band_core_px`: thickness of the white centre line of the band (3).
- `harmony.popup_beats`: how long the pair popup lives, in beats (2.0; keep >= 1 so it is readable a full beat).
- `harmony.popup_font_size`: popup text size in pixels (30).
- `harmony.popup_rise_px`: how far the popup drifts upward over its life (16).
- `harmony.popup_stack_gap_px`: vertical gap between popups from chords on the same beat (44).
- `harmony.popup_above_px`: gap from the higher chord note up to the popup centre, so the plate clears the light band (72).
- `harmony.popup_glyph_scale`: popup note-glyph radius as a fraction of `popup_font_size` (0.55).
- `harmony.popup_fade_beats`: beats at the end of the popup's life spent fading out (0.5).
- `harmony.flash_beats`: beats both musicians of a chord stay flashing (0.5).
- `harmony.bob_beats`: beats one bob (rise and fall) takes (0.5).
- `harmony.bob_px`: height of the bob in pixels (16).
- `line_view.first_column_x`, `column_spacing`: screen x of column 0 and the gap between columns (250, 150).
- `line_view.ground_y`, `stacked_rise`: screen y of the ground musicians' feet and how much higher the stacked row stands (470, 170).
- `line_view.figure_width`, `figure_height`: musician silhouette size in pixels (56, 110).
- `line_view.note_size`: radius of the note glyph (circle, triangle, diamond, cross or heart; set by `shape` in the hero file) above each head (16); `note_halo_scale`: halo size relative to the note (1.9); `keyline_px`: black outline width (3).

# data/harmonies/*.tres notes

Each file is a `HarmonyPair` (src/data/harmony_pair.gd): `hero_a`/`hero_b` are HeroDef ids, unordered; the chord fires when the second of the two plays beside the first.

- `thunder.tres`: drummer + horn, 14 damage to the front enemy.
- `requiem_ward.tres`: bell + drummer, +7 ward and 1 heal to every living musician.
- `dirge.tres`: drummer + viol, 5 damage to every enemy.

# notes (story 003)

- `notes.note_seconds`: length of each musician's decaying note (0.4); long enough to overlap the chord's replay.
- `notes.note_amplitude`: peak volume of a note, 0 to 1 (0.3).
- `notes.voices`: simultaneous note players in the pool (8).
- `HeroDef.freq` in `data/heroes/*.tres`: note pitch in Hz; drummer 110.0, horn 329.63, bell 880.0, viol 261.63.
