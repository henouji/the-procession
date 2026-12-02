class_name LineView
extends Node2D
## Draws the line's musicians with their HP ribbons and the chord feedback: the
## light band joining the two musicians of a chord, the pair popup, and the shared
## flash and bob. Musicians strut one step per beat and strike their act pose when
## they play. Implements design/game-brief.md Features item 3 and
## design/art/art-bible.md (note = glyph shape per hero: white core + hue halo +
## black keyline). Reads the line and listens to the table; it never changes either.
##
## Usage:
## [codeblock]
## var view := LineView.new()
## view.world = world_view   # optional: pulse with the frame, still off the march
## add_child(view)
## view.bind(line, table, Conductor.get_beat_length())
## [/codeblock]

const INK: Color = Color("121014")
const NOTE_CORE: Color = Color("FFFDF5")
const HALO_ALPHA: float = 0.6

## The backdrop whose downbeat pulse and march state the figures follow; without
## one they always march and never pulse.
var world: WorldView

var _line: Line
var _beat: float = 0.5
var _view: Dictionary = {}
var _harmony: Dictionary = {}
var _figures: Dictionary = {}
var _stationery: Dictionary = {}
var _display_font: Font
var _flash: Dictionary = {}   # slot -> seconds since its chord fired
var _acting: Dictionary = {}  # slot -> seconds since it played
var _bands: Array[Dictionary] = []
var _popups: Array[ChordPopup] = []
var _march_beats: float = 0.0  # strut clock, in beats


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
	_figures = data["figures"]
	_stationery = data["stationery"]
	_display_font = Stationery.display_font(_stationery)
	line.musician_played.connect(_on_musician_played)
	table.chord_fired.connect(_on_chord_fired)


## Draws the chord band from [param a] to [param b]: Ink keyline, a blend of the
## two note hues and a near-white centre line, all at [param alpha].
## [param harmony] is the [code]harmony[/code] config section.
static func draw_chord_band(canvas: CanvasItem, a: Vector2, b: Vector2, ca: Color, cb: Color,
		alpha: float, harmony: Dictionary) -> void:
	var normal: Vector2 = (b - a).normalized().orthogonal()
	var half: float = float(harmony["band_width_px"]) * 0.5
	var keyline: float = half + float(harmony["band_keyline_px"])
	ca.a = alpha
	cb.a = alpha
	var ink := Color(INK, alpha)
	canvas.draw_polygon(PackedVector2Array([a + normal * keyline, b + normal * keyline,
			b - normal * keyline, a - normal * keyline]),
			PackedColorArray([ink, ink, ink, ink]))
	canvas.draw_polygon(PackedVector2Array([a + normal * half, b + normal * half,
			b - normal * half, a - normal * half]), PackedColorArray([ca, cb, cb, ca]))
	canvas.draw_line(a, b, Color(NOTE_CORE, alpha), float(harmony["band_core_px"]))


func _process(delta: float) -> void:
	_march_beats += delta / _beat
	for slot: int in _acting.keys():
		_acting[slot] += delta
		if _acting[slot] > _act_seconds():
			_acting.erase(slot)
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
	var frame: Transform2D = world.frame_transform() if world != null else Transform2D.IDENTITY
	for column in _line.column_count():
		for stacked in [false, true]:
			var hero: HeroDef = _hero_at(column, stacked)
			if hero != null:
				_draw_figure(hero, column, stacked, frame)
	draw_set_transform_matrix(frame)
	for band: Dictionary in _bands:
		_draw_band(band)
	for column in _line.column_count():
		for stacked in [false, true]:
			var hero: HeroDef = _hero_at(column, stacked)
			if hero != null:
				_draw_note(hero, column, stacked)
	# UI never pulses: the ribbons are drawn outside the frame's scale.
	draw_set_transform_matrix(Transform2D.IDENTITY)
	for column in _line.column_count():
		for stacked in [false, true]:
			var hero: HeroDef = _hero_at(column, stacked)
			if hero != null:
				_draw_hp(hero, column, stacked)


func _on_musician_played(column: int, _hero: HeroDef, is_stacked: bool) -> void:
	_acting[_slot(column, is_stacked)] = 0.0
	_march_beats = roundf(_march_beats)  # a foot lands on the beat


func _on_chord_fired(pair: HarmonyPair, first_column: int, first_stacked: bool,
		second_column: int, second_stacked: bool) -> void:
	var first: HeroDef = _hero_at(first_column, first_stacked)
	var second: HeroDef = _hero_at(second_column, second_stacked)
	_flash[_slot(first_column, first_stacked)] = 0.0
	_flash[_slot(second_column, second_stacked)] = 0.0
	_bands.append({"a": _slot(first_column, first_stacked),
			"b": _slot(second_column, second_stacked),
			"ca": first.color, "cb": second.color, "age": 0.0})
	var middle: Vector2 = (_note_pos(_slot(first_column, first_stacked))
			+ _note_pos(_slot(second_column, second_stacked))) * 0.5
	# Sit above the higher note so the ribbon clears the light band.
	middle.y = minf(_note_pos(_slot(first_column, first_stacked)).y,
			_note_pos(_slot(second_column, second_stacked)).y) \
			- float(_harmony["popup_above_px"])
	var popup := ChordPopup.new()
	popup.z_index = 1  # a ribbon is read over the other HUD cards
	add_child(popup)
	popup.show_chord(pair, first, second, middle, float(_harmony["popup_beats"]) * _beat,
			float(_harmony["popup_fade_beats"]) * _beat, float(_harmony["popup_rise_px"]),
			int(_harmony["popup_font_size"]), float(_harmony["popup_glyph_scale"]),
			_stationery, _display_font)
	# Ribbons are held a whole bar: stack a new one above any it would cover.
	while _popups.any(func(other: ChordPopup) -> bool:
			return other.is_held() and _covers(other, popup)):
		popup.position.y -= float(_harmony["popup_stack_gap_px"])
	popup.position.y = maxf(popup.position.y, float(_harmony["popup_min_y"]))
	_popups.append(popup)
	popup.tree_exiting.connect(func() -> void: _popups.erase(popup))


func _covers(a: ChordPopup, b: ChordPopup) -> bool:
	var apart: Vector2 = (a.position - b.position).abs()
	var reach: Vector2 = (a.ribbon_size + b.ribbon_size) * 0.5
	return apart.x < reach.x and apart.y < reach.y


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


## Notes share one height above the tallest hero, so same-row bands stay level.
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


## The act pose: quickly out when the musician plays, then back.
func _act_amount(slot: int) -> float:
	if not _acting.has(slot):
		return 0.0
	return sin(PI * sqrt(clampf(_acting[slot] / _act_seconds(), 0.0, 1.0)))


func _act_seconds() -> float:
	return float(_figures["act_beats"]) * _beat


func _flash_seconds() -> float:
	return float(_harmony["flash_beats"]) * _beat


func _bob_seconds() -> float:
	return float(_harmony["bob_beats"]) * _beat


func _band_hold() -> float:
	return float(_harmony["band_hold_beats"]) * _beat


func _band_fade() -> float:
	return float(_harmony["band_fade_beats"]) * _beat


func _draw_figure(hero: HeroDef, column: int, stacked: bool, frame: Transform2D) -> void:
	var slot: int = _slot(column, stacked)
	var scale_to_px: float = float(_figures["heroes"][hero.id]["height"]) \
			/ MournerShapes.DESIGN_HEIGHT
	var base: Transform2D = frame * Transform2D(0.0, Vector2(scale_to_px, scale_to_px), 0.0,
			_foot(slot))
	var marching: bool = world == null or world.marching
	MournerShapes.draw_hero(self, hero.id, base, INK.lerp(hero.color, _flash_amount(slot)),
			sin(PI * _march_beats) if marching else 0.0,
			_act_amount(slot) if marching else 0.0, _figures)


func _draw_hp(hero: HeroDef, column: int, stacked: bool) -> void:
	var hp: int = _line.get_stacked_hp(column) if stacked else _line.get_ground_hp(column)
	Stationery.draw_hp_ribbon(self,
			_foot(_slot(column, stacked)) + Vector2(0.0, float(_view["hp_gap"])),
			float(hp) / hero.max_hp, _stationery)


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
	draw_chord_band(self, _note_pos(band["a"]), _note_pos(band["b"]), band["ca"], band["cb"],
			alpha, _harmony)
