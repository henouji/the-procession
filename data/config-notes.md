# config.json notes

- `conductor.bpm`: beats per minute of the base loop and the beat clock (120).
- `conductor.beats_per_bar`: beats in one bar; the base loop is exactly one bar long (4).
- `conductor.visual_offset_ms`: milliseconds subtracted from the audio position to compensate output latency; positive delays beats (default 0).
- `line.ward_cap`: maximum ward the line can hold; Guard cannot raise it above this (20).

# data/heroes/*.tres notes

Each file is a `HeroDef` (src/data/hero_def.gd): `shape` 0 circle, 1 triangle, 2 diamond, 3 cross, 4 heart, 5 crescent, 6 star; `color` is the note hue; `action` 0 Guard, 1 Strike, 2 Mend, 3 Drain, 4 Pluck (weakest enemy), 5 Echo (next column solos twice), 6 Hymn (heal front ground musician); `power` is the ward/damage/heal amount; `max_hp` is full health.

- `drummer.tres`: Guard +4 ward, 30 HP; Rose circle.
- `horn.tres`: Strike 6 to the front enemy, 18 HP; Amber triangle.
- `bell.tres`: Mend 4 to the most wounded musician, 16 HP; Sky Blue cross.
- `viol.tres`: Drain 2 to every enemy, 18 HP; Violet heart.
- `lute.tres`: Pluck 5 to the weakest enemy, 16 HP; Jade diamond. Prototype v4 values.
- `flute.tres`: Echo (no amount, `power` 0), 14 HP; Lime crescent. Prototype v4 HP.
- `cantor.tres`: Hymn heals the front ground musician 2, 16 HP; Magenta star. Prototype v4 values.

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
- `anthem.tres`: cantor + horn, 6 damage to the front enemy and +4 ward. Prototype v4 values.
- `lullaby.tres`: cantor + lute, every enemy's next attack comes 1 beat later (`stall_beats`). Prototype v4 value.

# notes (story 003)

- `notes.note_seconds`: length of each musician's decaying note (0.4); long enough to overlap the chord's replay.
- `notes.note_amplitude`: peak volume of a note, 0 to 1 (0.3).
- `notes.voices`: simultaneous note players in the pool (16; a doubled bar uses twice as many).
- `notes.amplified_freq_ratio`: pitch of the extra voice in a doubled bar, as a ratio of the note (2.0 = one octave up).
- `HeroDef.freq` in `data/heroes/*.tres`: note pitch in Hz; drummer 110.0, horn 329.63, bell 880.0, viol 261.63, lute 293.66, flute 783.99, cantor 196.0.

# fights and runs (story 004)

- `data/enemies/*.tres`: each file is an `EnemyDef` (src/data/enemy_def.gd): `max_hp` and `damage` at fight 1 strength, `period` beats between attacks (4 = once a bar), `width`/`height` silhouette pixels.
  - `wisp.tres`: 30 HP, 2 damage per attack, period 4, 56 x 46.
  - `brute.tres`: 160 HP, 16 damage per attack, period 4, 150 x 110.
- `run.enemy_path`: path template for an enemy id (`res://data/enemies/%s.tres`).
- `run.fights`: the run, in order. Each has `name` (shown in the title), `enemies` (ids, front first), `hp_mult` and `dmg_mult` applied to every enemy in that fight (1.0/1.0, 1.35/1.15, 1.6/1.25). Enemy i first attacks after `period + i % period` beats, so a swarm does not hit at once.
- `run.camp_heal`: HP restored to every living musician on entering camp (999 = full); ward also resets to 0. The fallen stay rests.
- `run.result_beats`: beats the "Fight cleared" pause lasts before camp or the win screen (4).
- `run.text.*`: every on-screen word of the fights, camp and end screens (`%d`/`%s` are filled in by the code).
- `enemy_view.first_x`, `ground_y`, `gap_px`: screen x of the front enemy's centre, its feet y, and the gap between neighbouring enemies (860, 470, 30).
- `enemy_view.body`, `outline`, `eye`, `hurt_flash`: hex colours of an enemy: Mourner Ink body, Bruise Crimson outline, Bone eyes and hit flash. `outline_px`, `eye_px`: line width and eye radius (2, 4).
- `enemy_view.hp_bar_h`, `hp_bar_gap`, `hp_bar_back`, `hp_bar_fill`, `hp_bar_line`: enemy HP bar height, distance below the feet, and colours (6, 12, Ink, Crimson, Bone).
- `enemy_view.band_bar_w`, `band_bar_h`, `band_bar_gap`, `band_bar_back`, `band_bar_fill`: the ground musicians' HP bar size, distance below their feet, colours (56, 6, 14, Ink, Bone).
- `enemy_view.hurt_beats`, `lunge_beats`, `lunge_px`: hit flash length, attack lunge length (beats) and lunge distance (0.5, 0.5, 40).
- `enemy_view.title_x`, `title_y`, `title_size`, `ward_y`, `ward_size`, `text_colour`, `text_outline`, `text_outline_px`: fight title and ward text position, size, colour and outline (40, 50, 24, 84, 18, Bone, Ink, 6).
- `end_screen.win_fill`, `win_text`, `lose_fill`, `lose_text`: hex colours (win Parade Marigold with Ink text; loss Silence with Bone text). `fill_alpha`: fill opacity (0.92); `title_size`, `subtitle_size`, `gap_px`: text sizes and spacing (56, 24, 24).

# reorder screen (story 005)

- `reorder.fill`, `plate`, `plate_alpha`, `text_colour`, `select_colour`: hex colours and opacity: sky fill (opaque, hides the fight), Mourner Ink plates behind text (0.88), Bone text, Brass selection (6C7A9C, 121014, 0.88, D8CFBF, B08D45). `reorder.label_colour`: Ink, for the name and HP text under each musician, which sits on the sky (121014).
- `reorder.select_px`, `slot_outline`, `slot_outline_alpha`, `slot_outline_px`, `hover_alpha`: Brass selection border width (5); empty-slot outline colour, opacity and width (Ink, 0.35, 2); outline opacity of the slot under a dragged musician (0.8).
- `reorder.first_column_x`, `column_spacing`, `ground_y`, `stacked_rise`: screen x of column 0, gap between columns, feet y of the ground row, how much higher the stacked row stands (340, 200, 500, 220).
- `reorder.figure_width`, `figure_height`, `note_size`, `note_halo_scale`, `keyline_px`: same meaning as the `line_view` keys (56, 110, 16, 1.9, 3).
- `reorder.slot_w`, `slot_top_pad`, `slot_bottom_pad`: touch target of one slot: width, pixels above the note centre, pixels below the feet for the labels (150, 20, 56); targets are well over the 64 px floor.
- `reorder.drag_threshold_px`: pointer travel before a press counts as a drag rather than a click (12). `drag_alpha`: opacity of the figure held under the pointer (0.8).
- `reorder.name_size`, `hp_size`, `label_gap_px`: size of the name and HP lines under each musician and the gap between them (20, 18, 22).
- `reorder.title_size`, `hint_size`, `chord_size`, `title_y`, `hint_y`: text sizes and y positions of the title, hint line and chord list (36, 20, 22, 24, 76).
- `reorder.chord_plate_y`, `chord_plate_h`, `chord_x`, `chord_line_gap_px`: the chord list plate: top y, height, left x of text, gap between lines (590, 130, 60, 6).
- `reorder.button_w`, `button_h`, `button_font_size`, `margin_px`: Continue button size and font, and its distance from the bottom-right corner (220, 72, 26, 40).
- `reorder.text.*`: on-screen words of the screen (`%s`/`%d` are filled by the code). The title and Continue button reuse `run.text.camp_title` and `run.text.camp_continue`.
- `reorder.chord_rows`, `chord_column_w`: chord lines per column of the chord plate before wrapping into the next column, and the column width (3, 420).

# chord hero reward (story 006)

- `reward.seed`: seed of the offer draw (1); every fresh run reseeds from it, so a run is reproducible.
- `reward.offer_size`: heroes offered after a won fight (2).
- `reward.pool`: HeroDef .tres paths that can be offered; add a path (and any chords in `harmony.pairs`) to add a hero. Order affects the draw.
- `reward.plate`, `plate_alpha`, `text_colour`, `select_colour`: Mourner Ink card and header plates, their opacity (0.88), Bone text, Brass hover/focus border and chord header (121014, 0.88, D8CFBF, B08D45).
- `reward.card_outline_alpha`, `card_outline_px`: Bone outline of a resting card (0.35, 2). `hover_px`, `select_px`: Brass border width under the mouse, and when focused or pressed (3, 6).
- `reward.card_w`, `card_h`, `card_gap_px`, `card_pad_px`: card size (well over the 64 px touch floor), gap between cards, inner padding (440, 450, 40, 24).
- `reward.section_gap_px`, `line_gap_px`, `header_pad_px`: gap between header and cards, between text lines on a card, header plate padding (24, 6, 16).
- `reward.glyph_size`, `glyph_halo_scale`, `keyline_px`: radius of the note glyph on a card, halo size relative to it, Ink keyline width (22, 1.9, 3).
- `reward.title_size`, `hint_size`, `name_size`, `action_size`, `body_size`, `chord_size`: text sizes (36, 20, 32, 24, 18, 22).
- `reward.slide_px`, `slide_seconds`: the screen slides up this far and fades in over this time, ease-out (24, 0.2).
- `reward.text.*`: every word of the offer. `{n}` is the amount; `chord_line` takes chord name, offered hero, band partner; `actions` is keyed by the `HeroDef.Action` name in lowercase; `effects` by chord effect, joined with `effect_joiner`.

# crescendo (story 009)

- `crescendo.gain_per_chord`: meter points added each time a chord fires (1).
- `crescendo.threshold`: meter points at which the extra music layer fades in, and a full meter bar; must be above 0 (12).
- `crescendo.fade_beats`: beats the layer takes to rise from silent to full (4, one bar).
- `crescendo.layer_notes_hz`: pitch in Hz of the layer's note on each beat of the bar, repeating if shorter than the bar (220.0, 329.63, 261.63, 329.63).
- `crescendo.layer_amplitude`: peak volume of the layer at full level, 0 to 1 (0.12).
- `crescendo.layer_attack_seconds`: rise time at the start of each layer note, to avoid a click (0.02).
- `crescendo.margin_right_px`, `margin_top_px`: distance of the meter plate from the top-right corner (16, 16).
- `crescendo.width_px`, `bar_h_px`, `pad_px`: bar width and height and the plate padding around label and bar (140, 12, 8).
- `crescendo.font_size`, `outline_px`: label text size (18) and width of the bar's outline (1).
- `crescendo.plate`, `plate_alpha`, `text_colour`, `fill_colour`: Mourner Ink plate and its opacity (0.88), Bone label and outline, Bone bar fill (121014, 0.88, D8CFBF, D8CFBF).
- `crescendo.text.label`: the word above the meter bar.

# baton (story 007)

- `baton.chords_to_charge`: chords that must fire to ready one tap; the baton starts each fight empty (3).
- `baton.multiplier`: whole-number multiplier on solos and chord effects in the doubled bar (2).
- `baton_view.x`: screen x of the baton, charge bars and words (640).
- `baton_view.y`: screen y of the middle of the resting stroke (560).
- `baton_view.length`: length of the stroke in pixels (100).
- `baton_view.grip_width`: stroke thickness at the grip (12).
- `baton_view.tip_width`: stroke thickness at the tip (6).
- `baton_view.keyline_px`: Ink outline width around the stroke and charge bars (3).
- `baton_view.colour`: hex colour of the stroke core and halo, the colourless light (FFF6E8).
- `baton_view.halo_alpha`: halo opacity when lit (0.45).
- `baton_view.halo_px`: halo width when ready or queued (8).
- `baton_view.fired_halo_px`: halo width during the doubled bar (14).
- `baton_view.ghost_alpha`: opacity of the unlit stroke while charging (0.25).
- `baton_view.rest_deg`: stroke angle above horizontal at rest (45); keep all three angles between 0 and 90 so it stays diagonal.
- `baton_view.raised_deg`: angle it flicks up to on a tap (75).
- `baton_view.landed_deg`: angle it lands at on a downbeat, and on each beat of the doubled bar (20).
- `baton_view.flick_beats`: beats the upward flick takes (0.2).
- `baton_view.land_beats`: beats before the downbeat at which the queued baton starts to fall (0.35).
- `baton_view.dim_alpha`: opacity of the Ink held over the sky in the doubled bar (0.35).
- `baton_view.dim_ease_beats`: beats the sky takes to darken and to return (0.5).
- `baton_view.pip_w`: width of one charge bar (26).
- `baton_view.pip_h`: height of one charge bar (8).
- `baton_view.pip_gap`: gap between charge bars (10).
- `baton_view.pip_y`: screen y of the top of the charge bars (608).
- `baton_view.pip_fill`: Brass hex colour of a filled charge bar (B08D45).
- `baton_view.label_y`: screen y of the words' baseline (646).
- `baton_view.label_w`: width the words are centred in (400).
- `baton_view.label_size`: text size of the charging, ready and queued words (20).
- `baton_view.amplified_label_size`: text size of the doubled-bar words (28).
- `baton_view.text_colour`: Bone hex colour of the words (D8CFBF).
- `baton_view.text_outline_px`: Ink outline width of the words (6).
- `baton_view.text.charging`: words while charging; the two `%d` are chords collected and needed.
- `baton_view.text.ready`: words when a tap is ready.
- `baton_view.text.queued`: words between the tap and its downbeat.
- `baton_view.text.amplified`: words during the doubled bar; `%d` is `baton.multiplier`.

# chord book (story 010)

- `chord_book.fill`: opaque sky colour behind the book, hiding the camp (6C7A9C).
- `chord_book.plate`: Mourner Ink of the header, the entry plates and their borders (121014).
- `chord_book.plate_alpha`: opacity of the header and of a discovered entry (0.88).
- `chord_book.blank_alpha`: opacity of an undiscovered, empty entry (0.35).
- `chord_book.text_colour`: Bone colour of the title and entry text (D8CFBF).
- `chord_book.border_px`: width of each entry's border (3).
- `chord_book.corner_radius_px`: corner radius of each entry (8).
- `chord_book.header_h`: height of the title strip (88).
- `chord_book.title_size`: title text size (36).
- `chord_book.columns`: entries per row (3).
- `chord_book.entry_w`: entry width (360).
- `chord_book.entry_h`: entry height (120).
- `chord_book.entry_gap_px`: gap between entries, both ways (24).
- `chord_book.line_gap_px`: gap between a chord's name and its pair (8).
- `chord_book.name_size`: chord name text size (28).
- `chord_book.pair_size`: pair text size (20).
- `chord_book.button_x`: left of the Chord Book button on the camp screen and of Close in the book (16).
- `chord_book.button_y`: top of both buttons (12).
- `chord_book.button_w`: width of both buttons (180).
- `chord_book.button_h`: height of both buttons, at the 64 px touch floor (64).
- `chord_book.button_font_size`: text size of both buttons (22).
- `chord_book.text.title`: the book's title.
- `chord_book.text.open`: words on the camp screen button that opens the book.
- `chord_book.text.close`: words on the button that closes the book.
- `chord_book.text.pair_line`: a chord's pair; the two `%s` are the musicians' names.
