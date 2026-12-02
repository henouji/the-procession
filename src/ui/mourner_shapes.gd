class_name MournerShapes
extends RefCounted
## The figure silhouettes (design/art/art-bible.md sections 3 and 5,
## story-014-art-bible-pass): flat cutout parts for each hero and one outline
## for each enemy kind. No figure has eyes.
##
## Hero parts are drawn in design units: facing right, feet on y 0, top of the
## figure at y -[constant DESIGN_HEIGHT]. A pose only rotates and translates
## parts about their pivots. Enemy outlines face left, in a box of x -0.5..0.5
## and y -1..0 scaled to the enemy's width and height. Pose amounts, heights and
## colours come from data/config.json.
##
## Usage:
## [codeblock]
## var base := Transform2D(0.0, Vector2.ONE * (110.0 / MournerShapes.DESIGN_HEIGHT), 0.0, foot)
## MournerShapes.draw_hero(self, "horn", base, ink, swing, act, figures_cfg)
## [/codeblock]

const DESIGN_HEIGHT: float = 100.0
## Draw order; every hero has all of these.
const PARTS: Array[String] = ["leg_back", "leg_front", "body", "head", "prop", "instrument"]
const DISC_POINTS: int = 16

static var _heroes: Dictionary = {}  # id -> part name -> {"pivot", "polygons"}


## Draws the hero [param id] through [param base]. [param swing] is the strut,
## -1..1 (one step per beat); [param act] is the act pose, 0..1.
## [param figures] is the [code]figures[/code] config section. Leaves the canvas
## transform changed; set it again before drawing anything else.
static func draw_hero(canvas: CanvasItem, id: String, base: Transform2D, colour: Color,
		swing: float, act: float, figures: Dictionary) -> void:
	if _heroes.is_empty():
		_build_heroes()
	assert(_heroes.has(id), "MournerShapes: no silhouette for hero '%s'" % id)
	var strut: Dictionary = figures["strut"]
	var pose: Dictionary = figures["heroes"][id]["act"]
	for part_name in PARTS:
		var part: Dictionary = _heroes[id][part_name]
		var offset := Vector2.ZERO
		var degrees: float = 0.0
		match part_name:
			"leg_back":
				degrees = float(strut["leg_deg"]) * swing
			"leg_front":
				degrees = -float(strut["leg_deg"]) * swing
			_:
				offset.y = -float(strut["bob"]) * absf(swing)
				if part_name == "head":
					degrees = float(strut["head_deg"]) * swing
				elif part_name == "instrument":
					degrees = float(strut["instrument_deg"]) * swing
		if pose.has(part_name):
			var move: Array = pose[part_name]  # x, y, degrees
			offset += Vector2(float(move[0]), float(move[1])) * act
			degrees += float(move[2]) * act
		var pivot: Vector2 = part["pivot"]
		canvas.draw_set_transform_matrix(base
				* Transform2D(deg_to_rad(degrees), pivot + offset) * Transform2D(0.0, -pivot))
		for polygon: PackedVector2Array in part["polygons"]:
			canvas.draw_colored_polygon(polygon, colour)


## The outline of the enemy kind [param id], in its unit box.
static func enemy_outline(id: String) -> PackedVector2Array:
	match id:
		"wisp":  # a creeping crow-thing: beak left, ragged back, bent legs
			return _poly([-0.50, -0.38, -0.30, -0.56, -0.24, -0.86, -0.10, -0.62, 0.04, -1.0,
					0.12, -0.64, 0.28, -0.84, 0.30, -0.50, 0.50, -0.58, 0.40, -0.26, 0.22, -0.20,
					0.28, 0.0, 0.12, 0.0, 0.08, -0.18, -0.08, -0.18, -0.14, 0.0, -0.30, 0.0,
					-0.20, -0.24, -0.32, -0.32])
		"brute":  # a hunched bramble mass: low jaw left, rising ragged hump
			return _poly([-0.50, 0.0, -0.44, -0.20, -0.50, -0.42, -0.36, -0.38, -0.34, -0.64,
					-0.24, -0.50, -0.14, -0.84, -0.04, -0.68, 0.10, -1.0, 0.17, -0.74,
					0.32, -0.92, 0.33, -0.62, 0.50, -0.68, 0.42, -0.42, 0.50, -0.16, 0.42, 0.0,
					0.22, 0.0, 0.16, -0.14, 0.05, 0.0, -0.16, 0.0, -0.24, -0.16, -0.33, 0.0])
	assert(false, "MournerShapes: no outline for enemy '%s'" % id)
	return PackedVector2Array()


## The attack tell's cut-out cracks for the enemy kind [param id], inside its outline.
static func enemy_cracks(id: String) -> Array[PackedVector2Array]:
	if id == "wisp":
		return [_poly([-0.22, -0.54, -0.06, -0.44, -0.10, -0.40, 0.06, -0.24, -0.16, -0.38,
					-0.10, -0.42]),
				_poly([0.08, -0.58, 0.24, -0.46, 0.18, -0.42, 0.28, -0.32, 0.10, -0.42,
					0.15, -0.46])]
	return [_poly([-0.30, -0.42, -0.14, -0.38, -0.17, -0.33, -0.04, -0.16, -0.23, -0.31,
				-0.19, -0.35]),
			_poly([0.06, -0.72, 0.14, -0.52, 0.08, -0.48, 0.19, -0.22, -0.01, -0.50,
				0.06, -0.54]),
			_poly([0.24, -0.58, 0.38, -0.48, 0.33, -0.45, 0.42, -0.30, 0.25, -0.44,
				0.30, -0.48])]


## A polygon from a flat x, y list.
static func _poly(values: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(0, values.size(), 2):
		points.append(Vector2(values[i], values[i + 1]))
	return points


static func _disc(x: float, y: float, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in DISC_POINTS:
		var angle: float = TAU * i / DISC_POINTS
		points.append(Vector2(x, y) + Vector2(cos(angle), sin(angle)) * radius)
	return points


## A straight bar of [param width] from one point to another.
static func _bar(x1: float, y1: float, x2: float, y2: float, width: float) -> PackedVector2Array:
	var a := Vector2(x1, y1)
	var b := Vector2(x2, y2)
	var side: Vector2 = (b - a).normalized().orthogonal() * width * 0.5
	return PackedVector2Array([a + side, b + side, b - side, a - side])


## A ring as two halves, so the hole stays open.
static func _ring(x: float, y: float, outer: float, inner: float) -> Array[PackedVector2Array]:
	var halves: Array[PackedVector2Array] = []
	var steps: int = DISC_POINTS / 2
	for half in 2:
		var points := PackedVector2Array()
		for i in steps + 1:
			var angle: float = PI * half + PI * i / steps
			points.append(Vector2(x, y) + Vector2(cos(angle), sin(angle)) * outer)
		for i in range(steps, -1, -1):
			var angle: float = PI * half + PI * i / steps
			points.append(Vector2(x, y) + Vector2(cos(angle), sin(angle)) * inner)
		halves.append(points)
	return halves


static func _part(pivot: Vector2, polygons: Array) -> Dictionary:
	return {"pivot": pivot, "polygons": polygons}


## A leg and its shoe, swinging from the hip.
static func _leg(hip_x: float) -> Dictionary:
	return _part(Vector2(hip_x, -18.0), [_bar(hip_x, -18.0, hip_x, -2.0, 6.0),
			_poly([hip_x - 3, -5, hip_x + 6, -4, hip_x + 7, 0, hip_x - 3, 0])])


static func _build_heroes() -> void:
	# Drum: squat urn with a lid for a head, bass drum at the belly.
	var lugs: Array = [_disc(19, -36, 23), _bar(26, -54, 35, -77, 5), _disc(36, -80, 7)]
	for angle_deg: float in [-45.0, 0.0, 45.0, 90.0, 135.0]:
		var at: Vector2 = Vector2(19, -36) + Vector2.from_angle(deg_to_rad(angle_deg)) * 23.0
		lugs.append(_disc(at.x, at.y, 4.5))
	_heroes["drummer"] = {
		"leg_back": _leg(-18.0),
		"leg_front": _leg(2.0),
		"body": _part(Vector2(-10, -12), [_poly([-20, -10, 0, -10, -3, -16, 10, -24, 15, -38,
				11, -54, 0, -64, -3, -69, 2, -70, 2, -75, -22, -75, -22, -70, -17, -69, -20, -64,
				-31, -54, -35, -38, -30, -24, -17, -16])]),
		"head": _part(Vector2(-10, -74), [_poly([-25, -74, -23, -82, -18, -87, -10, -89, -2, -87,
				3, -82, 5, -74]), _bar(-10, -87, -10, -94, 5), _disc(-10, -94, 6)]),
		"prop": _part(Vector2(-30, -52), _ring(-31, -55, 9, 4)),
		"instrument": _part(Vector2(19, -36), lugs),
	}
	# Horn: stovepipe hat, long coat with a tail, flared horn held upright.
	var horn: Array = [_poly([13, -34, 20, -34, 22, -58, 26, -70, 33, -79, 38, -83, 13, -83,
			17, -74, 17, -62]), _poly([12, -87, 39, -87, 39, -82, 12, -82]),
			_bar(2, -44, 17, -40, 6)]
	horn.append_array(_ring(15, -31, 10, 4))
	_heroes["horn"] = {
		"leg_back": _leg(-6.0),
		"leg_front": _leg(5.0),
		"body": _part(Vector2(0, -16), [_poly([-8, -54, 8, -54, 10, -40, 13, -14, -9, -14,
				-23, -9, -14, -28, -10, -42])]),
		"head": _part(Vector2(0, -54), [_disc(0, -59, 9), _poly([-17, -71, 17, -71, 17, -65,
				-17, -65]), _poly([-11, -70, -13, -100, 12, -100, 10, -70])]),
		"prop": _part(Vector2(-13, -66), [_poly([-12, -68, -26, -54, -20, -52, -23, -47,
				-10, -62])]),
		"instrument": _part(Vector2(15, -34), horn),
	}
	# Bell: veiled widow in a bell skirt, handbell raised (dome).
	_heroes["bell"] = {
		"leg_back": _leg(-8.0),
		"leg_front": _leg(5.0),
		"body": _part(Vector2(-1, -12), [_poly([-8, -52, 7, -52, 9, -38, 13, -24, 18, -14,
				25, -8, 18, -4, 12, -10, 5, -4, -2, -10, -9, -4, -15, -10, -22, -4, -28, -8,
				-20, -17, -14, -30, -10, -42])]),
		"head": _part(Vector2(-3, -56), [_disc(-3, -66, 10), _disc(-5, -78, 6)]),
		"prop": _part(Vector2(-4, -74), [_poly([-4, -80, 5, -75, 6, -64, 2, -52, -9, -48,
				-25, -28, -20, -48, -21, -62, -15, -74])]),
		"instrument": _part(Vector2(22, -84), [_bar(4, -48, 22, -90, 6), _bar(22, -94, 22, -82, 6),
				_disc(22, -95, 5), _poly([10, -62, 14, -69, 15, -77, 18, -83, 22, -85, 26, -83,
				29, -77, 30, -69, 34, -62]), _poly([8, -63, 36, -63, 36, -58, 8, -58]),
				_disc(22, -54, 5)]),
	}
	# Viol: narrow coffin lid, upright viol (hourglass) with scroll and bow.
	_heroes["viol"] = {
		"leg_back": _leg(-13.0),
		"leg_front": _leg(-3.0),
		"body": _part(Vector2(-9, -16), [_poly([-23, -75, 6, -75, 0, -14, -17, -14])]),
		"head": _part(Vector2(-9, -74), [_poly([-23, -74, -16, -100, -1, -100, 6, -74])]),
		"prop": _part(Vector2(-21, -68), [_bar(-20, -68, -28, -44, 5)]),
		"instrument": _part(Vector2(17, -30), [_disc(17, -27, 14), _disc(17, -50, 10),
				_poly([12, -47, 22, -47, 22, -35, 12, -35]), _bar(17, -57, 17, -85, 5),
				_disc(17, -87, 5), _bar(11, -79, 23, -79, 4), _bar(17, -15, 17, -4, 4),
				_bar(0, -31, 33, -37, 4)]),
	}
	# Lute: rounded headstone with a knob, pear lute with a bent-back pegbox.
	_heroes["lute"] = {
		"leg_back": _leg(-14.0),
		"leg_front": _leg(-2.0),
		"body": _part(Vector2(-9, -14), [_poly([-23, -68, 5, -68, 5, -20, 9, -20, 9, -13,
				-27, -13, -27, -20, -23, -20])]),
		"head": _part(Vector2(-9, -68), [_poly([-23, -67, -23, -72, -20, -80, -15, -84, -9, -86,
				-3, -84, 2, -80, 5, -72, 5, -67]), _bar(-9, -84, -9, -92, 5), _disc(-9, -93, 7)]),
		"prop": _part(Vector2(-23, -48), _ring(-23, -39, 9, 4)),
		"instrument": _part(Vector2(18, -32), [_disc(18, -30, 15),
				_poly([5, -37, 31, -37, 21, -56, 15, -56]), _bar(18, -52, 18, -85, 6),
				_bar(20, -83, 5, -95, 7)]),
	}
	# Flute: black parasol over a small hood, long pipe held upright.
	_heroes["flute"] = {
		"leg_back": _leg(-9.0),
		"leg_front": _leg(4.0),
		"body": _part(Vector2(-2, -14), [_poly([-10, -54, 6, -54, 9, -36, 14, -12, -18, -12,
				-12, -34])]),
		"head": _part(Vector2(-2, -54), [_disc(-2, -62, 11), _poly([-12, -64, -20, -42,
				-7, -52])]),
		"prop": _part(Vector2(2, -46), [_poly([-30, -79, -28, -89, -19, -97, -6, -100, 7, -97,
				16, -89, 18, -79, 12, -84, 6, -79, 0, -84, -6, -79, -12, -84, -18, -79, -24, -84]),
				_bar(-6, -85, 3, -44, 4)]),
		"instrument": _part(Vector2(20, -40), [_bar(20, -70, 20, -20, 7), _bar(6, -60, 20, -68, 5),
				_poly([16, -23, 24, -23, 28, -13, 12, -13]), _disc(24, -56, 3.5),
				_disc(24, -46, 3.5), _disc(24, -36, 3.5), _bar(2, -44, 20, -40, 6)]),
	}
	# Cantor: poke bonnet, open hymn book held up, wreath on a staff.
	var wreath: Array = [_bar(-23, -80, -23, -4, 4)]
	wreath.append_array(_ring(-23, -88, 12, 6))
	_heroes["cantor"] = {
		"leg_back": _leg(-9.0),
		"leg_front": _leg(4.0),
		"body": _part(Vector2(-2, -12), [_poly([-9, -58, 7, -58, 10, -40, 16, -8, -19, -8,
				-12, -40])]),
		"head": _part(Vector2(-2, -57), [_poly([-12, -60, -15, -72, -11, -82, -3, -87, 7, -86,
				15, -80, 20, -69, 11, -72, 8, -62, 4, -56, -7, -56])]),
		"prop": _part(Vector2(-23, -44), wreath),
		"instrument": _part(Vector2(15, -48), [_poly([3, -63, 15, -55, 28, -63, 28, -46,
				15, -38, 3, -46]), _bar(0, -44, 15, -42, 6)]),
	}
