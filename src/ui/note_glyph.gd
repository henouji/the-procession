class_name NoteGlyph
extends RefCounted
## Plain geometric outlines for the note glyphs (art bible section 4), shared by
## LineView and ChordPopup. Every outline is centred on the given point and fits
## inside [param radius].

const CIRCLE_POINTS: int = 20
const HEART_POINTS: int = 24
const CROSS_ARM: float = 0.34  # cross arm half-width as a fraction of radius
const TRIANGLE_BASE_Y: float = 0.5  # triangle base height; centroid sits at the centre
const TRIANGLE_HALF_BASE: float = 0.87


## Returns the outline of [param shape] around [param centre], within [param radius].
static func polygon(shape: HeroDef.GlyphShape, centre: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	match shape:
		HeroDef.GlyphShape.TRIANGLE:
			points = PackedVector2Array([Vector2(0.0, -1.0),
					Vector2(TRIANGLE_HALF_BASE, TRIANGLE_BASE_Y),
					Vector2(-TRIANGLE_HALF_BASE, TRIANGLE_BASE_Y)])
		HeroDef.GlyphShape.DIAMOND:
			points = PackedVector2Array([Vector2(0.0, -1.0), Vector2(1.0, 0.0),
					Vector2(0.0, 1.0), Vector2(-1.0, 0.0)])
		HeroDef.GlyphShape.CROSS:
			var a: float = CROSS_ARM
			points = PackedVector2Array([Vector2(-a, -1.0), Vector2(a, -1.0), Vector2(a, -a),
					Vector2(1.0, -a), Vector2(1.0, a), Vector2(a, a), Vector2(a, 1.0),
					Vector2(-a, 1.0), Vector2(-a, a), Vector2(-1.0, a), Vector2(-1.0, -a),
					Vector2(-a, -a)])
		HeroDef.GlyphShape.HEART:
			# Classic parametric heart: x in [-16, 16], height -17..12 (up), recentred.
			for i in HEART_POINTS:
				var t: float = TAU * i / HEART_POINTS
				var x: float = 16.0 * pow(sin(t), 3.0)
				var up: float = 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
				points.append(Vector2(x, -(up + 2.5)) / 16.0)
		_:
			for i in CIRCLE_POINTS:
				var t: float = TAU * i / CIRCLE_POINTS
				points.append(Vector2(cos(t), sin(t)))
	for i in points.size():
		points[i] = centre + points[i] * radius
	return points
