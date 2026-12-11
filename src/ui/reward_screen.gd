class_name RewardScreen
extends CanvasLayer
## The chord hero offer shown in camp before reordering: one card per offered hero
## with its note glyph, name, action and the chords it makes with the band.
## Mourner Ink plates over the world, Bone text, Brass border for hover and focus
## (design/art/art-bible.md sections 4 and 7). Implements design/game-brief.md
## Features item 6 (story-006-chord-hero-reward). Tap or click a card to pick it.
## Display only: it asks for a pick through [signal pick_requested].
##
## Usage:
## [codeblock]
## var screen := RewardScreen.new()
## add_child(screen)
## screen.pick_requested.connect(func(index: int, _hero: HeroDef) -> void: run.pick_reward(index))
## screen.open(run)   # in the CAMP stage while run.reward.offer is not empty
## [/codeblock]

## The player chose the offered [param hero] at [param index].
signal pick_requested(index: int, hero: HeroDef)
## The pointer or the focus came onto the card offering [param hero] (story 018 UI sound).
signal card_hovered(hero: HeroDef)

const CONFIG_PATH: String = "res://data/config.json"
const NAVIGATION_ACTIONS: Array[StringName] = [&"ui_left", &"ui_right", &"ui_up", &"ui_down",
		&"ui_focus_next", &"ui_accept"]

var _cfg: Dictionary = {}
var _text: Dictionary = {}
var _root: Control
var _row: HBoxContainer
var _cards: Array[Button] = []
var _tween: Tween


func _init() -> void:
	layer = 6
	visible = false


func _ready() -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "RewardScreen: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["reward"]
	_text = _cfg["text"]
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(centre)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(_cfg["section_gap_px"]))
	centre.add_child(column)
	var header := PanelContainer.new()
	var header_box: StyleBoxFlat = _plate_box(Color.TRANSPARENT, 0)
	header_box.set_content_margin_all(float(_cfg["header_pad_px"]))
	header.add_theme_stylebox_override("panel", header_box)
	column.add_child(header)
	var titles := VBoxContainer.new()
	header.add_child(titles)
	var bone := Color(_cfg["text_colour"])
	titles.add_child(_label(_text["title"], int(_cfg["title_size"]), bone))
	titles.add_child(_label(_text["hint"], int(_cfg["hint_size"]), bone))
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", int(_cfg["card_gap_px"]))
	column.add_child(_row)


## Shows [param run]'s current offer. Example: [code]screen.open(run)[/code]
func open(run: RunState) -> void:
	_clear_cards()
	for i in run.reward.offer.size():
		var hero: HeroDef = run.reward.offer[i]
		var duplicate: bool = run.line.find_hero_column(hero.id) >= 0
		var card: Button = _make_card(hero,
				run.reward.chords_for(hero, run.line, run.table), duplicate)
		card.pressed.connect(func() -> void: pick_requested.emit(i, hero))
		card.mouse_entered.connect(func() -> void: card_hovered.emit(hero))
		card.focus_entered.connect(func() -> void: card_hovered.emit(hero))
		_row.add_child(card)
		_cards.append(card)
	visible = true
	_play_entrance()


## Hides the screen. Example: [code]screen.close()[/code]
func close() -> void:
	visible = false
	_clear_cards()


## No card is focused on opening, so none looks chosen already; the first key or
## gamepad press focuses one.
func _input(event: InputEvent) -> void:
	if not visible or _cards.is_empty():
		return
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused is Button and _cards.has(focused):
		return
	for action in NAVIGATION_ACTIONS:
		if event.is_action_pressed(action):
			_cards[0].grab_focus()
			get_viewport().set_input_as_handled()
			return


func _clear_cards() -> void:
	for card in _cards:
		_row.remove_child(card)
		card.queue_free()
	_cards.clear()


## Slides up and fades in; the cards take input from the first frame.
func _play_entrance() -> void:
	if _tween != null:
		_tween.kill()
	var seconds: float = float(_cfg["slide_seconds"])
	_root.position.y = float(_cfg["slide_px"])
	_root.modulate.a = 0.0
	_tween = create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_property(_root, "position:y", 0.0, seconds)
	_tween.tween_property(_root, "modulate:a", 1.0, seconds)


func _make_card(hero: HeroDef, chords: Array[Dictionary], duplicate: bool) -> Button:
	var card := Button.new()
	card.custom_minimum_size = Vector2(float(_cfg["card_w"]), float(_cfg["card_h"]))
	var resting := Color(_cfg["text_colour"])
	resting.a = float(_cfg["card_outline_alpha"])
	var brass := Color(_cfg["select_colour"])
	card.add_theme_stylebox_override("normal", _plate_box(resting, int(_cfg["card_outline_px"])))
	card.add_theme_stylebox_override("hover", _plate_box(brass, int(_cfg["hover_px"])))
	card.add_theme_stylebox_override("pressed", _plate_box(brass, int(_cfg["select_px"])))
	var focus: StyleBoxFlat = _plate_box(brass, int(_cfg["select_px"]))
	focus.draw_center = false  # drawn over the other states
	card.add_theme_stylebox_override("focus", focus)

	var content := VBoxContainer.new()
	content.set_anchors_preset(Control.PRESET_FULL_RECT)
	var pad: float = float(_cfg["card_pad_px"])
	content.offset_left = pad
	content.offset_top = pad
	content.offset_right = -pad
	content.offset_bottom = -pad
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", int(_cfg["line_gap_px"]))
	card.add_child(content)

	var bone := Color(_cfg["text_colour"])
	var body_size: int = int(_cfg["body_size"])
	content.add_child(_glyph(hero))
	content.add_child(_label(hero.display_name, int(_cfg["name_size"]), bone))
	if duplicate:
		content.add_child(_label(_fill(_text["duplicate_hint"], hero.max_hp),
				body_size, Color(_cfg["select_colour"])))
	var action_key: String = String(HeroDef.Action.find_key(hero.action)).to_lower()
	var action: Dictionary = _text["actions"][action_key]
	content.add_child(_label(_fill(action["name"], hero.power), int(_cfg["action_size"]), bone))
	content.add_child(_label(_fill(action["detail"], hero.power), body_size, bone))
	var divider := HSeparator.new()
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(divider)
	content.add_child(_label(_text["chords_header"], body_size, brass))
	if chords.is_empty():
		content.add_child(_label(_text["no_chords"], body_size, bone))
	for chord: Dictionary in chords:
		var pair: HarmonyPair = chord["pair"]
		var partner: HeroDef = chord["partner"]
		content.add_child(_label(_text["chord_line"] % [pair.display_name, hero.display_name,
				partner.display_name], int(_cfg["chord_size"]), bone))
		content.add_child(_label(_effect_text(pair), body_size, bone))
	return card


## The hero's note: hue halo, Ink keyline and white core in its glyph shape.
func _glyph(hero: HeroDef) -> Control:
	var radius: float = float(_cfg["glyph_size"])
	var reach: float = radius * float(_cfg["glyph_halo_scale"])
	var glyph := Control.new()
	glyph.custom_minimum_size = Vector2(reach, reach) * 2.0
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glyph.draw.connect(func() -> void:
		var centre: Vector2 = glyph.size * 0.5
		var halo: Color = hero.color
		halo.a = LineView.HALO_ALPHA
		glyph.draw_colored_polygon(NoteGlyph.grown(hero.shape, centre, radius, reach - radius), halo)
		glyph.draw_colored_polygon(NoteGlyph.grown(hero.shape, centre, radius,
				float(_cfg["keyline_px"])), LineView.INK)
		glyph.draw_colored_polygon(NoteGlyph.polygon(hero.shape, centre, radius), LineView.NOTE_CORE))
	return glyph


func _effect_text(pair: HarmonyPair) -> String:
	var words: Dictionary = _text["effects"]
	var parts: PackedStringArray = PackedStringArray()
	if pair.damage > 0:
		parts.append(_fill(words["damage_all" if pair.damage_to_all else "damage"], pair.damage))
	if pair.ward > 0:
		parts.append(_fill(words["ward"], pair.ward))
	if pair.heal_all > 0:
		parts.append(_fill(words["heal_all"], pair.heal_all))
	if pair.stall_beats > 0:
		parts.append(_fill(words["stall"], pair.stall_beats))
	return String(_text["effect_joiner"]).join(parts)


func _fill(template: String, amount: int) -> String:
	return template.replace("{n}", str(amount))


func _plate_box(border: Color, border_px: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	var plate := Color(_cfg["plate"])
	plate.a = float(_cfg["plate_alpha"])
	box.bg_color = plate
	box.border_color = border
	box.set_border_width_all(border_px)
	return box


func _label(text: String, font_size: int, colour: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	return label
