class_name AnimalShapes
extends RefCounted
## The animal silhouette look (story 017): solid black musicians with two glowing
## eyes, a warm rim, a few faint inner lines and an instrument glowing in the hero's
## pitch colour, and jagged blue-black enemies with a cold rim, glowing eyes and a
## glowing zigzag mouth. Every outline is drawn by code as polygons (Godot 4.7
## CanvasItem lines have no antialiasing feather, so rims and glows are wider
## polygons). Colours, rim and glow sizes are in the [code]style[/code] section of
## data/config.json. Display only.
##
## The seven musicians: hare (Flute), fox (Lute), tortoise (Bell), frog (Cantor),
## bear (Drum), heron (Viol) and elephant (Horn). A fallen musician is drawn
## slumped, ash grey, eyes shut and its instrument unlit.
##
## Cost note: each figure is built once into about 14 meshes (triangulated at build time
## and cached per id and scale), so a frame costs a draw command per mesh, no geometry work.
##
## Hero shapes are in design units: facing right, feet on y 0, top at y -100.
##
## Usage:
## [codeblock]
## var base := Transform2D(0.0, Vector2.ONE * (128.0 / 100.0), 0.0, foot)
## AnimalShapes.draw_hero(self, "drummer", base, hero.color, swing, act, flash, look)
## [/codeblock]

const ELLIPSE_POINTS: int = 20
const EYE_POINTS: int = 12
## Hero ids that have an animal silhouette.
const HEROES: Array[String] = ["flute", "lute", "bell", "cantor", "drummer", "viol", "horn"]
## Enemy outlines in the unit box x -0.5..0.5, y -1..0, facing left, as flat x, y lists.
## "brute": a hunched beast with horns, a spiked back and tail, a snout and two legs.
## "wisp": a small floating flame of a spirit, its jags swept back, a tapering tail.
const ENEMY_OUTLINES: Dictionary = {
	"brute": [-0.46, 0.0, -0.34, 0.0, -0.32, -0.14, -0.26, -0.18, -0.22, 0.0, -0.10, 0.0,
			-0.08, -0.16, 0.10, -0.16, 0.14, 0.0, 0.28, 0.0, 0.30, -0.18, 0.44, -0.30,
			0.52, -0.22, 0.46, -0.42, 0.52, -0.56, 0.38, -0.54, 0.42, -0.74, 0.28, -0.66,
			0.26, -0.90, 0.14, -0.70, 0.08, -1.0, -0.02, -0.76, -0.12, -0.88, -0.14, -0.70,
			-0.22, -0.96, -0.30, -0.66, -0.36, -0.98, -0.40, -0.68, -0.52, -0.62, -0.54, -0.40,
			-0.44, -0.28, -0.48, -0.14],
	"wisp": [-0.50, -0.45, -0.40, -0.64, -0.30, -0.70, -0.22, -0.94, -0.08, -0.74, 0.04, -1.0,
			0.12, -0.72, 0.32, -0.88, 0.30, -0.62, 0.52, -0.66, 0.36, -0.44, 0.50, -0.30,
			0.28, -0.26, 0.36, -0.04, 0.14, -0.14, 0.04, 0.0, -0.06, -0.16, -0.24, -0.08,
			-0.26, -0.22, -0.44, -0.26],
}
## Eye slits in the unit box, angled inward and down.
const ENEMY_EYES: Dictionary = {
	"brute": [[-0.49, -0.60, -0.41, -0.56, -0.47, -0.54], [-0.38, -0.56, -0.31, -0.61, -0.33, -0.54]],
	"wisp": [[-0.38, -0.58, -0.22, -0.51, -0.33, -0.46], [-0.17, -0.51, -0.02, -0.58, -0.07, -0.46]],
}
## Zigzag mouth in the unit box: left x, right x, y, number of teeth, tooth depth, thickness.
const ENEMY_MOUTH: Dictionary = {
	"brute": [-0.52, -0.30, -0.45, 5, 0.035, 0.028],
	"wisp": [-0.36, -0.08, -0.36, 3, 0.05, 0.04],
}

static var _built: Dictionary = {}  # id + scale -> shape dictionary with grown outlines and eyes
static var _enemy: Dictionary = {}  # id + size -> pixel-space outline, rims, eyes and mouth


## True when the hero [param id] has an animal silhouette.
static func has_hero(id: String) -> bool:
	return id in HEROES


## Draws the hero [param id] through [param base] (design units to screen, feet at
## the origin). [param accent] is the pitch colour of the instrument and its glow;
## [param swing] -1..1 is the strut, [param act] 0..1 the act pose and
## [param flash] 0..1 the chord flash. [param look] is the [code]style[/code]
## config section. [param fallen] draws the silent rest: slumped, ash grey, eyes
## shut, instrument unlit. [param frame] (the downbeat pulse) is applied over
## [param base] at draw time only: the meshes are built and cached for the scale of
## [param base], so keep that scale fixed per hero. Leaves the canvas transform changed.
static func draw_hero(canvas: CanvasItem, id: String, base: Transform2D, accent: Color,
		swing: float, act: float, flash: float, look: Dictionary, fallen: bool = false,
		frame: Transform2D = Transform2D.IDENTITY) -> void:
	var shape: Dictionary = _shape(id, base.get_scale().x, look)
	base = frame * base
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if fallen:
		_draw_fallen(canvas, shape, base, look["fallen"])
		return
	var squash: float = float(look["squash"]) * absf(swing)
	var form: Transform2D = base * Transform2D(0.0, Vector2(1.0 - squash * 0.5, 1.0 + squash),
			0.0, Vector2.ZERO)
	var pivot: Vector2 = shape["pivot"]
	var arm: Transform2D = form * Transform2D(deg_to_rad(float(look["act_deg"]) * act), pivot) \
			* Transform2D(0.0, -pivot)
	var rim := Color(look["rim"])
	var body := Color(look["body"])
	var glow := Color(accent, lerpf(float(look["glow_alpha"]), float(look["glow_flash_alpha"]),
			flash))
	_fill(canvas, form, shape["rim"], rim)
	_fill(canvas, arm, shape["arm_rim"], rim)
	_fill(canvas, form, shape["black"], body)
	_fill(canvas, form, shape["lines"], Color(look["line"]))
	_fill(canvas, arm, shape["arm_black"], body)
	_fill(canvas, form, shape["glow"], glow)
	_fill(canvas, arm, shape["arm_glow"], glow)
	_fill(canvas, form, shape["lit"], accent)
	_fill(canvas, arm, shape["arm_lit"], accent)
	var core := Color(look["instrument_core"])
	_fill(canvas, form, shape["core"], core)
	_fill(canvas, arm, shape["arm_core"], core)
	_fill(canvas, form, shape["eye_halos"],
			Color(look["eye_glow"], float(look["eye_halo_alpha"]) + 0.3 * flash))
	_fill(canvas, form, shape["eyes"], Color(look["eye"]))


## Draws the enemy kind [param id] facing left with its feet at the origin of
## [param place], filling a box of [param size] pixels: a blue-black body, a cold
## rim, a faint outer glow, glowing eyes and a glowing zigzag mouth. [param hurt]
## 0..1 flashes the body; [param telling] brightens the eye glow before an attack.
## [param look] is the [code]style[/code] section. Leaves the canvas transform changed.
static func draw_enemy(canvas: CanvasItem, id: String, place: Transform2D, size: Vector2,
		hurt: float, telling: bool, look: Dictionary) -> void:
	var cfg: Dictionary = look["enemy"]
	var key: String = "%s_%d_%d" % [id, roundi(size.x), roundi(size.y)]
	if not _enemy.has(key):
		_enemy[key] = _build_enemy(id, size, cfg)
	var built: Dictionary = _enemy[key]
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	_fill(canvas, place, built["glow"],
			Color(Color(cfg["outer_glow"]), float(cfg["outer_glow_alpha"])))
	_fill(canvas, place, built["rim"], Color(cfg["rim"]))
	_fill(canvas, place, built["body"], Color(cfg["body"]).lerp(Color(cfg["hurt_flash"]), hurt))
	var eye := Color(cfg["eye"])
	_fill(canvas, place, built["halo"],
			Color(eye, float(cfg["tell_halo_alpha"] if telling else cfg["eye_halo_alpha"])))
	_fill(canvas, place, built["eyes"], eye)
	_fill(canvas, place, built["mouth"], Color(cfg["mouth"]))


## The silent rest: the whole figure (arm at rest) tipped back and sunk, ash grey
## with a cold grey rim, faint lines and shut eyes; the instrument keeps its shape
## but no light. [param cfg] is the [code]style.fallen[/code] section.
static func _draw_fallen(canvas: CanvasItem, shape: Dictionary, base: Transform2D,
		cfg: Dictionary) -> void:
	var form: Transform2D = base * Transform2D(deg_to_rad(float(cfg["slump_deg"])),
			Vector2(1.0, float(cfg["sink"])), 0.0, Vector2.ZERO)
	var rim := Color(cfg["rim"])
	var body := Color(cfg["body"])
	_fill(canvas, form, shape["rim"], rim)
	_fill(canvas, form, shape["arm_rim"], rim)
	for part: String in ["black", "arm_black", "lit", "arm_lit", "core", "arm_core"]:
		_fill(canvas, form, shape[part], body)
	_fill(canvas, form, shape["lines"], Color(cfg["line"]))
	_fill(canvas, form, shape["lids"], Color(cfg["lid"]))


## Draws a cached [param mesh] (see [method _mesh]) in [param colour] through [param transform].
static func _fill(canvas: CanvasItem, transform: Transform2D, mesh: ArrayMesh, colour: Color) -> void:
	if mesh != null:
		canvas.draw_mesh(mesh, null, transform, colour)


## One mesh of all [param polygons], each triangulated once, or null when there are none.
## Drawing it is one command instead of triangulating every polygon every frame.
static func _mesh(polygons: Array) -> ArrayMesh:
	var vertices := PackedVector2Array()
	var indices := PackedInt32Array()
	for polygon: PackedVector2Array in polygons:
		var triangles: PackedInt32Array = Geometry2D.triangulate_polygon(polygon)
		for index in triangles:
			indices.append(vertices.size() + index)
		vertices.append_array(polygon)
	if indices.is_empty():
		return null
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func _build_enemy(id: String, size: Vector2, cfg: Dictionary) -> Dictionary:
	var body := _scaled(ENEMY_OUTLINES[id], size)
	var eyes: Array = []
	for slit: Array in ENEMY_EYES[id]:
		eyes.append(_scaled(slit, size))
	var mouth: Array = [_zigzag(ENEMY_MOUTH[id], size)]
	var halo: Array = []
	for lit: PackedVector2Array in eyes + mouth:
		halo.append_array(Geometry2D.offset_polygon(lit, float(cfg["eye_halo_px"]),
				Geometry2D.JOIN_ROUND))
	return {
		"body": _mesh([body]),
		"rim": _mesh(Geometry2D.offset_polygon(body, float(cfg["rim_px"]), Geometry2D.JOIN_MITER)),
		"glow": _mesh(Geometry2D.offset_polygon(body, float(cfg["outer_glow_px"]),
				Geometry2D.JOIN_MITER)),
		"eyes": _mesh(eyes),
		"mouth": _mesh(mouth),
		"halo": _mesh(halo),
	}


## A zigzag strip of teeth from [param spec] (left x, right x, y, teeth, depth, thickness).
static func _zigzag(spec: Array, size: Vector2) -> PackedVector2Array:
	var top := PackedVector2Array()
	var bottom := PackedVector2Array()
	var teeth: int = int(spec[3])
	for i in teeth * 2 + 1:
		var x: float = lerpf(float(spec[0]), float(spec[1]), float(i) / (teeth * 2))
		var y: float = float(spec[2]) + (float(spec[4]) if i % 2 == 1 else 0.0)
		top.append(Vector2(x, y) * size)
		bottom.append(Vector2(x, y + float(spec[5])) * size)
	bottom.reverse()
	return top + bottom


static func _scaled(values: Array, size: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(0, values.size(), 2):
		points.append(Vector2(values[i], values[i + 1]) * size)
	return points


## The built shape of hero [param id] at [param px_per_unit]: outlines in design
## units, their rims and glows grown by the configured pixel widths, and the eye
## and shut-lid polygons, all built once.
static func _shape(id: String, px_per_unit: float, look: Dictionary) -> Dictionary:
	var key: String = "%s_%.3f" % [id, px_per_unit]
	if _built.has(key):
		return _built[key]
	var shape: Dictionary
	match id:
		"flute":
			shape = _hare()
		"lute":
			shape = _fox()
		"bell":
			shape = _tortoise()
		"cantor":
			shape = _frog()
		"drummer":
			shape = _bear()
		"viol":
			shape = _heron()
		"horn":
			shape = _elephant()
	var rim: float = float(look["rim_px"]) / px_per_unit
	var glow: float = float(look["glow_px"]) / px_per_unit
	shape["rim"] = _grow_all(shape["black"], rim)
	shape["arm_rim"] = _grow_all(shape["arm_black"], rim)
	shape["glow"] = _grow_all(shape["lit"], glow)
	shape["arm_glow"] = _grow_all(shape["arm_lit"], glow)
	var eyes: Array = []
	var halos: Array = []
	var lids: Array = []
	var lid_half: float = float(look["fallen"]["lid_px"]) / px_per_unit
	for at: Vector3 in shape["eye_spots"]:
		eyes.append(_ellipse(at.x, at.y, at.z, at.z, EYE_POINTS))
		var halo: float = at.z + float(look["eye_halo_px"]) / px_per_unit
		halos.append(_ellipse(at.x, at.y, halo, halo, EYE_POINTS))
		lids.append(_ellipse(at.x, at.y + at.z * 0.3, at.z * 1.4, maxf(at.z * 0.35, lid_half),
				EYE_POINTS))
	shape["eyes"] = eyes
	shape["eye_halos"] = halos
	shape["lids"] = lids
	for part: String in ["rim", "arm_rim", "black", "lines", "arm_black", "glow", "arm_glow", "lit",
			"arm_lit", "core", "arm_core", "eye_halos", "eyes", "lids"]:
		shape[part] = _mesh(shape[part])
	_built[key] = shape
	return shape


static func _grow_all(polygons: Array, grow: float) -> Array:
	var grown: Array = []
	for polygon: PackedVector2Array in polygons:
		grown.append_array(Geometry2D.offset_polygon(polygon, grow, Geometry2D.JOIN_ROUND))
	return grown


## Hare (Flute): slim upright body, two tall ears, big flat hind foot, a puff tail,
## and a transverse flute held level at the mouth.
static func _hare() -> Dictionary:
	return {
		"black": [_ellipse(0, -30, 15, 22), _ellipse(4, -4, 13, 4.5), _ellipse(-12, -5, 7, 4),
				_ellipse(-15, -30, 6, 6), _ellipse(6, -58, 12, 10.5),
				_ellipse(0, -80, 4.5, 17, ELLIPSE_POINTS, -0.2),
				_ellipse(11, -81, 4.5, 17, ELLIPSE_POINTS, 0.18)],
		"lines": [_bar(-8, -38, -4, -20, 2.6), _bar(1.5, -90, -0.5, -72, 2.2)],
		"lit": [_bar(12, -53, 46, -60, 3.8)],
		"core": [_bar(15, -53.6, 43, -59.4, 1.4)],
		"pivot": Vector2(4, -40),
		"arm_black": [_bar(4, -40, 22, -53, 5)],
		"arm_lit": [],
		"arm_core": [],
		"eye_spots": [Vector3(8, -60, 2.4), Vector3(14, -60, 2.4)],
	}


## Fox (Lute): pointed ears and snout, a big brush tail sweeping up behind, and a
## round-bodied lute held across the chest, strummed by one arm.
static func _fox() -> Dictionary:
	return {
		"black": [_ellipse(0, -34, 15, 22), _bar(-6, -16, -8, -2, 5.5), _bar(6, -16, 8, -2, 5.5),
				_ellipse(-6, -2, 5, 2.5), _ellipse(10, -2, 5, 2.5), _ellipse(4, -66, 12, 11),
				PackedVector2Array([Vector2(8, -73), Vector2(30, -64), Vector2(8, -57)]),
				PackedVector2Array([Vector2(-7, -70), Vector2(-6, -98), Vector2(5, -75)]),
				PackedVector2Array([Vector2(3, -75), Vector2(12, -100), Vector2(15, -70)]),
				_ellipse(-24, -34, 9, 24, ELLIPSE_POINTS, -0.5),
				PackedVector2Array([Vector2(-39, -48), Vector2(-42, -68), Vector2(-29, -56)])],
		"lines": [_bar(-32, -42, -20, -20, 2.6), _bar(-7, -44, -3, -26, 2.6)],
		"lit": [_ellipse(12, -32, 11, 12, ELLIPSE_POINTS, 0.3), _bar(16, -40, 34, -68, 4.2),
				_bar(33, -67, 38, -73, 5)],
		"core": [_ellipse(12, -32, 4.2, 4.2)],
		"pivot": Vector2(0, -46),
		"arm_black": [_bar(0, -46, 12, -32, 5)],
		"arm_lit": [],
		"arm_core": [],
		"eye_spots": [Vector3(6, -69, 2.2), Vector3(12, -69, 2.2)],
	}


## Tortoise (Bell): a high domed shell with scute lines, stubby legs, a head out on
## its neck, and a hand bell standing on the shell; one front foot raised to ring.
static func _tortoise() -> Dictionary:
	return {
		"black": [_dome(-2, -16, 30, 44), _ellipse(-2, -16, 33, 5), _ellipse(-20, -8, 8, 9),
				_ellipse(14, -8, 8, 9), _ellipse(-18, -2, 10, 3), _ellipse(16, -2, 10, 3),
				_bar(22, -24, 32, -42, 9), _ellipse(36, -46, 10, 8.5)],
		"lines": [_bar(-12, -24, -14, -40, 2.4), _bar(-14, -40, -2, -50, 2.4),
				_bar(-2, -50, 12, -40, 2.4), _bar(12, -40, 10, -24, 2.4), _bar(-12, -24, 10, -24, 2.4),
				_bar(-14, -40, -27, -36, 2.4), _bar(12, -40, 24, -34, 2.4)],
		"lit": [PackedVector2Array([Vector2(-16, -59), Vector2(-11, -65), Vector2(-10, -77),
				Vector2(-2, -87), Vector2(6, -77), Vector2(7, -65), Vector2(12, -59)]),
				_ellipse(-2, -92, 4, 4)],
		"core": [_ellipse(-2, -59, 3.2, 3.2), _bar(-6, -66, -4, -80, 1.6)],
		"pivot": Vector2(22, -14),
		"arm_black": [_bar(22, -14, 30, -26, 6)],
		"arm_lit": [],
		"arm_core": [],
		"eye_spots": [Vector3(36, -48, 2.2), Vector3(41.5, -48, 2.2)],
	}


## Frog (Cantor): wide and flat, unlike the tall bear: a low broad body, a flat head
## as wide as the body with two bulging eyes on top of it, knees splayed out sideways
## and long webbed feet fanned wide, one arm raised to lead, and a glowing throat sac.
## Its top is at y -75, so it draws shorter for the same height setting.
static func _frog() -> Dictionary:
	return {
		"black": [_ellipse(0, -24, 32, 19), _ellipse(6, -46, 30, 10.5),
				_ellipse(-9, -60, 9, 9), _ellipse(17, -60, 9, 9),
				_ellipse(-28, -14, 13, 10, ELLIPSE_POINTS, -0.5),
				_ellipse(28, -14, 13, 10, ELLIPSE_POINTS, 0.5),
				_bar(-34, -10, -46, -2, 7), _bar(34, -10, 46, -2, 7),
				PackedVector2Array([Vector2(-42, 0), Vector2(-62, -9), Vector2(-58, -2),
						Vector2(-64, 1), Vector2(-42, 2)]),
				PackedVector2Array([Vector2(42, 0), Vector2(62, -9), Vector2(58, -2),
						Vector2(64, 1), Vector2(42, 2)])],
		"lines": [_bar(-12, -42, 30, -45, 2.4), _bar(-28, -22, -20, -8, 2.4)],
		"lit": [_ellipse(24, -32, 11, 8.5)],
		"core": [_ellipse(24, -32, 6, 4.5)],
		"pivot": Vector2(14, -30),
		"arm_black": [_bar(14, -30, 34, -48, 5), _ellipse(36, -50, 4, 4)],
		"arm_lit": [],
		"arm_core": [],
		"eye_spots": [Vector3(-8, -62, 3.4), Vector3(18, -62, 3.4)],
	}


## Bear (Drum): chunky pear body, big round ears, a snout, and a bass drum held in front
## with one arm raising a drumstick.
static func _bear() -> Dictionary:
	return {
		"black": [_ellipse(0, -34, 28, 32), _ellipse(-14, -5, 12, 6), _ellipse(15, -5, 12, 6),
				_ellipse(4, -80, 19, 16), _ellipse(-9, -93, 8.5, 8.5), _ellipse(17, -93, 8.5, 8.5),
				_ellipse(20, -75, 10, 7), _ellipse(-25, -44, 8, 18, ELLIPSE_POINTS, 0.15)],
		"lines": [_bar(-12, -54, -8, -34, 2.6), _bar(-2, -26, 4, -14, 2.6)],
		"lit": [_ellipse(20, -28, 17, 20)],
		"core": [_ellipse(20, -28, 12, 15)],
		"pivot": Vector2(16, -60),
		"arm_black": [_bar(16, -60, 27, -44, 11)],
		"arm_lit": [_bar(27, -44, 40, -62, 4.5), _ellipse(41, -64, 5.5, 5.5)],
		"arm_core": [],
		"eye_spots": [Vector3(7, -82, 3.0), Vector3(16, -82, 3.0)],
	}


## Heron (Viol): long legs, a heavy S-curved neck, a long beak and a large upright viol
## with a bright core, played with a bow.
static func _heron() -> Dictionary:
	return {
		"black": [_bar(-3, -36, -4, -3, 4.5), _bar(6, -36, 9, -3, 4.5), _bar(-5, -2, 7, -2, 4),
				_bar(8, -2, 19, -2, 4), _ellipse(-2, -52, 19, 14, ELLIPSE_POINTS, -0.25),
				PackedVector2Array([Vector2(-14, -56), Vector2(-38, -44), Vector2(-14, -42)]),
				_bar(6, -58, 14, -72, 7), _bar(14, -72, 5, -84, 7), _bar(5, -84, 10, -94, 6),
				_ellipse(12, -95, 7, 5.5),
				PackedVector2Array([Vector2(17, -97.5), Vector2(44, -92), Vector2(17, -91)])],
		"lines": [_bar(-12, -52, 10, -45, 2.6)],
		"lit": [_ellipse(28, -36, 12, 14), _ellipse(28, -56, 9, 9), _bar(28, -64, 28, -86, 5),
				_ellipse(28, -89, 4.5, 4.5)],
		"core": [_ellipse(28, -36, 7.5, 9), _ellipse(28, -56, 5, 5.5)],
		"pivot": Vector2(8, -50),
		"arm_black": [_bar(8, -50, 26, -42, 5)],
		"arm_lit": [],
		"arm_core": [_bar(14, -26, 52, -56, 3.4)],
		"eye_spots": [Vector3(9, -96, 2.1), Vector3(14.5, -96, 2.1)],
	}


## Elephant (Horn): a big round body on pillar legs, a large ear with an inner edge,
## a small tail, and the trunk curling down to blow a flared horn that it lifts to play.
static func _elephant() -> Dictionary:
	return {
		"black": [_ellipse(-6, -46, 30, 28), _bar(-24, -26, -24, -1, 12), _bar(-8, -26, -8, -1, 11),
				_bar(8, -26, 8, -1, 12), _ellipse(16, -74, 17, 17),
				_ellipse(2, -72, 13, 20, ELLIPSE_POINTS, 0.15), _bar(-35, -52, -40, -38, 3)],
		"lines": [_bar(-6, -86, -9, -64, 2.6), _bar(-9, -64, 0, -55, 2.6), _bar(-16, -10, -16, -1, 2.4)],
		"lit": [],
		"core": [],
		"pivot": Vector2(28, -72),
		"arm_black": [_bar(28, -72, 34, -56, 8), _bar(34, -56, 38, -46, 6.5)],
		"arm_lit": [_bar(37, -46, 50, -50, 4.5),
				PackedVector2Array([Vector2(50, -54), Vector2(62, -66), Vector2(62, -34),
				Vector2(50, -46)])],
		"arm_core": [PackedVector2Array([Vector2(54, -52), Vector2(60, -58), Vector2(60, -42),
				Vector2(54, -48)])],
		"eye_spots": [Vector3(20, -78, 2.6), Vector3(26, -78, 2.6)],
	}


## A bar of [param width] from one point to another.
static func _bar(x1: float, y1: float, x2: float, y2: float, width: float) -> PackedVector2Array:
	var a := Vector2(x1, y1)
	var b := Vector2(x2, y2)
	var side: Vector2 = (b - a).normalized().orthogonal() * width * 0.5
	return PackedVector2Array([a + side, b + side, b - side, a - side])


## An ellipse tilted by [param tilt] radians.
static func _ellipse(x: float, y: float, rx: float, ry: float, points: int = ELLIPSE_POINTS,
		tilt: float = 0.0) -> PackedVector2Array:
	var polygon := PackedVector2Array()
	for i in points:
		var angle: float = TAU * i / points
		polygon.append(Vector2(x, y) + Vector2(cos(angle) * rx, sin(angle) * ry).rotated(tilt))
	return polygon


## The upper half of an ellipse, flat side down on y [param y].
static func _dome(x: float, y: float, rx: float, ry: float) -> PackedVector2Array:
	var polygon := PackedVector2Array()
	for i in ELLIPSE_POINTS + 1:
		var angle: float = PI + PI * i / ELLIPSE_POINTS
		polygon.append(Vector2(x + cos(angle) * rx, y + sin(angle) * ry))
	return polygon
