class_name ChordPopup
extends Node2D
## The banner that names a chord: both musicians' note glyphs, each in its hue,
## then the chord name in Bone display serif, on a swallowtail ribbon (art bible
## sections 4 and 7). Lives for a set time, drifts up, fades out at the end, then
## frees itself. Implements design/game-brief.md Features item 3
## (story-003-harmony-table): the popup teaches which pair made the chord.
##
## Usage:
## [codeblock]
## var popup := ChordPopup.new()
## add_child(popup)
## popup.show_chord(pair, viol_def, drummer_def, Vector2(400, 200), 2.25, 0.25, 16.0,
##         30, 0.55, stationery_cfg, Stationery.display_font(stationery_cfg))
## [/codeblock]

const PADDING: float = 0.6  # plate padding as a fraction of the text height

## Seconds this popup has been alive.
var age: float = 0.0
## Size of the ribbon, for keeping popups clear of each other.
var ribbon_size: Vector2 = Vector2.ZERO

var _first: HeroDef
var _second: HeroDef
var _name: String = ""
var _style: Dictionary = {}
var _typeface: Font
var _life: float = 1.0
var _fade: float = 0.25
var _rise_speed: float = 0.0
var _font_size: int = 30
var _glyph_radius: float = 15.0
var _size: Vector2 = Vector2.ZERO  # of the content


## Starts the popup at [param center]. [param first] and [param second] are the two
## musicians in the order they played. It lasts [param life] seconds, fading over
## the last [param fade] seconds, rising [param rise_px] pixels in total.
## Each glyph's radius is [param glyph_scale] times [param font_size].
## [param style] is the [code]stationery[/code] config and [param typeface] its
## display font.
func show_chord(pair: HarmonyPair, first: HeroDef, second: HeroDef, center: Vector2,
		life: float, fade: float, rise_px: float, font_size: int, glyph_scale: float,
		style: Dictionary, typeface: Font) -> void:
	position = center
	_life = life
	_fade = fade
	_rise_speed = rise_px / life
	_font_size = font_size
	_glyph_radius = font_size * glyph_scale
	_style = style
	_typeface = typeface
	_first = first
	_second = second
	_name = "  " + pair.display_name
	_size = Vector2(_glyph_radius * 4.0 + _text_width(" + ") + _text_width(_name),
			maxf(_typeface.get_height(_font_size), _glyph_radius * 2.0))
	var pad: float = _size.y * PADDING
	ribbon_size = _size + Vector2(pad * 2.0, pad)
	queue_redraw()


## True until the popup starts to fade.
func is_held() -> bool:
	return age < _life - _fade


func _process(delta: float) -> void:
	age += delta
	position.y -= _rise_speed * delta
	modulate.a = clampf((_life - age) / _fade, 0.0, 1.0)
	if age >= _life:
		queue_free()


func _draw() -> void:
	Stationery.draw_ribbon(self, Rect2(-ribbon_size * 0.5, ribbon_size),
			_size.y * PADDING * 0.8, _style)
	var bone := Color(_style["bone"])
	var x: float = -_size.x * 0.5
	draw_colored_polygon(NoteGlyph.polygon(_first.shape,
			Vector2(x + _glyph_radius, 0.0), _glyph_radius), _first.color)
	x += _glyph_radius * 2.0
	x = _draw_text(" + ", x, bone)
	draw_colored_polygon(NoteGlyph.polygon(_second.shape,
			Vector2(x + _glyph_radius, 0.0), _glyph_radius), _second.color)
	x += _glyph_radius * 2.0
	_draw_text(_name, x, bone)


## Draws [param text] vertically centred with its left edge at [param x]; returns the right edge.
func _draw_text(text: String, x: float, colour: Color) -> float:
	var baseline: float = -_typeface.get_height(_font_size) * 0.5 \
			+ _typeface.get_ascent(_font_size)
	draw_string(_typeface, Vector2(x, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			_font_size, colour)
	return x + _text_width(text)


func _text_width(text: String) -> float:
	return _typeface.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size).x
