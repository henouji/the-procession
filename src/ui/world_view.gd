class_name WorldView
extends Node2D
## The backdrop: a runtime sky gradient at one configured step of the K0-K6 ramp,
## three flat parallax layers (far hills, mid wall with its props, road) and the
## downbeat pulse. Implements design/art/art-bible.md sections 3, 4 and 6
## (story-014-art-bible-pass). Every colour and size of the layout is in the
## [code]world[/code] section of data/config.json; the outlines are the constants
## below. Display only.
##
## While [member marching] the layers scroll (one mid prop per bar) and each
## downbeat lifts the horizon and bumps the frame. The mid wall and its props fade
## out behind the line's columns, so nothing on that layer overlaps the line. A [param held] view is the
## Arrangement tableau: half-saturation sky, no mid layer, nothing moves.
##
## With [code]style.enabled[/code] in data/config.json the view (marching or held)
## puts a [TwilightBackdrop] behind itself, following [member sky_step] and passing it
## the scroll so its hills slide at their parallax speeds, and draws only the
## scrolling ground marks ([code]style.march[/code]) and the baton's dim over it;
## scroll, march state and the downbeat pulse of the figures are unchanged.
##
## Usage:
## [codeblock]
## var world := WorldView.new()
## add_child(world)
## world.bind(Conductor)
## world.marching = true
## [/codeblock]

const CONFIG_PATH: String = "res://data/config.json"
const SCREEN: Vector2 = Vector2(1280.0, 720.0)

# Far layer, one period wide: long low hills (tops), then two mausoleums.
const FAR_RIDGE: Array[Vector2] = [Vector2(0, 292), Vector2(130, 270), Vector2(300, 284),
		Vector2(470, 304), Vector2(640, 280), Vector2(790, 266), Vector2(960, 290),
		Vector2(1110, 302), Vector2(1280, 292)]
const FAR_TOMBS: Array = [
	[Vector2(196, 290), Vector2(196, 250), Vector2(206, 238), Vector2(226, 230),
			Vector2(246, 238), Vector2(256, 250), Vector2(256, 290)],
	[Vector2(846, 290), Vector2(846, 258), Vector2(840, 258), Vector2(840, 248),
			Vector2(924, 248), Vector2(924, 258), Vector2(918, 258), Vector2(918, 290)],
]
# Mid props, drawn around x 0 with their base at y 0. None is shaped like a hat,
# veil or hood, and none has a spike.
const CYPRESS: Array = [
	[Vector2(-10, 0), Vector2(-20, -30), Vector2(-17, -64), Vector2(-8, -94), Vector2(-3, -102),
			Vector2(3, -102), Vector2(8, -94), Vector2(17, -64), Vector2(20, -30), Vector2(10, 0)],
]
const LAMP: Array = [
	[Vector2(-4, 0), Vector2(-4, -76), Vector2(4, -76), Vector2(4, 0)],
	[Vector2(-18, -62), Vector2(-18, -68), Vector2(18, -68), Vector2(18, -62)],
	[Vector2(-12, -76), Vector2(-14, -102), Vector2(-8, -108), Vector2(8, -108),
			Vector2(14, -102), Vector2(12, -76)],
]
## The unlit glass: the second tone of the lamp.
const LAMP_PANE: Array[Vector2] = [Vector2(-7, -82), Vector2(-8, -100), Vector2(8, -100),
		Vector2(7, -82)]
const TOMB_ROOF: Array = [
	[Vector2(-40, 0), Vector2(-40, -36), Vector2(-48, -36), Vector2(-48, -46), Vector2(-36, -46),
			Vector2(-28, -60), Vector2(-14, -70), Vector2(0, -73), Vector2(14, -70),
			Vector2(28, -60), Vector2(36, -46), Vector2(48, -46), Vector2(48, -36),
			Vector2(40, -36), Vector2(40, 0)],
]
const ROAD_MARK_PERIOD: float = 160.0
const ROAD_MARK: Rect2 = Rect2(0.0, 40.0, 72.0, 8.0)  # y is below the road's top

## True on the march: layers scroll and the downbeat pulses.
var marching: bool = false:
	set(value):
		marching = value
		_since_downbeat = INF
		queue_redraw()
## The sky's place on the K0-K6 ramp; a fraction blends the two steps around it. Set
## it from [signal Crescendo.sky_moved]. It starts at [code]world.step[/code].
var sky_step: float = 0.0:
	set(value):
		sky_step = value
		if not _cfg.is_empty():
			_build_colours()
			queue_redraw()
			if _sky != null:
				_sky.sky_step = value
## The "Reduce screen pulse" setting: no horizon lift and a smaller scale bump.
var reduce_pulse: bool = false:
	set(value):
		reduce_pulse = value
		queue_redraw()

## Opacity of the Ink held over the backdrop (the baton's doubled bar). No layer
## is taken below the layer luma floor.
var dim: float = 0.0:
	set(value):
		if value != dim:
			dim = value
			queue_redraw()

var _held: bool = false
var _twilight: bool = false
var _sky: TwilightBackdrop
var _march: Dictionary = {}
var _cfg: Dictionary = {}
var _pulse_cfg: Dictionary = {}
var _beat: float = 0.5
var _bar_seconds: float = 2.0
var _since_downbeat: float = INF
var _scroll: float = 0.0  # pixels the mid layer has travelled
var _horizon: Color
var _horizon_luma: float = 0.0
var _far_colour: Color
var _mid_colour: Color
var _road_colour: Color
var _mark_colour: Color
var _sky_points: PackedVector2Array
var _sky_colours: PackedColorArray
var _far_ridge: PackedVector2Array
var _far_tombs: Array[PackedVector2Array] = []
var _mid_props: Array = []  # of Array[PackedVector2Array], one per prop kind
var _lamp_pane: PackedVector2Array
var _ink: Color
var _zenith: Color
var _clear: Vector2  # x range kept free of the mid layer, behind the line
var _fade_px: float = 1.0
var _clear_alpha: float = 0.0
var _prop_half_widths: PackedFloat32Array = PackedFloat32Array()
var _wall_quads: Array[PackedVector2Array] = []
var _wall_alphas: Array[PackedFloat32Array] = []
var _wall_colours := PackedColorArray([Color(), Color(), Color(), Color()])


## [param held] true makes the still Arrangement backdrop.
func _init(held: bool = false) -> void:
	_held = held


func _ready() -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "WorldView: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["world"]
	_pulse_cfg = _cfg["pulse"]
	_ink = Color(data["stationery"]["ink"])
	sky_step = float(_cfg["step"])  # builds the colours
	_build_shapes()
	_build_line_clearing(data["line_view"], int(data["conductor"]["beats_per_bar"]))
	_twilight = bool(data["style"]["enabled"])
	if _twilight:
		_march = data["style"]["march"]
		_sky = TwilightBackdrop.new()
		_sky.show_behind_parent = true
		_sky.sky_step = sky_step
		add_child(_sky)


## Follows [param conductor]'s downbeats and takes its bar length for scrolling.
## Example: [code]world.bind(Conductor)[/code]
func bind(conductor: Node) -> void:
	_beat = conductor.get_beat_length()
	_bar_seconds = _beat * conductor.beats_per_bar
	conductor.beat_hit.connect(func(_bar: int, _beat_index: int, is_downbeat: bool) -> void:
		if is_downbeat and marching:
			_since_downbeat = 0.0)


## The scale bump of the current downbeat, about the screen centre; identity at
## rest. Figure views draw through it so the whole frame breathes together.
func frame_transform() -> Transform2D:
	var bump: float = float(_pulse_cfg["reduced_scale" if reduce_pulse else "scale"])
	var scale_now: float = 1.0 + bump * _pulse_amount()
	return Transform2D(0.0, Vector2(scale_now, scale_now), 0.0, SCREEN * 0.5 * (1.0 - scale_now))


func _process(delta: float) -> void:
	if not marching:
		return
	_since_downbeat += delta
	_scroll += float(_cfg["mid_spacing_px"]) / _bar_seconds * delta
	if _sky != null:
		_sky.scroll = _scroll
	queue_redraw()


## 1 on the downbeat, falling to 0 over the pulse length.
func _pulse_amount() -> float:
	return 1.0 - clampf(_since_downbeat / (float(_pulse_cfg["beats"]) * _beat), 0.0, 1.0)


func _draw() -> void:
	var frame: Transform2D = frame_transform()
	if _twilight:
		_draw_march_marks(frame)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_rect(Rect2(Vector2.ZERO, SCREEN), Color(_ink, dim))
		return
	var horizon: Color = _horizon
	if not reduce_pulse:
		var lift: float = minf(float(_pulse_cfg["lift_luma"]),
				float(_pulse_cfg["cap_luma"]) - _horizon_luma)
		horizon = _with_luma(_horizon, _horizon_luma + lift * _pulse_amount())
	horizon = horizon.lerp(_ink, dim)
	var zenith: Color = _zenith.lerp(_ink, dim)
	_sky_colours[0] = zenith
	_sky_colours[1] = zenith
	_sky_colours[2] = horizon
	_sky_colours[3] = horizon
	var horizon_y: float = float(_cfg["horizon_y"])
	draw_set_transform_matrix(frame)
	draw_polygon(_sky_points, _sky_colours)
	draw_rect(Rect2(0.0, horizon_y, SCREEN.x, SCREEN.y - horizon_y), horizon)
	_draw_far(frame)
	if not _held:
		_draw_mid(frame)
	_draw_road(frame)


func _draw_far(frame: Transform2D) -> void:
	var period: float = FAR_RIDGE[-1].x
	var start: float = -fposmod(_scroll * float(_cfg["far_scroll"]), period)
	for tile in 2:
		draw_set_transform_matrix(frame * Transform2D(0.0, Vector2(start + tile * period, 0.0)))
		var colour: Color = _dimmed(_far_colour)
		draw_colored_polygon(_far_ridge, colour)
		for tomb in _far_tombs:
			draw_colored_polygon(tomb, colour)


## The low wall and its props, evenly spaced so one passes per bar. Both fade out
## behind the line's columns and return outside them.
func _draw_mid(frame: Transform2D) -> void:
	var wall_y: float = float(_cfg["wall_y"])
	draw_set_transform_matrix(frame)
	var mid: Color = _dimmed(_mid_colour)
	for quad in _wall_quads.size():
		for corner in 4:
			_wall_colours[corner] = Color(mid, _wall_alphas[quad][corner])
		draw_polygon(_wall_quads[quad], _wall_colours)
	var spacing: float = float(_cfg["mid_spacing_px"])
	var kinds: int = _mid_props.size()
	var first: int = floori(_scroll / spacing)
	for index in range(first, first + ceili(SCREEN.x / spacing) + 1):
		var x: float = (index + 0.5) * spacing - _scroll
		draw_set_transform_matrix(frame * Transform2D(0.0, Vector2(x, wall_y)))
		var kind: int = index % kinds
		var alpha: float = _prop_alpha(x, _prop_half_widths[kind])
		if alpha <= 0.0:
			continue
		for part: PackedVector2Array in _mid_props[kind]:
			draw_colored_polygon(part, Color(mid, alpha))
		if kind == 1:
			draw_colored_polygon(_lamp_pane, Color(_dimmed(_far_colour), alpha))


func _draw_road(frame: Transform2D) -> void:
	var road_y: float = float(_cfg["road_y"])
	draw_set_transform_matrix(frame)
	draw_rect(Rect2(0.0, road_y, SCREEN.x, SCREEN.y - road_y), _dimmed(_road_colour))
	var mark: Color = _dimmed(_mark_colour)
	var start: float = -fposmod(_scroll * float(_cfg["road_scroll"]), ROAD_MARK_PERIOD)
	for index in ceili(SCREEN.x / ROAD_MARK_PERIOD) + 1:
		draw_rect(Rect2(Vector2(start + index * ROAD_MARK_PERIOD, road_y + ROAD_MARK.position.y),
				ROAD_MARK.size), mark)


## Marks on the twilight ground that scroll at the road's speed, so the band is
## seen to march over the still backdrop.
func _draw_march_marks(frame: Transform2D) -> void:
	draw_set_transform_matrix(frame)
	var period: float = float(_march["mark_period_px"])
	var size := Vector2(float(_march["mark_w"]), float(_march["mark_h"]))
	var colour := Color(_march["mark_colour"])
	var start: float = -fposmod(_scroll * float(_cfg["road_scroll"]), period)
	for index in ceili(SCREEN.x / period) + 1:
		draw_rect(Rect2(Vector2(start + index * period, float(_march["mark_y"])), size), colour)


## Sky from [member sky_step]; each layer takes the horizon's hue at a lower
## luma, never under the floor.
func _build_colours() -> void:
	var sky: Array = _cfg["sky"]
	var step: float = clampf(sky_step, 0.0, sky.size() - 1)
	var low: int = floori(step)
	var high: int = mini(low + 1, sky.size() - 1)
	_zenith = Color(sky[low][0]).lerp(Color(sky[high][0]), step - low)
	_horizon = Color(sky[low][1]).lerp(Color(sky[high][1]), step - low)
	if _held:
		var keep: float = float(_cfg["held_saturation"])
		_zenith.s *= keep
		_horizon.s *= keep
	_horizon_luma = _horizon.get_luminance() * 100.0
	var floor_luma: float = float(_cfg["layer_floor_luma"])
	_far_colour = _with_luma(_horizon,
			maxf(floor_luma, _horizon_luma - float(_cfg["far_luma_drop"])))
	_mid_colour = _with_luma(_horizon,
			maxf(floor_luma, _horizon_luma - float(_cfg["mid_luma_drop"])))
	var road := Color(_cfg["road_colour"])
	_road_colour = _with_luma(road, float(_cfg["road_luma"]))
	_mark_colour = _with_luma(road, float(_cfg["road_mark_luma"]))
	var horizon_y: float = float(_cfg["horizon_y"])
	_sky_points = PackedVector2Array([Vector2.ZERO, Vector2(SCREEN.x, 0.0),
			Vector2(SCREEN.x, horizon_y), Vector2(0.0, horizon_y)])
	_sky_colours = PackedColorArray([_zenith, _zenith, _horizon, _horizon])


func _build_shapes() -> void:
	var road_y: float = float(_cfg["road_y"])
	_far_ridge = PackedVector2Array(FAR_RIDGE)
	_far_ridge.append(Vector2(FAR_RIDGE[-1].x, road_y))
	_far_ridge.append(Vector2(0.0, road_y))
	for tomb: Array in FAR_TOMBS:
		_far_tombs.append(PackedVector2Array(tomb))
	for kind: Array in [CYPRESS, LAMP, TOMB_ROOF]:
		var parts: Array[PackedVector2Array] = []
		for part: Array in kind:
			parts.append(PackedVector2Array(part))
		_mid_props.append(parts)
	_lamp_pane = PackedVector2Array(LAMP_PANE)


## The clear zone spans the line's columns, widened to cover figures and glyphs.
## The wall is cut into five quads: shown, fading out, clear, fading in, shown.
func _build_line_clearing(line_view: Dictionary, columns: int) -> void:
	var clearing: Dictionary = _cfg["line_clearing"]
	var first: float = float(line_view["first_column_x"])
	var half: float = float(clearing["half_width_px"])
	_clear = Vector2(first - half,
			first + (columns - 1) * float(line_view["column_spacing"]) + half)
	_fade_px = float(clearing["fade_px"])
	_clear_alpha = float(clearing["alpha"])
	for kind: Array in _mid_props:
		var half_width: float = 0.0
		for part: PackedVector2Array in kind:
			for point in part:
				half_width = maxf(half_width, absf(point.x))
		_prop_half_widths.append(half_width)
	var top: float = float(_cfg["wall_y"])
	var bottom: float = top + float(_cfg["wall_h"])
	var xs: Array[float] = [0.0, _clear.x - _fade_px, _clear.x, _clear.y, _clear.y + _fade_px,
			SCREEN.x]
	var alphas: Array[float] = [1.0, 1.0, _clear_alpha, _clear_alpha, 1.0, 1.0]
	for i in xs.size() - 1:
		_wall_quads.append(PackedVector2Array([Vector2(xs[i], top), Vector2(xs[i + 1], top),
				Vector2(xs[i + 1], bottom), Vector2(xs[i], bottom)]))
		_wall_alphas.append(PackedFloat32Array([alphas[i], alphas[i + 1], alphas[i + 1],
				alphas[i]]))


## A prop's opacity: the clear-zone value while any of it is inside the zone,
## rising to 1 over the fade distance outside it.
func _prop_alpha(x: float, half_width: float) -> float:
	var away: float = maxf(_clear.x - (x + half_width), (x - half_width) - _clear.y)
	return lerpf(_clear_alpha, 1.0, clampf(away / _fade_px, 0.0, 1.0))


## A layer colour under the held Ink, never below the layer luma floor.
func _dimmed(colour: Color) -> Color:
	var held: Color = colour.lerp(_ink, dim)
	var floor_luma: float = float(_cfg["layer_floor_luma"])
	return held if held.get_luminance() * 100.0 >= floor_luma else _with_luma(held, floor_luma)


## [param colour] scaled to a Rec.709 luma of [param luma] percent, hue kept.
func _with_luma(colour: Color, luma: float) -> Color:
	var factor: float = luma / 100.0 / colour.get_luminance()
	return Color(colour.r * factor, colour.g * factor, colour.b * factor)
