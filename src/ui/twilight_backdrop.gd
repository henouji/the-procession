class_name TwilightBackdrop
extends Node2D
## The twilight backdrop of the animal silhouette look (story-017 style test): a
## sky from indigo to burnt orange at the step of [member sky_step], a low sun with a
## soft glow, three layers of hazy hills with distant towers, arches and banners
## between them, a dark ground and a light paper grain. Every layer is drawn once and
## cached by the engine; while marching, [member scroll] slides each hill layer (with
## its landmarks) at its own parallax speed by moving the layer's node, so it costs
## nothing per frame. Sky, sun, ground and grain stay still; the grain is one small
## tiled texture. Every colour and size is in the [code]style.backdrop[/code]
## section of data/config.json. The sky warms with the Crescendo (story-011): the
## owner sets [member sky_step]. Display only.
##
## Usage:
## [codeblock]
## add_child(TwilightBackdrop.new())
## [/codeblock]

const CONFIG_PATH: String = "res://data/config.json"
const SCREEN: Vector2 = Vector2(1280.0, 720.0)
const SUN_POINTS: int = 40
## Arch: how thick its legs and ring are, as a fraction of its width.
const ARCH_THICKNESS: float = 0.2
const TOWER_ROOF_H: float = 0.3  # roof height as a fraction of tower height
const BANNER_POLE_W: float = 3.0
const BANNER_FLAG_H: float = 0.4  # flag height as a fraction of banner height

## The sky's place on the K0-K5 ramp of [code]style.backdrop.steps[/code]; a fraction
## blends the two steps around it. Redraws only when it changes. Starts at K4, the
## look of the style test.
var sky_step: float = 4.0:
	set(value):
		if value == sky_step:
			return
		sky_step = value
		if not _cfg.is_empty():
			queue_redraw()

## How far the band has marched, in pixels of [WorldView]'s scroll. Each hill layer
## and its landmarks slide left by it times the layer's [code]scroll[/code] speed,
## wrapping every [code]tile_px[/code]. Moves the layer nodes; nothing is redrawn.
var scroll: float = 0.0:
	set(value):
		scroll = value
		for layer in _layers.size():
			_layers[layer].position.x = -fposmod(
					value * float(_cfg["hills"][layer]["scroll"]), _tile)

var _cfg: Dictionary = {}
var _grain: ImageTexture
var _layers: Array[Node2D] = []  # one per hill, back to front
var _tile: float = 0.0  # px after which the hills and landmarks repeat


func _ready() -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "TwilightBackdrop: missing %s" % CONFIG_PATH)
	_cfg = JSON.parse_string(file.get_as_text())["style"]["backdrop"]
	var grain: Dictionary = _cfg["grain"]
	var size: int = int(grain["size"])
	var noise := RandomNumberGenerator.new()
	noise.seed = int(grain["seed"])
	var image := Image.create(size, size, false, Image.FORMAT_L8)
	for y in size:
		for x in size:
			image.set_pixel(x, y, Color.from_hsv(0.0, 0.0, noise.randf()))
	_grain = ImageTexture.create_from_image(image)
	_tile = float(_cfg["tile_px"])
	var hills: Array = _cfg["hills"]
	for layer in hills.size():
		var node := Node2D.new()
		node.draw.connect(_draw_layer.bind(node, layer))
		add_child(node)
		_layers.append(node)
	var front := Node2D.new()  # the still ground and grain, over the hills
	front.draw.connect(_draw_front.bind(front))
	add_child(front)
	queue_redraw()


func _draw() -> void:
	var steps: Array = _cfg["steps"]
	var step: float = clampf(sky_step, 0.0, steps.size() - 1)
	var low: int = floori(step)
	var high: int = mini(low + 1, steps.size() - 1)
	var zenith: Color = Color(steps[low][0]).lerp(Color(steps[high][0]), step - low)
	var middle: Color = Color(steps[low][1]).lerp(Color(steps[high][1]), step - low)
	var horizon: Color = Color(steps[low][2]).lerp(Color(steps[high][2]), step - low)
	var mid_y: float = float(_cfg["mid_y"])
	var horizon_y: float = float(_cfg["horizon_y"])
	_band(0.0, mid_y, zenith, middle)
	_band(mid_y, horizon_y, middle, horizon)
	var ground_y: float = float(_cfg["ground_y"])
	draw_rect(Rect2(0.0, horizon_y, SCREEN.x, ground_y - horizon_y), horizon)
	_draw_sun()


## One hill layer and its landmarks, two tiles wide so any slide still covers the screen.
func _draw_layer(canvas: Node2D, layer: int) -> void:
	var hill: Dictionary = _cfg["hills"][layer]
	_draw_hill(canvas, hill)
	for landmark: Dictionary in _cfg["landmarks"]:
		if int(landmark["layer"]) == layer:
			for copy in 2:
				_draw_landmark(canvas, landmark, hill, copy * _tile)


func _draw_front(canvas: Node2D) -> void:
	var ground_y: float = float(_cfg["ground_y"])
	canvas.draw_rect(Rect2(0.0, ground_y, SCREEN.x, SCREEN.y - ground_y),
			Color(_cfg["ground_colour"]))
	canvas.draw_texture_rect(_grain, Rect2(Vector2.ZERO, SCREEN), true,
			Color(1.0, 1.0, 1.0, float(_cfg["grain"]["alpha"])))


func _band(top: float, bottom: float, upper: Color, lower: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2(0.0, top), Vector2(SCREEN.x, top),
			Vector2(SCREEN.x, bottom), Vector2(0.0, bottom)]),
			PackedColorArray([upper, upper, lower, lower]))


## The sun disc and a few wide faint rings round it for the glow.
func _draw_sun() -> void:
	var sun: Dictionary = _cfg["sun"]
	var centre := Vector2(float(sun["x"]), float(sun["y"]))
	var colour := Color(sun["colour"])
	var rings: int = int(sun["rings"])
	for ring in range(rings, 0, -1):
		draw_colored_polygon(_disc(centre, float(sun["r"]) + ring * float(sun["ring_step_px"])),
				Color(colour, float(sun["ring_alpha"])))
	draw_colored_polygon(_disc(centre, float(sun["r"])), colour)


func _disc(centre: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in SUN_POINTS:
		points.append(centre + Vector2.from_angle(TAU * i / SUN_POINTS) * radius)
	return points


## Height of the hill's ridge at [param x]: two sines, each rounded to whole cycles
## of the tile so the slid layer wraps without a seam.
func _ridge_y(hill: Dictionary, x: float) -> float:
	var cycles: float = maxf(1.0, roundf(_tile / float(hill["wavelength"])))
	var wave: float = TAU * x * cycles / _tile + float(hill["phase"])
	var ripple: float = TAU * x * roundf(cycles * 2.3) / _tile + float(hill["phase"]) * 2.3 + 1.0
	return float(hill["base_y"]) - float(hill["amp"]) * (0.65 * sin(wave) + 0.35 * sin(ripple))


func _draw_hill(canvas: Node2D, hill: Dictionary) -> void:
	var step: float = float(_cfg["ridge_step_px"])
	var points := PackedVector2Array()
	var x: float = 0.0
	while x < _tile * 2.0 + step:
		points.append(Vector2(x, _ridge_y(hill, x)))
		x += step
	points.append(Vector2(x, float(_cfg["ground_y"])))
	points.append(Vector2(0.0, float(_cfg["ground_y"])))
	canvas.draw_colored_polygon(points, Color(hill["colour"]))


## A tower, arch or banner standing on its hill's ridge, in the hill's own colour,
## [param shift] px to the right of its configured x.
func _draw_landmark(canvas: Node2D, landmark: Dictionary, hill: Dictionary, shift: float) -> void:
	var colour := Color(hill["colour"])
	var w: float = float(landmark["w"])
	var h: float = float(landmark["h"])
	var x: float = float(landmark["x"]) + shift
	var base := Vector2(x, _ridge_y(hill, x) + 6.0)
	match landmark["kind"]:
		"tower":
			var roof: float = h * TOWER_ROOF_H
			canvas.draw_colored_polygon(PackedVector2Array([base + Vector2(-w * 0.5, 0.0),
					base + Vector2(-w * 0.5, -h + roof), base + Vector2(-w * 0.7, -h + roof),
					base + Vector2(0.0, -h), base + Vector2(w * 0.7, -h + roof),
					base + Vector2(w * 0.5, -h + roof), base + Vector2(w * 0.5, 0.0)]), colour)
		"arch":
			var leg: float = w * ARCH_THICKNESS
			var points := PackedVector2Array([base + Vector2(-w * 0.5, 0.0)])
			for i in range(0, 13):
				var t: float = PI + PI * i / 12.0
				points.append(base + Vector2(0.0, -h * 0.55)
						+ Vector2(cos(t) * w * 0.5, sin(t) * (h * 0.45)))
			points.append(base + Vector2(w * 0.5, 0.0))
			points.append(base + Vector2(w * 0.5 - leg, 0.0))
			for i in range(12, -1, -1):
				var t: float = PI + PI * i / 12.0
				points.append(base + Vector2(0.0, -h * 0.55)
						+ Vector2(cos(t) * (w * 0.5 - leg), sin(t) * (h * 0.45 - leg)))
			points.append(base + Vector2(-w * 0.5 + leg, 0.0))
			canvas.draw_colored_polygon(points, colour)
		"banner":
			var flag: float = h * BANNER_FLAG_H
			canvas.draw_rect(Rect2(base + Vector2(-BANNER_POLE_W * 0.5, -h), Vector2(BANNER_POLE_W, h)),
					colour)
			canvas.draw_colored_polygon(PackedVector2Array([base + Vector2(0.0, -h),
					base + Vector2(w, -h + flag * 0.2), base + Vector2(w * 0.7, -h + flag * 0.5),
					base + Vector2(w, -h + flag * 0.9), base + Vector2(0.0, -h + flag)]), colour)
