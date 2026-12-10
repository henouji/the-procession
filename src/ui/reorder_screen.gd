class_name ReorderScreen
extends CanvasLayer
## The camp reorder (Arrangement) screen: a raised stage under a held sky with a
## closer camera, the 4 columns with their ground musicians and stacked heroes,
## unlit glyph previews, faint chord bands between harmonizing neighbours, the
## chords the CURRENT order would fire (named, live), a Continue button and the
## "Reduce screen pulse" toggle (story 014). Implements design/game-brief.md Features item 6 and Controls
## (story-005-reorder): swap by dragging one musician onto another slot, or by
## tapping two slots (tap the same one again to deselect). Touch works through
## Godot's default touch-to-mouse emulation. A stacked hero is placed behind a
## musician by moving it to that column's stacked slot: it stands a little higher
## and to the rear (left), with its name card and HP above its glyph (story 016).
## Display only: every change goes through [method Line.swap_slots]; leaving the
## camp is requested through [signal continue_requested], the Chord Book (story
## 010) through [signal chord_book_requested] and the pulse setting through
## [signal reduce_pulse_changed].
##
## Usage:
## [codeblock]
## var screen: ReorderScreen = preload("res://src/ui/reorder_screen.tscn").instantiate()
## add_child(screen)
## screen.continue_requested.connect(run.leave_camp)
## screen.bind(run.line, run.table)   # again whenever a new run starts
## screen.open()                       # on the CAMP stage; close() otherwise
## [/codeblock]

## The player pressed Continue.
signal continue_requested
## The player pressed the Chord Book button.
signal chord_book_requested
## The player switched "Reduce screen pulse"; [param reduced] is the new setting.
signal reduce_pulse_changed(reduced: bool)
## The player picked up (pressed) the musician in [param column] (story 018 UI sound).
signal musician_lifted(column: int)
## The line swapped two slots: the moved musician came from [param from_column]
## and landed in [param to_column] (story 018 UI sound).
signal musicians_swapped(from_column: int, to_column: int)

const CONFIG_PATH: String = "res://data/config.json"

## The held backdrop's sky step; set it from [signal Crescendo.sky_moved] so the
## Arrangement screen shows the run's current sky (story-011-crescendo-built-out).
var sky_step: float = 0.0:
	set(value):
		sky_step = value
		if _world != null:
			_world.sky_step = value

var _world: WorldView
var _line: Line
var _table: HarmonyTable
var _cfg: Dictionary = {}
var _text: Dictionary = {}
var _camp_text: Dictionary = {}
var _figures: Dictionary = {}
var _look: Dictionary = {}
var _animal: bool = false  # style.enabled: musicians drawn as animal silhouettes
var _harmony: Dictionary = {}
var _stationery: Dictionary = {}
var _display_font: Font
var _chords: Array[Dictionary] = []
var _board: Control
var _button: Button
var _book_button: Button
var _chord_lines: PackedStringArray = PackedStringArray()
## Slot index = column * 2 + (1 if stacked), as in LineView; -1 means none.
var _selected: int = -1
var _pressed: int = -1
var _hover: int = -1
var _press_pos: Vector2 = Vector2.ZERO
var _drag_pos: Vector2 = Vector2.ZERO
var _dragging: bool = false
var _deselect_on_click: bool = false


func _init() -> void:
	layer = 5
	visible = false


func _ready() -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "ReorderScreen: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["reorder"]
	_text = _cfg["text"]
	_camp_text = data["run"]["text"]
	_figures = data["figures"]
	_look = data["style"]
	_animal = bool(_look["enabled"])
	if _animal:  # twilight stage colours, a wider back-row offset
		_cfg = _cfg.duplicate()
		_cfg.merge(_look["camp"], true)
	_harmony = data["harmony"]
	_stationery = Stationery.section(data)
	_display_font = Stationery.display_font(_stationery)
	# The held backdrop, seen by a closer camera that keeps the road's top in place.
	var world := WorldView.new(true)
	_world = world
	var zoom: float = float(_cfg["camera_zoom"])
	var anchor := Vector2(WorldView.SCREEN.x * 0.5, float(data["world"]["road_y"]))
	world.scale = Vector2(zoom, zoom)
	world.position = anchor * (1.0 - zoom)
	add_child(world)
	_board = Control.new()
	_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	_board.mouse_filter = Control.MOUSE_FILTER_STOP
	_board.draw.connect(_draw_board)
	_board.gui_input.connect(_on_board_input)
	add_child(_board)
	_button = Button.new()
	_button.text = _camp_text["camp_continue"]
	Stationery.style_button(_button, _stationery, float(_cfg["button_h"]),
			int(_cfg["button_font_size"]))
	_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	var margin: float = float(_cfg["margin_px"])
	_button.offset_left = -(float(_cfg["button_w"]) + margin)
	_button.offset_top = -(float(_cfg["button_h"]) + margin)
	_button.offset_right = -margin
	_button.offset_bottom = -margin
	_button.pressed.connect(func() -> void: continue_requested.emit())
	_board.add_child(_button)
	var book: Dictionary = data["chord_book"]
	_book_button = Button.new()
	_book_button.text = book["text"]["open"]
	Stationery.style_button(_book_button, _stationery, float(book["button_h"]),
			int(book["button_font_size"]))
	_book_button.position = Vector2(float(book["button_x"]), float(book["button_y"]))
	_book_button.size = Vector2(float(book["button_w"]), float(book["button_h"]))
	_book_button.pressed.connect(func() -> void: chord_book_requested.emit())
	_board.add_child(_book_button)
	var pulse_toggle := Button.new()
	pulse_toggle.toggle_mode = true
	pulse_toggle.text = _text["reduce_pulse"] % _text["off"]
	Stationery.style_button(pulse_toggle, _stationery, float(_cfg["toggle_h"]),
			int(_cfg["toggle_font_size"]))
	pulse_toggle.position = Vector2(float(_cfg["toggle_x"]), float(_cfg["toggle_y"]))
	pulse_toggle.size = Vector2(float(_cfg["toggle_w"]), float(_cfg["toggle_h"]))
	pulse_toggle.toggled.connect(func(on: bool) -> void:
		pulse_toggle.text = _text["reduce_pulse"] % _text["on" if on else "off"]
		reduce_pulse_changed.emit(on))
	_board.add_child(pulse_toggle)


## Shows [param line] and the chords of [param table] (the run's own objects; the
## screen never keeps its own copy). Example: [code]screen.bind(run.line, run.table)[/code]
func bind(line: Line, table: HarmonyTable) -> void:
	_line = line
	_table = table
	_reset_pointer()
	_selected = -1
	_refresh()


## Shows the screen with the current order. Example: [code]screen.open()[/code]
func open() -> void:
	_reset_pointer()
	_selected = -1
	_refresh()
	visible = true
	_button.grab_focus()


## Returns keyboard and gamepad focus to the Chord Book button, for when the book
## closes. Example: [code]screen.focus_chord_book_button()[/code]
func focus_chord_book_button() -> void:
	_book_button.grab_focus()


## Hides the screen. Example: [code]screen.close()[/code]
func close() -> void:
	visible = false
	_reset_pointer()


func _reset_pointer() -> void:
	_pressed = -1
	_hover = -1
	_dragging = false
	_deselect_on_click = false


## Rebuilds the chord bands and text from the line's current order and redraws.
func _refresh() -> void:
	_chord_lines = PackedStringArray()
	_chords.clear()
	if _line != null and _table != null:
		_chords = _table.preview_chords()
		for chord: Dictionary in _chords:
			var first: HeroDef = _hero_at(_slot(chord["first_column"], chord["first_stacked"]))
			var second: HeroDef = _hero_at(_slot(chord["second_column"], chord["second_stacked"]))
			var pair: HarmonyPair = chord["pair"]
			_chord_lines.append(_text["chord_line"] % [pair.display_name,
					first.display_name, second.display_name])
		if _chord_lines.is_empty():
			_chord_lines.append(_text["no_chords"])
	if _board != null:
		_board.queue_redraw()


# --- slots and geometry ------------------------------------------------------

func _slot(column: int, stacked: bool) -> int:
	return column * 2 + (1 if stacked else 0)


func _hero_at(slot: int) -> HeroDef:
	return _line.get_stacked(slot >> 1) if slot % 2 == 1 else _line.get_ground(slot >> 1)


func _hp_at(slot: int) -> int:
	return _line.get_stacked_hp(slot >> 1) if slot % 2 == 1 else _line.get_ground_hp(slot >> 1)


func _foot(slot: int) -> Vector2:
	var x: float = float(_cfg["first_column_x"]) + (slot >> 1) * float(_cfg["column_spacing"])
	var y: float = float(_cfg["ground_y"])
	if slot % 2 == 1:
		x += float(_cfg["stacked_offset_x"])
		y -= float(_cfg["stacked_rise"])
	return Vector2(x, y)


func _note_pos(foot: Vector2) -> Vector2:
	return foot + Vector2(0.0, -float(_cfg["figure_height"]) - float(_cfg["note_size"]) * 1.7)


## The touch target of a slot. A column's two targets meet halfway between the two
## musicians' feet: the front one reaches down over its name card, the back one up
## over its own.
func _slot_rect(slot: int) -> Rect2:
	var foot: Vector2 = _foot(slot)
	var back: bool = slot % 2 == 1
	var width: float = float(_cfg["slot_w"])
	var split: float = foot.x + float(_cfg["stacked_offset_x"]) * (-0.5 if back else 0.5)
	var top: float = _note_pos(foot).y - float(_cfg["slot_top_pad"])
	var bottom: float = foot.y + float(_cfg["slot_bottom_pad"])
	if back:
		top -= float(_cfg["back_label_rise"])
		bottom = foot.y + float(_cfg["slot_top_pad"])
	return Rect2(split - width if back else split, top, width, bottom - top)


## Slot under [param pos], or -1.
func _slot_at(pos: Vector2) -> int:
	for slot in _line.column_count() * 2:
		if _slot_rect(slot).has_point(pos):
			return slot
	return -1


# --- input -------------------------------------------------------------------

func _on_board_input(event: InputEvent) -> void:
	if _line == null:
		return
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			_on_press(button.position)
		else:
			_on_release(button.position)
	elif event is InputEventMouseMotion:
		_on_motion((event as InputEventMouseMotion).position)


func _on_press(pos: Vector2) -> void:
	_reset_pointer()
	var hit: int = _slot_at(pos)
	if hit == -1:
		_selected = -1
	elif _selected != -1 and _selected != hit:
		_swap(_selected, hit)
		_selected = -1
	else:
		_deselect_on_click = _selected == hit
		if _hero_at(hit) != null:
			_pressed = hit
			_press_pos = pos
			if not _deselect_on_click:
				musician_lifted.emit(hit >> 1)
	_board.queue_redraw()


func _on_motion(pos: Vector2) -> void:
	if _pressed == -1:
		return
	if not _dragging and pos.distance_to(_press_pos) > float(_cfg["drag_threshold_px"]):
		_dragging = true
		_selected = -1
	if _dragging:
		_drag_pos = pos
		_hover = _slot_at(pos)
		_board.queue_redraw()


func _on_release(pos: Vector2) -> void:
	if _pressed == -1:
		return
	if _dragging:
		var target: int = _slot_at(pos)
		if target != -1 and target != _pressed:
			_swap(_pressed, target)
		_selected = -1
	elif _deselect_on_click:
		_selected = -1
	else:
		_selected = _pressed
	_reset_pointer()
	_board.queue_redraw()


## Asks the line to swap two slots, then refreshes the chord text.
func _swap(slot_a: int, slot_b: int) -> void:
	if _line.swap_slots(slot_a >> 1, slot_a % 2 == 1, slot_b >> 1, slot_b % 2 == 1):
		musicians_swapped.emit(slot_a >> 1, slot_b >> 1)
	_refresh()


# --- drawing -----------------------------------------------------------------

func _draw_board() -> void:
	if _line == null:
		return
	_draw_header()
	_draw_stage()
	for slot in _line.column_count() * 2:
		_draw_slot(slot)
	# Faint bands join the neighbours that would harmonize.
	for chord: Dictionary in _chords:
		var a: int = _slot(chord["first_column"], chord["first_stacked"])
		var b: int = _slot(chord["second_column"], chord["second_stacked"])
		LineView.draw_chord_band(_board, _note_pos(_foot(a)), _note_pos(_foot(b)),
				_hero_at(a).color, _hero_at(b).color, float(_cfg["band_alpha"]), _harmony)
	# The whole back row first, so every front musician is drawn over it.
	for stacked in [true, false]:
		for column in _line.column_count():
			var slot: int = _slot(column, stacked)
			var hero: HeroDef = _hero_at(slot)
			if hero == null:
				continue
			var lifted: bool = _dragging and slot == _pressed
			if _animal:
				# A rim already parts the two; the lifted one is drawn only under the pointer.
				if not lifted:
					_draw_figure(hero, _foot(slot), 1.0)
				continue
			if not stacked and not lifted and _line.get_stacked(column) != null:
				LineView.draw_separator(_board, hero.id, _figure_base(hero, _foot(slot)), 0.0,
						0.0, _figures)
			_draw_figure(hero, _foot(slot), 1.0 - float(_cfg["drag_alpha"]) if lifted else 1.0)
	# Labels after every figure, so no figure covers a name or HP.
	for slot in _line.column_count() * 2:
		if _hero_at(slot) != null:
			_draw_labels(slot, _hero_at(slot))
	if _dragging and _hero_at(_pressed) != null:
		_draw_figure(_hero_at(_pressed),
				_drag_pos + Vector2(0.0, float(_cfg["figure_height"]) * 0.5),
				float(_cfg["drag_alpha"]))
	_draw_chord_list()


## The title and hint on one card at the top.
func _draw_header() -> void:
	var font: Font = ThemeDB.fallback_font
	var hint_size: int = int(_cfg["hint_size"])
	var title_size: int = int(_cfg["title_size"])
	var width: float = font.get_string_size(_text["hint"], HORIZONTAL_ALIGNMENT_LEFT, -1,
			hint_size).x + float(_cfg["header_pad_px"]) * 2.0
	var card := Rect2((_board.size.x - width) * 0.5, float(_cfg["header_y"]), width,
			float(_cfg["header_h"]))
	_board.draw_style_box(Stationery.card(_stationery, card.size.y), card)
	var bone := Color(_stationery["bone"])
	_board.draw_string(_display_font, Vector2(card.position.x, float(_cfg["title_y"])),
			_camp_text["camp_title"], HORIZONTAL_ALIGNMENT_CENTER, width, title_size, bone)
	_board.draw_string(font, Vector2(card.position.x, float(_cfg["hint_y"])), _text["hint"],
			HORIZONTAL_ALIGNMENT_CENTER, width, hint_size, bone)


## The raised stage both rows stand on: a floor reaching from the back row's feet
## to just below the front row's, over a darker face.
func _draw_stage() -> void:
	var rise: float = float(_cfg["stacked_rise"])
	var top: float = float(_cfg["ground_y"]) - rise
	var x: float = float(_cfg["stage_x"])
	var width: float = float(_cfg["stage_w"])
	var overhang: float = float(_cfg["stage_overhang_px"])
	_board.draw_rect(Rect2(x, top, width, float(_cfg["chord_plate_y"]) - top),
			Color(_cfg["stage_face"]))
	_board.draw_rect(Rect2(x - overhang, top, width + overhang * 2.0,
			rise + float(_cfg["stage_lip_h"])), Color(_cfg["stage_lip"]))


func _draw_chord_list() -> void:
	var bone := Color(_stationery["bone"])
	var font: Font = ThemeDB.fallback_font
	var plate_y: float = float(_cfg["chord_plate_y"])
	var margin: float = float(_cfg["chord_plate_margin_px"])
	var card := Rect2(margin, plate_y, _board.size.x - margin * 2.0, float(_cfg["chord_plate_h"]))
	_board.draw_style_box(Stationery.card(_stationery, card.size.y), card)
	var chord_size: int = int(_cfg["chord_size"])
	var line_h: float = chord_size + float(_cfg["chord_line_gap_px"])
	var x: float = float(_cfg["chord_x"])
	var y: float = plate_y + line_h
	_board.draw_string(font, Vector2(x, y), _text["chords_header"],
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, chord_size,
			Color(_stationery["brass"]) if _animal else bone)
	# A bigger band makes more chords than one column holds: wrap into more columns.
	var rows: int = int(_cfg["chord_rows"])
	for i in _chord_lines.size():
		var offset := Vector2(floorf(float(i) / rows) * float(_cfg["chord_column_w"]),
				(i % rows + 1) * line_h)
		_board.draw_string(font, Vector2(x, y) + offset, _chord_lines[i],
				HORIZONTAL_ALIGNMENT_LEFT, -1.0, chord_size, bone)


## Slots are outlined in Ink; the selected one gets the thick Brass border.
func _draw_slot(slot: int) -> void:
	var rect: Rect2 = _slot_rect(slot)
	var outline := Color(_stationery["ink"])
	outline.a = float(_cfg["slot_outline_alpha"])
	if _dragging and slot == _hover and slot != _pressed:
		outline.a = float(_cfg["hover_alpha"])
	_draw_outline(rect, outline, int(_cfg["slot_outline_px"]))
	if _hero_at(slot) == null and slot % 2 == 0:
		var card: Rect2 = _label_rect(slot)
		_board.draw_style_box(Stationery.card(_stationery, card.size.y), card)
		_board.draw_string(ThemeDB.fallback_font,
				card.position + Vector2(0.0, float(_cfg["label_line_px"])), _text["rest"],
				HORIZONTAL_ALIGNMENT_CENTER, card.size.x, int(_cfg["name_size"]),
				Color(_stationery["bone"]))
	if slot == _selected:
		var edge: int = int(_cfg["select_px"])
		var keyline: int = int(_cfg["keyline_px"])
		_draw_outline(rect.grow(keyline), Color(_stationery["ink"]), edge + keyline * 2)
		_draw_outline(rect, Color(_stationery["brass"]), edge)


## A rounded border drawn as polygons (4.7 lines have no antialiasing feather).
func _draw_outline(rect: Rect2, colour: Color, width: int) -> void:
	var box: StyleBoxFlat = Stationery.bordered(_stationery, rect.size.x, colour, width)
	box.draw_center = false
	_board.draw_style_box(box, rect)


## A slot's name card: under the front musician's feet, above the back one's glyph.
func _label_rect(slot: int) -> Rect2:
	var rect: Rect2 = _slot_rect(slot)
	var foot: Vector2 = _foot(slot)
	var y: float = foot.y + float(_cfg["label_top_px"])
	if slot % 2 == 1:
		y = _note_pos(foot).y - float(_cfg["back_label_rise"])
	return Rect2(rect.position.x, y, rect.size.x, float(_cfg["label_h"]))


## The HP ribbon and the card with the name and HP numbers: ribbon then card under
## the front musician's feet, card then ribbon above the back musician's glyph.
func _draw_labels(slot: int, hero: HeroDef) -> void:
	var card: Rect2 = _label_rect(slot)
	var ribbon_y: float = card.end.y if slot % 2 == 1 else _foot(slot).y
	Stationery.draw_hp_ribbon(_board,
			Vector2(_foot(slot).x, ribbon_y + float(_cfg["hp_gap"])),
			float(_hp_at(slot)) / hero.max_hp, _stationery)
	_board.draw_style_box(Stationery.card(_stationery, card.size.y), card)
	var colour := Color(_stationery["bone"])
	var line_h: float = float(_cfg["label_line_px"])
	var font: Font = ThemeDB.fallback_font
	_board.draw_string(font, card.position + Vector2(0.0, line_h), hero.display_name,
			HORIZONTAL_ALIGNMENT_CENTER, card.size.x, int(_cfg["name_size"]), colour)
	_board.draw_string(font, card.position + Vector2(0.0, line_h * 2.0),
			_text["hp"] % [_hp_at(slot), hero.max_hp], HORIZONTAL_ALIGNMENT_CENTER,
			card.size.x, int(_cfg["hp_size"]), colour)


## Design units to screen for [param hero] standing at [param foot].
func _figure_base(hero: HeroDef, foot: Vector2) -> Transform2D:
	var scale_to_px: float = float(_figures["heroes"][hero.id]["height"]) \
			* float(_cfg["camera_zoom"]) / MournerShapes.DESIGN_HEIGHT
	if _animal:
		scale_to_px = float(_look["heroes"][hero.id]["height"]) * float(_look["camp_scale"]) \
				/ MournerShapes.DESIGN_HEIGHT
	return Transform2D(0.0, Vector2(scale_to_px, scale_to_px), 0.0, foot)


## Draws a musician's silhouette and unlit glyph preview with its feet at
## [param foot]; [param alpha] fades the whole figure (the glyph only, in the
## animal look).
func _draw_figure(hero: HeroDef, foot: Vector2, alpha: float) -> void:
	var body := Color(LineView.INK, alpha)
	if _animal:
		AnimalShapes.draw_hero(_board, hero.id, _figure_base(hero, foot), hero.color, 0.0, 0.0,
				0.0, _look)
	else:
		MournerShapes.draw_hero(_board, hero.id, _figure_base(hero, foot), body, 0.0, 0.0,
				_figures)
	_board.draw_set_transform_matrix(Transform2D.IDENTITY)
	var centre: Vector2 = _note_pos(foot)
	var radius: float = float(_cfg["note_size"])
	# Unlit: flat hue and Ink keyline, no white core and no halo.
	_board.draw_colored_polygon(NoteGlyph.grown(hero.shape, centre, radius,
			float(_cfg["keyline_px"])), body)
	_board.draw_colored_polygon(NoteGlyph.polygon(hero.shape, centre, radius),
			Color(hero.color, alpha))
