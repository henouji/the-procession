class_name ReorderScreen
extends CanvasLayer
## The camp reorder screen: the 4 columns with their ground musicians and stacked
## heroes, the chords the CURRENT order would fire (named, live), and a Continue
## button. Implements design/game-brief.md Features item 6 and Controls
## (story-005-reorder): swap by dragging one musician onto another slot, or by
## tapping two slots (tap the same one again to deselect). Touch works through
## Godot's default touch-to-mouse emulation. A stacked hero is placed above a
## musician by moving it to that column's stacked slot.
## Display only: every change goes through [method Line.swap_slots]; leaving the
## camp is requested through [signal continue_requested] and the Chord Book (story
## 010) through [signal chord_book_requested].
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

const CONFIG_PATH: String = "res://data/config.json"

var _line: Line
var _table: HarmonyTable
var _cfg: Dictionary = {}
var _text: Dictionary = {}
var _camp_text: Dictionary = {}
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
	_board = Control.new()
	_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	_board.mouse_filter = Control.MOUSE_FILTER_STOP
	_board.draw.connect(_draw_board)
	_board.gui_input.connect(_on_board_input)
	add_child(_board)
	_button = Button.new()
	_button.text = _camp_text["camp_continue"]
	_button.add_theme_font_size_override("font_size", int(_cfg["button_font_size"]))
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
	_book_button.add_theme_font_size_override("font_size", int(book["button_font_size"]))
	_book_button.position = Vector2(float(book["button_x"]), float(book["button_y"]))
	_book_button.size = Vector2(float(book["button_w"]), float(book["button_h"]))
	_book_button.pressed.connect(func() -> void: chord_book_requested.emit())
	_board.add_child(_book_button)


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


## Rebuilds the chord text from the line's current order and redraws.
func _refresh() -> void:
	_chord_lines = PackedStringArray()
	if _line != null and _table != null:
		for chord: Dictionary in _table.preview_chords():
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
	var y: float = float(_cfg["ground_y"])
	if slot % 2 == 1:
		y -= float(_cfg["stacked_rise"])
	return Vector2(float(_cfg["first_column_x"]) + (slot >> 1) * float(_cfg["column_spacing"]), y)


func _note_pos(foot: Vector2) -> Vector2:
	return foot + Vector2(0.0, -float(_cfg["figure_height"]) - float(_cfg["note_size"]) * 1.8)


func _slot_rect(slot: int) -> Rect2:
	var foot: Vector2 = _foot(slot)
	var top: float = _note_pos(foot).y - float(_cfg["slot_top_pad"])
	var width: float = float(_cfg["slot_w"])
	return Rect2(foot.x - width * 0.5, top, width, foot.y + float(_cfg["slot_bottom_pad"]) - top)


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
	_line.swap_slots(slot_a >> 1, slot_a % 2 == 1, slot_b >> 1, slot_b % 2 == 1)
	_refresh()


# --- drawing -----------------------------------------------------------------

func _draw_board() -> void:
	if _line == null:
		return
	var board_size: Vector2 = _board.size
	var plate := Color(_cfg["plate"])
	plate.a = float(_cfg["plate_alpha"])
	var bone := Color(_cfg["text_colour"])
	var font: Font = ThemeDB.fallback_font
	_board.draw_rect(Rect2(Vector2.ZERO, board_size), Color(_cfg["fill"]))
	# Title plate and text.
	var hint_size: int = int(_cfg["hint_size"])
	var title_size: int = int(_cfg["title_size"])
	_board.draw_rect(Rect2(0.0, 0.0, board_size.x, float(_cfg["hint_y"]) + hint_size * 0.6), plate)
	_board.draw_string(font, Vector2(0.0, float(_cfg["title_y"]) + title_size),
			_camp_text["camp_title"], HORIZONTAL_ALIGNMENT_CENTER, board_size.x, title_size, bone)
	_board.draw_string(font, Vector2(0.0, float(_cfg["hint_y"]) + hint_size * 0.3),
			_text["hint"], HORIZONTAL_ALIGNMENT_CENTER, board_size.x, hint_size, bone)
	# Slots, then musicians.
	for slot in _line.column_count() * 2:
		_draw_slot(slot)
	for slot in _line.column_count() * 2:
		var hero: HeroDef = _hero_at(slot)
		if hero == null:
			continue
		var lifted: bool = _dragging and slot == _pressed
		_draw_figure(hero, _foot(slot), 1.0 - float(_cfg["drag_alpha"]) if lifted else 1.0)
		_draw_labels(slot, hero)
	if _dragging and _hero_at(_pressed) != null:
		_draw_figure(_hero_at(_pressed),
				_drag_pos + Vector2(0.0, float(_cfg["figure_height"]) * 0.5),
				float(_cfg["drag_alpha"]))
	# Chord plate and list.
	var plate_y: float = float(_cfg["chord_plate_y"])
	_board.draw_rect(Rect2(0.0, plate_y, board_size.x, float(_cfg["chord_plate_h"])), plate)
	var chord_size: int = int(_cfg["chord_size"])
	var line_h: float = chord_size + float(_cfg["chord_line_gap_px"])
	var x: float = float(_cfg["chord_x"])
	var y: float = plate_y + line_h
	_board.draw_string(font, Vector2(x, y), _text["chords_header"],
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, chord_size, Color(_cfg["select_colour"]))
	# A bigger band makes more chords than one column holds: wrap into more columns.
	var rows: int = int(_cfg["chord_rows"])
	for i in _chord_lines.size():
		var offset := Vector2(floorf(float(i) / rows) * float(_cfg["chord_column_w"]),
				(i % rows + 1) * line_h)
		_board.draw_string(font, Vector2(x, y) + offset, _chord_lines[i],
				HORIZONTAL_ALIGNMENT_LEFT, -1.0, chord_size, bone)


func _draw_slot(slot: int) -> void:
	var rect: Rect2 = _slot_rect(slot)
	var outline := Color(_cfg["slot_outline"])
	outline.a = float(_cfg["slot_outline_alpha"])
	if _dragging and slot == _hover and slot != _pressed:
		outline.a = float(_cfg["hover_alpha"])
	_board.draw_rect(rect, outline, false, float(_cfg["slot_outline_px"]))
	if _hero_at(slot) == null and slot % 2 == 0:
		_board.draw_string(ThemeDB.fallback_font,
				Vector2(rect.position.x, _foot(slot).y - float(_cfg["figure_height"]) * 0.4),
				_text["rest"], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x,
				int(_cfg["name_size"]), Color(_cfg["label_colour"]))
	if slot == _selected:
		var edge: float = float(_cfg["select_px"])
		var keyline: float = float(_cfg["keyline_px"])
		_board.draw_rect(rect.grow(keyline), Color(_cfg["plate"]), false, edge + keyline * 2.0)
		_board.draw_rect(rect, Color(_cfg["select_colour"]), false, edge)


func _draw_labels(slot: int, hero: HeroDef) -> void:
	var foot: Vector2 = _foot(slot)
	var rect: Rect2 = _slot_rect(slot)
	var colour := Color(_cfg["label_colour"])
	var gap: float = float(_cfg["label_gap_px"])
	var font: Font = ThemeDB.fallback_font
	_board.draw_string(font, Vector2(rect.position.x, foot.y + gap), hero.display_name,
			HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, int(_cfg["name_size"]), colour)
	_board.draw_string(font, Vector2(rect.position.x, foot.y + gap * 2.0),
			_text["hp"] % [_hp_at(slot), hero.max_hp], HORIZONTAL_ALIGNMENT_CENTER,
			rect.size.x, int(_cfg["hp_size"]), colour)


## Draws a musician's silhouette and note with its feet at [param foot];
## [param alpha] fades the whole figure.
func _draw_figure(hero: HeroDef, foot: Vector2, alpha: float) -> void:
	var w: float = float(_cfg["figure_width"])
	var h: float = float(_cfg["figure_height"])
	var body := Color(LineView.INK, alpha)
	_board.draw_colored_polygon(PackedVector2Array([
			foot + Vector2(-w * 0.5, 0.0), foot + Vector2(w * 0.5, 0.0),
			foot + Vector2(w * 0.26, -h * 0.74), foot + Vector2(-w * 0.26, -h * 0.74)]), body)
	_board.draw_colored_polygon(PackedVector2Array([
			foot + Vector2(-w * 0.2, -h * 0.8), foot + Vector2(w * 0.2, -h * 0.8),
			foot + Vector2(w * 0.2, -h), foot + Vector2(-w * 0.2, -h)]), body)
	_board.draw_colored_polygon(PackedVector2Array([
			foot + Vector2(-w * 0.36, -h * 0.8), foot + Vector2(w * 0.36, -h * 0.8),
			foot + Vector2(w * 0.36, -h * 0.76), foot + Vector2(-w * 0.36, -h * 0.76)]), body)
	var centre: Vector2 = _note_pos(foot)
	var radius: float = float(_cfg["note_size"])
	var halo: Color = hero.color
	halo.a = LineView.HALO_ALPHA * alpha
	_board.draw_colored_polygon(NoteGlyph.grown(hero.shape, centre, radius,
			radius * (float(_cfg["note_halo_scale"]) - 1.0)), halo)
	_board.draw_colored_polygon(NoteGlyph.grown(hero.shape, centre, radius,
			float(_cfg["keyline_px"])), body)
	_board.draw_colored_polygon(NoteGlyph.polygon(hero.shape, centre, radius),
			Color(LineView.NOTE_CORE, alpha))
