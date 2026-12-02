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
const CRESCENT_POINTS: int = 14  # segments per arc
const CRESCENT_BITE_X: float = 0.55  # centre of the biting circle, as a fraction of radius
const CRESCENT_BITE_R: float = 0.8  # radius of the biting circle, as a fraction of radius
const STAR_POINTS: int = 5
const STAR_INNER: float = 0.45  # inner vertex radius of the star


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
		HeroDef.GlyphShape.CRESCENT:
			# A unit disc with a second circle bitten out of its right side.
			var meet_x: float = (1.0 - CRESCENT_BITE_R * CRESCENT_BITE_R
					+ CRESCENT_BITE_X * CRESCENT_BITE_X) / (2.0 * CRESCENT_BITE_X)
			var meet_y: float = sqrt(1.0 - meet_x * meet_x)
			var outer: float = atan2(meet_y, meet_x)
			var inner: float = atan2(meet_y, meet_x - CRESCENT_BITE_X)
			for i in CRESCENT_POINTS + 1:
				var t: float = lerpf(outer, TAU - outer, float(i) / CRESCENT_POINTS)
				points.append(Vector2(cos(t), sin(t)))
			for i in range(1, CRESCENT_POINTS):
				var t: float = lerpf(TAU - inner, inner, float(i) / CRESCENT_POINTS)
				points.append(Vector2(CRESCENT_BITE_X, 0.0)
						+ Vector2(cos(t), sin(t)) * CRESCENT_BITE_R)
		HeroDef.GlyphShape.STAR:
			for i in STAR_POINTS * 2:
				var t: float = -PI * 0.5 + PI * i / STAR_POINTS
				points.append(Vector2(cos(t), sin(t)) * (1.0 if i % 2 == 0 else STAR_INNER))
		_:
			for i in CIRCLE_POINTS:
				var t: float = TAU * i / CIRCLE_POINTS
				points.append(Vector2(cos(t), sin(t)))
	for i in points.size():
		points[i] = centre + points[i] * radius
	return points


## The glyph enlarged by [param grow] pixels, for halos and keylines. Scaling works
## for every shape but the crescent, whose centre lies outside it, so that one is
## offset outward instead. Example: [code]NoteGlyph.grown(hero.shape, at, 16.0, 3.0)[/code]
static func grown(shape: HeroDef.GlyphShape, centre: Vector2, radius: float,
		grow: float) -> PackedVector2Array:
	if shape != HeroDef.GlyphShape.CRESCENT:
		return polygon(shape, centre, radius + grow)
	# A wide offset can close the horns and leave a hole: keep the largest outline.
	var best := PackedVector2Array()
	var best_area: float = 0.0
	for part: PackedVector2Array in Geometry2D.offset_polygon(
			polygon(shape, centre, radius), grow, Geometry2D.JOIN_ROUND):
		var bounds := Rect2(part[0], Vector2.ZERO)
		for point in part:
			bounds = bounds.expand(point)
		if bounds.get_area() > best_area:
			best_area = bounds.get_area()
			best = part
	return best
