# config.json notes

- `conductor.bpm`: beats per minute of the base loop and the beat clock (120).
- `conductor.beats_per_bar`: beats in one bar; the base loop is exactly one bar long (4).
- `conductor.visual_offset_ms`: milliseconds subtracted from the audio position to compensate output latency; positive delays beats (default 0).
- `conductor.max_mix_age_ms`: most milliseconds since the last audio mix that the beat clock will count; stops beats running ahead while a browser mixes nothing (100).
- `start_screen.fill_alpha`: opacity of the Ink veil over the first fight before the first tap (0.6).
- `start_screen.font_size`: size of the start words, in the display serif (48).
- `start_screen.text`: words on the start screen.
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
- `harmony.first_fight_line`: hero ids back to front (column 0 first) for the first fight; exactly one adjacent pair (viol then drummer = STOMP).
- `harmony.band_hold_beats`: beats the light band stays at full strength (1).
- `harmony.band_fade_beats`: beats the band takes to fade out after the hold (0.5).
- `harmony.band_width_px`: thickness of the band's coloured halo (14).
- `harmony.band_keyline_px`: extra thickness of the black keyline around the band (3).
- `harmony.band_core_px`: thickness of the white centre line of the band (3).
- `harmony.popup_beats`: how long the pair popup lives, in beats (4.5: with the 0.5 fade it is held one full bar).
- `harmony.popup_font_size`: popup text size in pixels (30).
- `harmony.popup_rise_px`: how far the popup drifts upward over its life (16).
- `harmony.popup_stack_gap_px`: step a new popup moves up while it would cover one still held (74). `harmony.popup_min_y`: highest the popup centre may start (34).
- `harmony.popup_above_px`: gap from the higher chord note up to the popup centre (84).
- `harmony.popup_glyph_scale`: popup note-glyph radius as a fraction of `popup_font_size` (0.55).
- `harmony.popup_fade_beats`: beats at the end of the popup's life spent fading out (0.5).
- `harmony.flash_beats`: beats both musicians of a chord stay flashing (0.5).
- `harmony.bob_beats`: beats one bob (rise and fall) takes (0.5).
- `harmony.bob_px`: height of the bob in pixels (16).
- `line_view.first_column_x`, `column_spacing`: screen x of column 0 and the gap between columns (250, 150).
- `line_view.ground_y`, `stacked_rise`: screen y of the ground musicians' feet and how much higher the stacked (back) row stands (498, 30); both rows' feet stay below `world.road_y`. `stacked_offset_x`: x of a stacked hero relative to its front musician (-64); keep it negative: the line marches right, so the back row is to the left. `hp_gap`: HP ribbon distance below the feet (8).
- `line_view.figure_height`: height the notes sit above, at least the tallest hero (124). Hero heights are in `figures`.
- `line_view.note_size`: radius of the note glyph (circle, triangle, diamond, cross or heart; set by `shape` in the hero file) above each head (16); `note_halo_scale`: halo size relative to the note (1.9); `keyline_px`: black outline width (3).

# data/harmonies/*.tres notes

Each file is a `HarmonyPair` (src/data/harmony_pair.gd): `hero_a`/`hero_b` are HeroDef ids, unordered; the chord fires when the second of the two plays beside the first.

- `thunder.tres`: drummer + horn, 14 damage to the front enemy.
- `echo_ward.tres`: bell + drummer, +7 ward and 1 heal to every living musician.
- `stomp.tres`: drummer + viol, 5 damage to every enemy.
- `anthem.tres`: cantor + horn, 6 damage to the front enemy and +4 ward. Prototype v4 values.
- `lullaby.tres`: cantor + lute, every enemy's next attack comes 1 beat later (`stall_beats`). Prototype v4 value.

# notes (story 003)

- `notes.voices`: simultaneous sound players in GameAudio's pool (24): notes, chord arpeggios and effects all share it; when every player is busy the oldest is cut.
- `HeroDef.freq` in `data/heroes/*.tres`: note pitch in Hz; drummer 110.0, horn 329.63, bell 880.0, viol 261.63, lute 293.66, flute 783.99, cantor 196.0.
- Each musician's sound is `audio.voices` (story 018); `note_seconds` and `note_amplitude` are gone.

# audio (story 018)

Chiptune sounds, rendered at startup by `ChipSynth` (`src/audio/chip_synth.gd`) and played by `GameAudio` (`src/audio/game_audio.gd`); the base march by the Conductor. Crescendo adds no music stems and the baton adds no octave voice. Target: `prototypes/procession-audio-sample/`.

Migration: `Conductor.stem_count` is now always 0; `set_stem_level` is deprecated and warns. Remove stem-control calls and use the beat clock for visual fades instead. The unused `audio.stems`, `audio.double_gain`, and `notes.amplified_freq_ratio` settings were removed.

Levels and mix:
- `audio.sample_rate`: samples per second of every rendered sound (22050).
- `audio.master_gain`: level of everything, march and sounds, 0 to 1 (0.3). Set so a full fight peaks just under 0 dBFS: measured in `production/qa/evidence/story-018-chiptune-audio/analysis.txt`.
- `audio.env_steps`: volume steps of every envelope (15, the 4-bit chip feel).
- `audio.seed`: noise seed; the same seed renders the same sounds.
- `audio.musician_rms`, `musician_rms_window_s`: every musician voice is levelled to this RMS over its first 0.25 s, then multiplied by its `trim` (0.16, 0.25).
- `audio.column_pan`: pan of each column, -1 left to 1 right, as on screen (-0.5, -0.17, 0.17, 0.5). `enemy_pan` for enemy-side sounds (0.75), `band_pan` for ward and heal (-0.2). Pans are runtime buses named "Chip pan ±x.xx" with an `AudioEffectPanner`.

Timing, in seconds after the event:
- `audio.action_hit_delay_s`: a musician's Strike, Drain or Pluck lands (0.05). Which actions: `action_hit_actions`.
- `audio.chord_sting_delay_s`: the chord's arpeggio after the first player's replayed note (0.06). `chord_fx_delay_s` (0.13): its first effect sound after the arpeggio starts; `chord_fx_gap_s` (0.12) between effects of one chord.
- `audio.chord_stagger_s`: a second chord in the same frame (a stacked hero's) waits this long, so both read (0.14). `chord_doubled_boost`: arpeggio and effect level in a doubled bar (1.25).
- `audio.hurt_delay_s`, `fall_delay_s`: a hit or block after an enemy attack sound (0.1); a fall slide after the hit (0.15).
- `audio.pick_preview_delay_s`, `pick_preview_gain`: a picked reward hero's note after the pick chirp (0.05, 0.7).

Choices:
- `audio.heavy_enemies`: enemy ids that make a fight open with `sting_heavy` instead of `sting_light`.
- `audio.enemy_attack_sounds`, `enemy_fall_sounds`: sound per enemy id, with `default`.
- `audio.chord_effect_sounds`: sound per chord effect. Effects sound in the order damage (or damage_to_all, which replaces it), ward, heal_all, stall_beats.

Base loop (`audio.groove`), one seamless loop; the Conductor's beat length is the loop length over its beats:
- `bars`: loop length in bars (2). `gain`: level of the whole groove (0.31, about 2 dB under the musicians).
- `hits`: each `sound` on listed `beats` (within the loop, from 0) or `every` n beats from `offset`, at an optional `gain`. Kick on 1 and 3 plus the and-of-4 in bar 2, snare on 2 and 4, closed hats on the beat, open on the off-beat.
- `bass_hz`, `bass_sound`, `bass_gain`: one bass note per beat, oom-pah in A minor then C (A1 E2 A1 E2 | C2 G2 E2 G1).

Sound specs (`audio.voices` by `HeroDef.id`, with `default`; `audio.sounds` by name). A spec has `layers`, optional `gain`, `echo_beats` / `echo_gain` (the whole sound again, later and quieter), and for voices `trim`. A layer has:
- `wave`: `pulse`, `tri` (4-bit stepped), `noise`, or `metal` (93-step repeating noise, pitched like a hi-hat).
- `dur`: seconds. `at` (seconds) or `at_beats`: start within the sound. `gain`: level.
- Pitch: `hz`, or `ratio` of the base pitch (a musician's `freq`). For noise, the rate at which it changes value.
- `duty`: pulse width (0.125 thin, 0.5 square). `pwm`: [rate Hz, depth] width wobble.
- `sweep_from`, `sweep_tau`: pitch starts at this multiple and settles to 1 with this time constant (drum drop, horn scoop). `glide_to`: pitch multiple reached at the end (slides). `hump_hz`: extra pitch rising and falling over the sound (baton swish).
- `vibrato`: [rate Hz, depth, delay s]. `tremolo`: [rate Hz, depth].
- `env`: `{"decay": tau}`, `{"adsr": [attack, decay, sustain, release]}`, or `{"hump": true}`.
- `arp` with `step`: the layer repeated at each pitch multiple, `step` seconds apart.
- `chord_sting` is special: an arpeggio of the two chord pitches then both an octave up, `step` apart, each folded into `fold_hz`.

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
- `enemy_view.body`, `hurt_flash`: Mourner Ink body and the Bone flash on a hit.
- `enemy_view.hp_bar_h`, `hp_bar_gap`: enemy HP bar height and its distance above the enemy (8, 8). Colours come from `stationery` (crimson on Ink).
- `enemy_view.tell_beats`, `tell_rear_deg`: beats before an attack during which the cracks show and the enemy rears, and the rear angle (1, 8). `card_pad_px`: padding of the fight title card (16).
- `enemy_view.hurt_beats`, `lunge_beats`, `lunge_px`: hit flash length, attack lunge length (beats) and lunge distance (0.5, 0.5, 40).
- `enemy_view.title_x`, `title_y`, `title_size`, `ward_y`, `ward_size`: fight title and ward text position and size (40, 50, 24, 84, 18).
- `end_screen.win_fill`, `win_text`, `lose_fill`, `lose_text`: hex colours (win Parade Marigold with Ink text; loss Silence with Bone text). `fill_alpha`: fill opacity (0.92); `title_size`, `subtitle_size`, `gap_px`: text sizes and spacing (56, 24, 24).

# reorder screen (story 005)

- `reorder.stage_face`, `stage_lip`, `stage_x`, `stage_w`, `stage_lip_h`, `stage_overhang_px`: raised stage colours and shape; its floor runs from the back row's feet (`ground_y` - `stacked_rise`) to `stage_lip_h` below the front row's. `camera_zoom`: Arrangement closer camera (1.12). `band_alpha`: opacity of the preview chord bands (0.4).
- `reorder.select_px`, `slot_outline_alpha`, `slot_outline_px`, `hover_alpha`: Brass selection border width (5); Ink slot outline opacity and width; outline opacity of the slot under a dragged musician (0.8).
- `reorder.first_column_x`, `column_spacing`, `ground_y`, `stacked_rise`: screen x of column 0, gap between columns, feet y of the ground row, how much higher the stacked (back) row stands (380, 200, 522, 36).
- `reorder.stacked_offset_x`: x of a stacked hero relative to its front musician (-80); keep it negative, as in `line_view`.
- `reorder.back_label_rise`: how far above its glyph centre the top of a back musician's name card sits; the HP ribbon goes between card and glyph (82).
- `reorder.figure_height`: height the glyph previews sit above (138). `note_size`, `keyline_px`: glyph preview radius and Ink outline (14, 3).
- `reorder.slot_w`, `slot_top_pad`, `slot_bottom_pad`: touch target of one slot: width, pixels above the glyph centre, pixels below the front musician's feet (100, 14, 62); over the 64 px floor. A column's two slots meet halfway between the two musicians' feet; the back slot runs from `slot_top_pad` above its name card to `slot_top_pad` below its feet. Keep `slot_w` at most half of `column_spacing` so no two slots overlap.
- `reorder.drag_threshold_px`: pointer travel before a press counts as a drag rather than a click (12). `drag_alpha`: opacity of the figure held under the pointer (0.8).
- `reorder.name_size`, `hp_size`: name and HP text (18, 18). `hp_gap`, `label_top_px`, `label_h`, `label_line_px`: HP ribbon and name card placement below the feet.
- `reorder.title_size`, `hint_size`, `chord_size`, `title_y`, `hint_y`: text sizes and text baselines of the title and hint (36, 20, 22, 42, 72). `header_y`, `header_h`, `header_pad_px`: the card behind them.
- `reorder.chord_plate_y`, `chord_plate_h`, `chord_plate_margin_px`, `chord_x`, `chord_line_gap_px`: the chord list card: top y, height, side margin, left x of text, gap between lines (596, 118, 8, 60, 6).
- `reorder.toggle_x`, `toggle_y`, `toggle_w`, `toggle_h`, `toggle_font_size`: the "Reduce screen pulse" button (16, 88, 240, 64, 18).
- `reorder.button_w`, `button_h`, `button_font_size`, `margin_px`: Continue button size and font, and its distance from the bottom-right corner (220, 72, 26, 40).
- `reorder.text.*`: on-screen words of the screen (`%s`/`%d` are filled by the code). The title and Continue button reuse `run.text.camp_title` and `run.text.camp_continue`.
- `reorder.chord_rows`, `chord_column_w`: chord lines per column of the chord plate before wrapping into the next column, and the column width (3, 420).

# chord hero reward (story 006)

- `reward.seed`: seed of the offer draw (1); every fresh run reseeds from it, so a run is reproducible.
- `reward.offer_size`: heroes offered after a won fight (2).
- `reward.pool`: HeroDef .tres paths available from a new profile; order affects the draw.
- `reward.locked_pool`: HeroDef paths keyed by hero ID; an entry is eligible only after its configured Chord Book discovery.
- `reward.plate`, `plate_alpha`, `text_colour`, `select_colour`: Mourner Ink card and header plates, their opacity (0.88), Bone text, Brass hover/focus border and chord header (121014, 0.88, D8CFBF, B08D45).
- `reward.card_outline_alpha`, `card_outline_px`: Bone outline of a resting card (0.35, 2). `hover_px`, `select_px`: Brass border width under the mouse, and when focused or pressed (3, 6).
- `reward.card_w`, `card_h`, `card_gap_px`, `card_pad_px`: card size (well over the 64 px touch floor), gap between cards, inner padding (440, 450, 40, 24).
- `reward.section_gap_px`, `line_gap_px`, `header_pad_px`: gap between header and cards, between text lines on a card, header plate padding (24, 6, 16).
- `reward.glyph_size`, `glyph_halo_scale`, `keyline_px`: radius of the note glyph on a card, halo size relative to it, Ink keyline width (22, 1.9, 3).
- `reward.title_size`, `hint_size`, `name_size`, `action_size`, `body_size`, `chord_size`: text sizes (36, 20, 32, 24, 18, 22).
- `reward.slide_px`, `slide_seconds`: the screen slides up this far and fades in over this time, ease-out (24, 0.2).
- `reward.text.*`: every word of the offer. `{n}` is the amount; `chord_line` takes chord name, offered hero, band partner; `actions` is keyed by the `HeroDef.Action` name in lowercase; `effects` by chord effect, joined with `effect_joiner`.

# crescendo (story 009, built out in story 011)

- `crescendo.gain_per_chord`: meter points added each time a chord fires (1).
- `crescendo.loss_per_fall`: meter points lost when a musician falls, floored at 0 (3).
- `crescendo.stem_thresholds`: meter points that bring in visual sky tiers 1, 2 and 3 (6, 12, 18); must strictly increase and the first must be above `release_margin`, else the game asserts. The last is also a full meter bar; the others are its ticks. The key retains its old name but no audio stems play.
- `crescendo.release_margin`: a tier leaves below its threshold minus this margin, so it does not flutter (2, so out below 4, 10, 16).
- `crescendo.fade_beats`: beats each sky tier takes to reach a new level (4, one bar), including a reversal from a partial fade. Fade-ins start on the next downbeat; fade-outs start immediately. A paused Conductor clock holds them.
- `crescendo.margin_right_px`, `margin_top_px`: distance of the meter plate from the top-right corner (16, 16).
- `crescendo.width_px`, `bar_h_px`, `pad_px`: bar width and height and the card padding around label and bar (140, 12, 8).
- `crescendo.font_size`, `outline_px`: label text size (18) and width of the bar's outline (2).
- `crescendo.fill_colour`: Bone bar fill. The card and label colours come from `stationery`.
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
- `baton_view.dim_alpha`: opacity of the Ink held over the backdrop in the doubled bar (0.35); layers stop at `world.layer_floor_luma`.
- `baton_view.dim_ease_beats`: beats the sky takes to darken and to return (0.5).
- `baton_view.pip_w`: width of one charge bar (26).
- `baton_view.pip_h`: height of one charge bar (8).
- `baton_view.pip_gap`: gap between charge bars (10).
- `baton_view.pip_y`: screen y of the top of the charge bars (608).
- `baton_view.pip_fill`: Brass hex colour of a filled charge bar (B08D45).
- `baton_view.pip_outline_px`: width of the Bone frame around each charge bar (2).
- `baton_view.label_y`: screen y of the words' baseline (646).
- `baton_view.label_w`: width the words are centred in (400).
- `baton_view.label_size`: text size of the charging, ready and queued words (20).
- `baton_view.amplified_label_size`: text size of the doubled-bar words (28).
- `baton_view.card_w`, `card_y`, `card_h`: width, top and height of the Ink card behind the charge bars and words (240, 599, 60). Card and text colours come from `stationery`.
- `baton_view.text.charging`: words while charging; the two `%d` are chords collected and needed.
- `baton_view.text.ready`: words when a tap is ready.
- `baton_view.text.queued`: words between the tap and its downbeat.
- `baton_view.text.amplified`: words during the doubled bar; `%d` is `baton.multiplier`.

# chord book (stories 010 and 012)

- `chord_book.unlock_by_chord`: stable, alphabetically sorted hero-ID pairs mapped to hero IDs in `reward.locked_pool`. Discoveries persist in `user://chord_book.json`; unlocks are derived from the saved chord IDs.
- `chord_book.unlock_summary_size`: font size of the unlocked-recruit summary.
- `chord_book.text.unlocks_none`, `unlocks`: localized text for no new recruit unlocks or a comma-separated list (`%s`) of unlocked recruit names.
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

# art bible pass (story 014)

- `stationery.ink`, `bone`, `brass`, `crimson`, `plate_alpha`: UI colours and card opacity (art bible section 4).
- `stationery.border_px`, `select_px`, `corner_ratio`: card border, thicker Brass selection border, corner radius as a fraction of height (3, 6, 0.07).
- `stationery.rule_px`, `rule_inset_px`: the two flat Brass rules on chord ribbons.
- `stationery.display_font`, `display_axes`: bundled variable serif (licence `assets/fonts/OFL.txt`) and its OpenType axis values (`wdth` 70 condensed, `wght` 700 bold), for text of 28 px or more only.
- `stationery.hp_ribbon`: hero HP ribbon width, height, end notch and fill inset.
- `world.step`, `sky`: the sky step before any Crescendo tier (0-6 = K0-K6; 0, so a run starts at K0) and the zenith/horizon pairs. The Arrangement screen's held backdrop follows the same Crescendo sky.
- `world.horizon_y`: y where the sky gradient reaches the horizon colour.
- `world.far_luma_drop`, `mid_luma_drop`, `layer_floor_luma`: layer luma below the horizon (percent) and the floor.
- `world.road_colour`, `road_luma`, `road_mark_luma`, `road_y`: road hue, value and top.
- `world.wall_y`, `wall_h`, `mid_spacing_px`: mid wall and the prop spacing; one prop passes per bar.
- `world.line_clearing`: mid wall and props behind the line. `half_width_px` kept clear either side of the outer columns (118, enough to cover a back musician), `fade_px` distance over which they fade outside that (60), `alpha` their opacity inside it (0, so nothing overlaps).
- `world.far_scroll`, `road_scroll`: far and road speed relative to the mid layer.
- `world.held_saturation`: sky saturation kept on the Arrangement screen (0.5).
- `world.pulse`: horizon lift and its cap (luma points), length in beats, scale bump normally and with reduced pulse.
- `figures.act_beats`: length of the act pose.
- `figures.separator_px`, `separator_colour`: width and colour (Ash Mauve) of the rim round a front musician that has a hero behind it (3, 6B5A70).
- `figures.strut`: leg swing and head and instrument tilt (degrees), body lift (design units, figure = 100).
- `figures.heroes.<id>.height`: pixel height at 720p. `act.<part>`: x, y (design units) and degrees of that part at the peak of the act pose.

# animal silhouette style test (story 017)

- `style.test.line`: hero ids per column of the style test scene (`src/ui/style_test.tscn`); empty text leaves a column empty.
- `style.body`, `line`: silhouette black and the colour of its faint inner lines.
- `style.rim`, `rim_px`: warm rim colour and width in pixels (drawn as a wider polygon).
- `style.eye`, `eye_halo_px`, `eye_halo_alpha`: eye colour, glow width and glow opacity.
- `style.instrument_core`: pale centre of lit instruments (drum head, bow).
- `style.glow_px`, `glow_alpha`, `glow_flash_alpha`: instrument glow width and opacity at rest and at a chord flash.
- `style.squash`: strut squash and stretch (fraction of height); `act_deg`: arm swing at the act pose.
- `style.heroes.<id>.height`: pixel height of 100 design units of each animal at 720p; the drawn figure is this times its top (hare 120, fox 116, tortoise 112, frog 104, bear 128, heron 140, elephant 140; all draw 96-140 px tall).
- `style.enemy.*`: enemy kind, position (`x`, `foot_y`), size, body, cold rim and width, outer glow (colour, width, opacity) and eye colour and glow.
- `style.backdrop.steps`: the sky's K0-K5 ramp, each step's zenith, middle and horizon colours, coolest (violet-blue) first, each visibly warmer than the last; K3-K5 are the original indigo-to-burnt-orange anchors and K5's horizon (F09A44) is the warmest, leaving K6 for the Mourning King. The Crescendo's sky step blends between neighbours (story 011). `mid_y`, `horizon_y`: where the middle and horizon colours sit. The sun, hills and ground stay fixed.
- `style.backdrop.sun`: low sun position, radius, colour and glow rings (count, spacing, opacity).
- `style.backdrop.hills`: three hazy hill layers (base height, wave height and length, phase, colour); `landmarks`: towers, arches and banners on a layer (position, size); `ridge_step_px`: hill outline spacing.
- `style.backdrop.ground_y`, `ground_colour`: dark ground. `grain`: paper grain tile size, opacity, seed.
- `style.ribbon.*`: cream chord ribbon colours, border, tail width and drop, notch, lettering size, glyph size and glyph keyline.
- `style.line_y`, `figure_height` (try 2): ground line and note-clearance height of the animal look's line (590, 152); `line_view.ground_y` and `figure_height` stay for the old look.
- `style.eye_glow`: warm colour of the soft glow round each eye (the dot itself is `style.eye`). `style.enemy.mouth`: glowing zigzag mouth colour. `style.enemy.id` is now `howler`, the style test's own outline.
- `style.enabled`: true draws the March, fights and Camp figures, enemies and backdrop in the animal silhouette look; false keeps the old look (story 017).
- `style.camp_scale`: animal height on the Camp (reorder) screen as a fraction of `style.heroes.<id>.height` (0.92), so the notes clear the tallest.
- `style.march.*`: ground marks that scroll under the band over the still twilight backdrop: top y, width, height, spacing and colour.
- `style.fallen.*`: the silent rest look of a fallen musician: ash body, cold grey rim, inner line colour, shut-eye lid colour and minimum half height in px, unlit note fill, backward slump in degrees and height squash (`sink`).
- `style.fight.first_x`, `gap_px`: x of the first enemy and gap between enemies in the animal look (`enemy_view.first_x`/`gap_px` stay for the old look).
- `style.enemies.<id>.width`, `height`, `lift`: drawn size of each enemy kind in the animal look and how far it hovers above the ground (the Wisp floats).
- `style.enemy.hurt_flash`: body colour at the moment of a hit; `tell_halo_alpha`: eye and mouth glow opacity during the attack tell. `style.enemy.id` (style test) is now `brute`.
- `stationery.card_border`, `hp_border`: border of a resting card and of an HP ribbon (both Ink in the old look).
- `style.hud.*` (story 017 Part B): laid over `stationery` when `style.enabled`, so every plate, button, meter frame and HP ribbon on the March, fights and Camp takes the animal look: dark plum plate (`ink` 1C1426, `plate_alpha` 0.94), warm rim (`card_border`, `hp_border` B8763A), bright warm hover/selection (`brass` F0A050, the figures' rim colour), cream text and HP fill (`bone` F4EAD0, the chord ribbon's cream) and a warm red enemy HP fill (`crimson` E2603E).
- `style.columns.*`: the fight/March line in the animal look, laid over `line_view`: columns at 190 + 190 px each, the back row 95 px to the rear (so front and back alternate every 95 px), 40 px higher and drawn at `back_scale` 0.88 of its height; `hp_gap` 5 px from feet to HP ribbon (clear of the baton's Chords card at y 599).
- `style.camp.*`: laid over `reorder` in the animal look: back row 100 px to the rear (swap targets stay 100 px wide and tile), stage face and lip in twilight plum; the chord list plate starts at y 586 and is 128 px tall (was 596 and 118), so a header and three chords fit with room under the last line.
- `style.line_y` is 582 (was 590) so the HP ribbons under the figures clear the Chords card; `style.fight.first_x` is 930 (was 900) and `gap_px` 16 (was 24) so the front right musician's instrument clears the first enemy and the Brute-and-two-Wisps fight still ends on screen (last Wisp's right edge 1250).
- `style.heroes.cantor.height` is 132: the frog is now wide and flat (top at 75 design units), drawing 99 px tall.
- `style.backdrop.hills[].scroll`: parallax speed of each hill layer and its landmarks as a fraction of the March scroll (far 0.08, middle 0.18, near 0.34); sky, sun, ground and grain stay still. `tile_px`: width after which the hills repeat (their waves are rounded to whole cycles of it).
