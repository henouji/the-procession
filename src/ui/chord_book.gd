class_name ChordBook
extends CanvasLayer
## The persistent Chord Book: discovered chords and unlocked recruit options.
## Implements design/gdd/chord-book.md (story-012-chord-book-built-out).
## Display only: it reads a [ChordRecord] and changes no game state.
##
## It covers the camp screen and takes every press while open. Close it with the Close
## button (mouse, touch, or accept while it is focused), Escape or gamepad B.
## Layer 6 keeps it above the reorder screen and below the Crescendo meter.
##
## Usage:
## [codeblock]
## var book: ChordBook = preload("res://src/ui/chord_book.tscn").instantiate()
## add_child(book)
## book.closed.connect(reorder.focus_chord_book_button)
## book.open(run.chord_record)
## [/codeblock]

## The book was closed by the player.
signal closed

const CONFIG_PATH: String = "res://data/config.json"

var _cfg: Dictionary = {}
var _text: Dictionary = {}
var _pairs: Array[HarmonyPair] = []
var _locked_heroes: Dictionary = {}
var _grid: GridContainer
var _close_button: Button
var _unlocks_label: Label


func _init() -> void:
	layer = 6
	visible = false


func _ready() -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "ChordBook: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["chord_book"]
	_text = _cfg["text"]
	_locked_heroes = data["reward"].get("locked_pool", {})
	# The same list HarmonyTable loads, so a chord added there appears here.
	for path: String in data["harmony"]["pairs"]:
		_pairs.append(load(path) as HarmonyPair)

	var fill := ColorRect.new()
	fill.color = Color(_cfg["fill"])
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fill)
	var header := ColorRect.new()
	header.color = Color(Color(_cfg["plate"]), float(_cfg["plate_alpha"]))
	header.set_anchors_preset(Control.PRESET_TOP_WIDE)
	header.offset_bottom = float(_cfg["header_h"])
	fill.add_child(header)
	var title: Label = _label(_text["title"], int(_cfg["title_size"]))
	title.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(title)

	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.offset_top = float(_cfg["header_h"])
	fill.add_child(centre)
	_grid = GridContainer.new()
	_grid.columns = int(_cfg["columns"])
	_grid.add_theme_constant_override("h_separation", int(_cfg["entry_gap_px"]))
	_grid.add_theme_constant_override("v_separation", int(_cfg["entry_gap_px"]))
	centre.add_child(_grid)

	_unlocks_label = _label(_text["unlocks_none"], int(_cfg["unlock_summary_size"]))
	_unlocks_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_unlocks_label.offset_top = -64.0
	_unlocks_label.offset_bottom = -16.0
	_unlocks_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fill.add_child(_unlocks_label)

	# Where the camp's Chord Book button is, so a double tap cannot reach Continue.
	_close_button = Button.new()
	_close_button.text = _text["close"]
	_close_button.position = Vector2(float(_cfg["button_x"]), float(_cfg["button_y"]))
	_close_button.size = Vector2(float(_cfg["button_w"]), float(_cfg["button_h"]))
	_close_button.add_theme_font_size_override("font_size", int(_cfg["button_font_size"]))
	_close_button.pressed.connect(close)
	fill.add_child(_close_button)


## Shows the book with persistent discoveries from [param record].
## Example: [code]book.open(run.chord_record)[/code]
func open(record: ChordRecord) -> void:
	for entry in _grid.get_children():
		_grid.remove_child(entry)
		entry.queue_free()
	for pair in _pairs:
		_grid.add_child(_make_entry(pair, record.is_discovered(pair)))
	var names: PackedStringArray = PackedStringArray()
	for hero_id in record.unlocked_hero_ids():
		if not _locked_heroes.has(hero_id):
			push_error("ChordBook: unlocked hero %s is missing from locked_pool" % hero_id)
			continue
		var hero: HeroDef = load(_locked_heroes[hero_id]) as HeroDef
		if hero == null:
			push_error("ChordBook: could not load unlocked hero %s" % hero_id)
			continue
		names.append(hero.display_name)
	if names.is_empty():
		_unlocks_label.text = _text["unlocks_none"]
	else:
		_unlocks_label.text = _text["unlocks"] % ", ".join(names)
	visible = true
	_close_button.grab_focus()


## Hides the book and emits [signal closed]. Example: [code]book.close()[/code]
func close() -> void:
	visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var joy := event as InputEventJoypadButton
	if event.is_action_pressed(&"ui_cancel") \
			or (joy != null and joy.pressed and joy.button_index == JOY_BUTTON_B):
		get_viewport().set_input_as_handled()
		close()


## One chord's plate. An undiscovered one is faded and holds no text at all.
func _make_entry(pair: HarmonyPair, discovered: bool) -> PanelContainer:
	var entry := PanelContainer.new()
	entry.custom_minimum_size = Vector2(float(_cfg["entry_w"]), float(_cfg["entry_h"]))
	var box := StyleBoxFlat.new()
	box.bg_color = Color(Color(_cfg["plate"]),
			float(_cfg["plate_alpha" if discovered else "blank_alpha"]))
	box.border_color = Color(_cfg["plate"])
	box.set_border_width_all(int(_cfg["border_px"]))
	box.set_corner_radius_all(int(_cfg["corner_radius_px"]))
	entry.add_theme_stylebox_override("panel", box)
	if discovered:
		var lines := VBoxContainer.new()
		lines.alignment = BoxContainer.ALIGNMENT_CENTER
		lines.add_theme_constant_override("separation", int(_cfg["line_gap_px"]))
		entry.add_child(lines)
		var first := load(HarmonyTable.HERO_PATH % pair.hero_a) as HeroDef
		var second := load(HarmonyTable.HERO_PATH % pair.hero_b) as HeroDef
		lines.add_child(_label(pair.display_name, int(_cfg["name_size"])))
		lines.add_child(_label(_text["pair_line"] % [first.display_name, second.display_name],
				int(_cfg["pair_size"])))
	return entry


func _label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(_cfg["text_colour"]))
	return label
