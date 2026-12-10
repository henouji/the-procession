class_name BatonFx
extends Node2D
## Draws the baton (one diagonal stroke: #FFF6E8 core and halo, Ink keyline; a dim
## ghost while charging), its charge pips and words on an Ink card, and holds the
## backdrop darker for the doubled bar. Also reads the tap. Implements design/game-brief.md Features
## item 5 and design/art/art-bible.md sections 3, 4 and 7 (story-007-baton-tap).
## Display and input only: a tap is requested through [signal tap_requested].
##
## Add it above the backdrop and below the figures. The darkening is drawn by
## [member world], which keeps its layers above their luma floor.
## One left press anywhere that no Control consumed is a tap. Touch arrives as the
## same press through Godot's default touch-to-mouse emulation, so screen-touch
## events are ignored here to avoid counting one touch twice.
##
## Usage:
## [codeblock]
## var fx := BatonFx.new()
## fx.world = world_view
## add_child(fx)
## fx.bind(run, Conductor)
## fx.tap_requested.connect(func() -> void: run.tap_baton())
## [/codeblock]

## The player tapped (any stage; the run decides whether it counts).
signal tap_requested

const CONFIG_PATH: String = "res://data/config.json"

## The backdrop held darker during the doubled bar; may be null.
var world: WorldView

var _run: RunState
var _conductor: Node
var _cfg: Dictionary = {}
var _text: Dictionary = {}
var _stationery: Dictionary = {}
var _since_beat: float = 0.0
var _since_tap: float = 0.0
var _dim: float = 0.0   # 0 normal sky, 1 fully held down for the doubled bar


## Starts drawing [param run]'s baton, timed by [param conductor] (the beat clock).
func bind(run: RunState, conductor: Node) -> void:
	_run = run
	_conductor = conductor
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "BatonFx: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["baton_view"]
	_stationery = Stationery.section(data)
	_text = _cfg["text"]
	conductor.beat_hit.connect(
			func(_bar: int, _beat_index: int, _is_downbeat: bool) -> void: _since_beat = 0.0)
	run.baton.state_changed.connect(func(state: Baton.State) -> void:
		if state == Baton.State.QUEUED:
			_since_tap = 0.0)


func _unhandled_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		tap_requested.emit()


func _process(delta: float) -> void:
	if _run == null:
		return
	_since_beat += delta
	_since_tap += delta
	var amplified: bool = _run.stage == RunState.Stage.FIGHT \
			and _run.baton.state == Baton.State.AMPLIFYING
	_dim = move_toward(_dim, 1.0 if amplified else 0.0, delta / _seconds("dim_ease_beats"))
	if world != null:
		world.dim = float(_cfg["dim_alpha"]) * _dim
	queue_redraw()


func _draw() -> void:
	if _run == null:
		return
	if _run.stage != RunState.Stage.FIGHT:
		return
	_draw_card()
	_draw_stroke()
	_draw_pips()
	_draw_words()


func _seconds(key: String) -> float:
	return float(_cfg[key]) * _conductor.get_beat_length()


## The stroke's angle above the horizontal, in degrees.
func _angle() -> float:
	var rest: float = float(_cfg["rest_deg"])
	var raised: float = float(_cfg["raised_deg"])
	var landed: float = float(_cfg["landed_deg"])
	var beat: float = _conductor.get_beat_length()
	match _run.baton.state:
		Baton.State.QUEUED:
			# Flicks up at the tap, then falls so that it lands on the downbeat.
			var up: float = lerpf(rest, raised, minf(1.0, _since_tap / _seconds("flick_beats")))
			var to_downbeat: float = (_conductor.beats_per_bar - _conductor.beat_index) * beat \
					- _since_beat
			var fall: float = 1.0 - clampf(to_downbeat / _seconds("land_beats"), 0.0, 1.0)
			return lerpf(up, landed, fall)
		Baton.State.AMPLIFYING:
			# Conducts: down on each beat, up between them.
			return lerpf(landed, rest, sin(PI * clampf(_since_beat / beat, 0.0, 1.0)))
	return rest


func _draw_stroke() -> void:
	var length: float = float(_cfg["length"])
	var rest := Vector2.from_angle(-deg_to_rad(float(_cfg["rest_deg"])))
	# The grip stays put; at rest the stroke is centred on (x, y).
	var grip: Vector2 = Vector2(float(_cfg["x"]), float(_cfg["y"])) - rest * length * 0.5
	var direction := Vector2.from_angle(-deg_to_rad(_angle()))
	var tip: Vector2 = grip + direction * length
	var side: Vector2 = direction.orthogonal()
	var grip_half: float = float(_cfg["grip_width"]) * 0.5
	var tip_half: float = float(_cfg["tip_width"]) * 0.5
	var core := PackedVector2Array([grip + side * grip_half, tip + side * tip_half,
			tip - side * tip_half, grip - side * grip_half])
	var colour := Color(_cfg["colour"])
	if _run.baton.state == Baton.State.CHARGING:
		_draw_grown(core, float(_cfg["keyline_px"]),
				Color(LineView.INK, float(_cfg["ghost_alpha"])))
		draw_colored_polygon(core, Color(colour, float(_cfg["ghost_alpha"])))
		return
	var halo_px: float = float(_cfg["fired_halo_px" if _run.baton.state == Baton.State.AMPLIFYING
			else "halo_px"])
	_draw_grown(core, float(_cfg["keyline_px"]) + halo_px,
			Color(colour, float(_cfg["halo_alpha"])))
	_draw_grown(core, float(_cfg["keyline_px"]), LineView.INK)
	draw_colored_polygon(core, colour)


func _draw_grown(outline: PackedVector2Array, grow: float, colour: Color) -> void:
	for part: PackedVector2Array in Geometry2D.offset_polygon(outline, grow, Geometry2D.JOIN_ROUND):
		draw_colored_polygon(part, colour)


## The Ink card behind the charge bars and words; the stroke is drawn over it.
func _draw_card() -> void:
	var width: float = float(_cfg["card_w"])
	var top: float = float(_cfg["card_y"])
	var card := Rect2(float(_cfg["x"]) - width * 0.5, top, width, float(_cfg["card_h"]))
	draw_style_box(Stationery.card(_stationery, card.size.y), card)


## One flat Brass bar per chord needed; filled bars are chords collected.
func _draw_pips() -> void:
	var count: int = _run.baton.chords_to_charge
	var size := Vector2(float(_cfg["pip_w"]), float(_cfg["pip_h"]))
	var gap: float = float(_cfg["pip_gap"])
	var x: float = float(_cfg["x"]) - (count * size.x + (count - 1) * gap) * 0.5
	for i in count:
		var rect := Rect2(Vector2(x + i * (size.x + gap), float(_cfg["pip_y"])), size)
		draw_rect(rect.grow(float(_cfg["keyline_px"])), LineView.INK)
		if i < _run.baton.charge:
			draw_rect(rect, Color(_cfg["pip_fill"]))
		# Bone frame, so an empty bar shows on the Ink card.
		draw_rect(rect, Color(_stationery["bone"]), false, float(_cfg["pip_outline_px"]))


func _draw_words() -> void:
	var words: String = ""
	var font_size: int = int(_cfg["label_size"])
	match _run.baton.state:
		Baton.State.CHARGING:
			words = _text["charging"] % [_run.baton.charge, _run.baton.chords_to_charge]
		Baton.State.READY:
			words = _text["ready"]
		Baton.State.QUEUED:
			words = _text["queued"]
		Baton.State.AMPLIFYING:
			words = _text["amplified"] % _run.baton.multiplier
			font_size = int(_cfg["amplified_label_size"])
	var font: Font = ThemeDB.fallback_font
	var width: float = float(_cfg["label_w"])
	var at := Vector2(float(_cfg["x"]) - width * 0.5, float(_cfg["label_y"]))
	draw_string(font, at, words, HORIZONTAL_ALIGNMENT_CENTER, width, font_size,
			Color(_stationery["bone"]))
