class_name LineView
extends Node2D
## Draws the line's musicians and the chord feedback: the light band joining the
## two musicians of a chord, the pair popup, and the shared flash and bob.
## Implements design/game-brief.md Features item 3 and design/art/art-bible.md
## (note = glyph shape per hero: white core + hue halo + black keyline).
## Reads the line and listens to the table; it never changes either.
##
## Usage:
## [codeblock]
## var view := LineView.new()
## add_child(view)
## view.bind(line, table, Conductor.get_beat_length())
## [/codeblock]

const INK: Color = Color("121014")
const NOTE_CORE: Color = Color("FFFDF5")
const HALO_ALPHA: float = 0.6

var _line: Line
var _beat: float = 0.5
var _view: Dictionary = {}
var _harmony: Dictionary = {}
var _flash: Dictionary = {}   # slot -> seconds since its chord fired
var _bands: Array[Dictionary] = []
var _popup_frame: int = -1
var _popups_this_frame: int = 0


## Starts drawing [param line] and reacting to [param table]'s chords.
## [param beat_length] is seconds per beat (Conductor.get_beat_length()).
func bind(line: Line, table: HarmonyTable, beat_length: float) -> void:
	_line = line
	_beat = beat_length
	var file: FileAccess = FileAccess.open("res://data/config.json", FileAccess.READ)
	assert(file != null, "LineView: missing config")
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_view = data["line_view"]
	_harmony = data["harmony"]
	table.chord_fired.connect(_on_chord_fired)


func _process(delta: float) -> void:
	for slot: int in _flash.keys():
		_flash[slot] += delta
		if _flash[slot] > maxf(_flash_seconds(), _bob_seconds()):
			_flash.erase(slot)
	for band: Dictionary in _bands:
		band["age"] += delta
	_bands = _bands.filter(func(b: Dictionary) -> bool:
		return b["age"] <= _band_hold() + _band_fade())
	queue_redraw()


func _draw() -> void:
	if _line == null:
		return
	for column in _line.column_count():
		for stacked in [false, true]:
			var hero: HeroDef = _hero_at(column, stacked)
			if hero != null:
				_draw_figure(hero, column, stacked)
	for band: Dictionary in _bands:
		_draw_band(band)
	for column in _line.column_count():
		for stacked in [false, true]:
			var hero: HeroDef = _hero_at(column, stacked)
			if hero != null:
				_draw_note(hero, column, stacked)


func _on_chord_fired(pair: HarmonyPair, first_column: int, first_stacked: bool,
		second_column: int, second_stacked: bool) -> void:
	var first: HeroDef = _hero_at(first_column, first_stacked)
	var second: HeroDef = _hero_at(second_column, second_stacked)
	_flash[_slot(first_column, first_stacked)] = 0.0
	_flash[_slot(second_column, second_stacked)] = 0.0
	_bands.append({"a": _slot(first_column, first_stacked),
			"b": _slot(second_column, second_stacked),
			"ca": first.color, "cb": second.color, "age": 0.0})
	# Chords on the same frame (same beat) stack their popups upward.
	var frame: int = Engine.get_process_frames()
	_popups_this_frame = _popups_this_frame + 1 if frame == _popup_frame else 0
	_popup_frame = frame
	var middle: Vector2 = (_note_pos(_slot(first_column, first_stacked))
			+ _note_pos(_slot(second_column, second_stacked))) * 0.5
	# Sit above the higher note so the plate clears the light band.
	middle.y = minf(_note_pos(_slot(first_column, first_stacked)).y,
			_note_pos(_slot(second_column, second_stacked)).y) \
			- float(_harmony["popup_above_px"]) \
			- _popups_this_frame * float(_harmony["popup_stack_gap_px"])
	var popup := ChordPopup.new()
	add_child(popup)
	popup.show_chord(pair, first, second, middle, float(_harmony["popup_beats"]) * _beat,
			float(_harmony["popup_fade_beats"]) * _beat, float(_harmony["popup_rise_px"]),
			int(_harmony["popup_font_size"]), float(_harmony["popup_glyph_scale"]))


func _hero_at(column: int, stacked: bool) -> HeroDef:
	return _line.get_stacked(column) if stacked else _line.get_ground(column)


func _slot(column: int, stacked: bool) -> int:
	return column * 2 + (1 if stacked else 0)


func _foot(slot: int) -> Vector2:
	var y: float = float(_view["ground_y"])
	if slot % 2 == 1:
		y -= float(_view["stacked_rise"])
	return Vector2(float(_view["first_column_x"]) + (slot / 2) * float(_view["column_spacing"]),
			y + _bob(slot))


func _note_pos(slot: int) -> Vector2:
	return _foot(slot) + Vector2(0.0,
			-float(_view["figure_height"]) - float(_view["note_size"]) * 1.8)


## Vertical offset: one smooth hop while the slot's chord is fresh.
func _bob(slot: int) -> float:
	if not _flash.has(slot):
		return 0.0
	var t: float = clampf(_flash[slot] / _bob_seconds(), 0.0, 1.0)
	return -sin(PI * t) * float(_harmony["bob_px"])


## 1 at the moment a chord fires, falling to 0 over the flash time.
func _flash_amount(slot: int) -> float:
	if not _flash.has(slot):
		return 0.0
	return 1.0 - clampf(_flash[slot] / _flash_seconds(), 0.0, 1.0)


func _flash_seconds() -> float:
	return float(_harmony["flash_beats"]) * _beat


func _bob_seconds() -> float:
	return float(_harmony["bob_beats"]) * _beat


func _band_hold() -> float:
	return float(_harmony["band_hold_beats"]) * _beat


func _band_fade() -> float:
	return float(_harmony["band_fade_beats"]) * _beat


func _draw_figure(hero: HeroDef, column: int, stacked: bool) -> void:
	var slot: int = _slot(column, stacked)
	var foot: Vector2 = _foot(slot)
	var w: float = float(_view["figure_width"])
	var h: float = float(_view["figure_height"])
	var colour: Color = INK.lerp(hero.color, _flash_amount(slot))
	draw_colored_polygon(PackedVector2Array([
			foot + Vector2(-w * 0.5, 0.0), foot + Vector2(w * 0.5, 0.0),
			foot + Vector2(w * 0.26, -h * 0.74), foot + Vector2(-w * 0.26, -h * 0.74)]), colour)
	draw_colored_polygon(PackedVector2Array([
			foot + Vector2(-w * 0.2, -h * 0.8), foot + Vector2(w * 0.2, -h * 0.8),
			foot + Vector2(w * 0.2, -h), foot + Vector2(-w * 0.2, -h)]), colour)
	draw_colored_polygon(PackedVector2Array([
			foot + Vector2(-w * 0.36, -h * 0.8), foot + Vector2(w * 0.36, -h * 0.8),
			foot + Vector2(w * 0.36, -h * 0.76), foot + Vector2(-w * 0.36, -h * 0.76)]), colour)


func _draw_note(hero: HeroDef, column: int, stacked: bool) -> void:
	var slot: int = _slot(column, stacked)
	var centre: Vector2 = _note_pos(slot)
	var radius: float = float(_view["note_size"])
	var flash: float = _flash_amount(slot)
	var halo: Color = hero.color
	halo.a = HALO_ALPHA + (1.0 - HALO_ALPHA) * flash
	draw_colored_polygon(NoteGlyph.grown(hero.shape, centre, radius,
			radius * (float(_view["note_halo_scale"]) * (1.0 + 0.5 * flash) - 1.0)), halo)
	draw_colored_polygon(NoteGlyph.grown(hero.shape, centre, radius,
			float(_view["keyline_px"])), INK)
	draw_colored_polygon(NoteGlyph.polygon(hero.shape, centre, radius), NOTE_CORE)


func _draw_band(band: Dictionary) -> void:
	var alpha: float = 1.0
	if band["age"] > _band_hold():
		alpha = 1.0 - (band["age"] - _band_hold()) / _band_fade()
	var a: Vector2 = _note_pos(band["a"])
	var b: Vector2 = _note_pos(band["b"])
	var normal: Vector2 = (b - a).normalized().orthogonal()
	var half: float = float(_harmony["band_width_px"]) * 0.5
	var keyline: float = half + float(_harmony["band_keyline_px"])
	var ca: Color = band["ca"]
	var cb: Color = band["cb"]
	ca.a = alpha
	cb.a = alpha
	var ink := Color(INK, alpha)
	draw_polygon(PackedVector2Array([a + normal * keyline, b + normal * keyline,
			b - normal * keyline, a - normal * keyline]),
			PackedColorArray([ink, ink, ink, ink]))
	draw_polygon(PackedVector2Array([a + normal * half, b + normal * half,
			b - normal * half, a - normal * half]), PackedColorArray([ca, cb, cb, ca]))
	draw_line(a, b, Color(NOTE_CORE, alpha), float(_harmony["band_core_px"]))
