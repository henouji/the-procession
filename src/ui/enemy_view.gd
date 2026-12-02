class_name EnemyView
extends Node2D
## Draws the enemies (wide, low, jagged, facing left, Ink with Bruise Crimson, never
## lit: art bible sections 4 and 7), their HP bars, the band's HP bars and ward, and
## the fight title. Reads the fight and the line; it never changes either.
## Implements design/game-brief.md Features item 4 (story-004-fights).
##
## Usage:
## [codeblock]
## var view := EnemyView.new()
## add_child(view)
## view.bind(run, Conductor.get_beat_length())
## [/codeblock]

const JAGGED_POINTS: int = 9

var _run: RunState
var _beat: float = 0.5
var _cfg: Dictionary = {}
var _line_cfg: Dictionary = {}
var _text: Dictionary = {}
var _hurt: Dictionary = {}    # Enemy -> seconds since hit
var _lunge: Dictionary = {}   # Enemy -> seconds since attack


## Starts drawing [param run]'s current fight and line, following each new fight and
## run. [param beat_length] is seconds per beat (Conductor.get_beat_length()).
func bind(run: RunState, beat_length: float) -> void:
	_run = run
	_beat = beat_length
	var file: FileAccess = FileAccess.open("res://data/config.json", FileAccess.READ)
	assert(file != null, "EnemyView: missing config")
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["enemy_view"]
	_line_cfg = data["line_view"]
	_text = data["run"]["text"]
	run.fight_started.connect(_on_fight_started)


func _process(delta: float) -> void:
	for table: Dictionary in [_hurt, _lunge]:
		for enemy: Fight.Enemy in table.keys():
			table[enemy] += delta
	queue_redraw()


func _draw() -> void:
	if _run == null or _run.fight == null:
		return
	_draw_enemies()
	_draw_band_bars()
	_draw_hud()


func _on_fight_started(fight: Fight, _index: int, _name: String) -> void:
	_hurt.clear()
	_lunge.clear()
	fight.enemy_hit.connect(func(enemy: Fight.Enemy, _amount: int) -> void: _hurt[enemy] = 0.0)
	fight.enemy_attacked.connect(func(enemy: Fight.Enemy, _damage: int) -> void: _lunge[enemy] = 0.0)


func _draw_enemies() -> void:
	var colour_body := Color(_cfg["body"])
	var x: float = float(_cfg["first_x"])
	var previous_width: float = 0.0
	for i in _run.fight.enemies.size():
		var enemy: Fight.Enemy = _run.fight.enemies[i]
		var w: float = enemy.def.width
		var h: float = enemy.def.height
		if i > 0:
			x += (previous_width + w) * 0.5 + float(_cfg["gap_px"])
		previous_width = w
		var foot := Vector2(x - _lunge_offset(enemy), float(_cfg["ground_y"]))
		var body: Color = colour_body.lerp(Color(_cfg["hurt_flash"]), _hurt_amount(enemy))
		var points := PackedVector2Array([foot + Vector2(-w * 0.5, 0.0)])
		for k in JAGGED_POINTS + 1:
			var px: float = -w * 0.5 + w * float(k) / JAGGED_POINTS
			var py: float = -h * (0.6 + 0.4 * (0.5 + 0.5 * sin(k * 2.3))) if k % 2 == 0 else -h * 0.55
			points.append(foot + Vector2(px, py))
		points.append(foot + Vector2(w * 0.5, 0.0))
		draw_colored_polygon(points, body)
		draw_polyline(points, Color(_cfg["outline"]), float(_cfg["outline_px"]))
		# Eyes on the left: enemies face left.
		var eye := Color(_cfg["eye"])
		draw_circle(foot + Vector2(-w * 0.28, -h * 0.4), float(_cfg["eye_px"]), eye)
		draw_circle(foot + Vector2(-w * 0.15, -h * 0.4), float(_cfg["eye_px"]), eye)
		var bar_pos: Vector2 = foot + Vector2(-w * 0.5, float(_cfg["hp_bar_gap"]))
		_draw_bar(bar_pos, w, float(_cfg["hp_bar_h"]), float(enemy.hp) / enemy.max_hp,
				Color(_cfg["hp_bar_fill"]), Color(_cfg["hp_bar_back"]), Color(_cfg["hp_bar_line"]))


func _draw_band_bars() -> void:
	var line: Line = _run.line
	for column in line.column_count():
		var hero: HeroDef = line.get_ground(column)
		if hero == null:
			continue
		var centre_x: float = float(_line_cfg["first_column_x"]) + column * float(_line_cfg["column_spacing"])
		var width: float = float(_cfg["band_bar_w"])
		_draw_bar(Vector2(centre_x - width * 0.5, float(_line_cfg["ground_y"]) + float(_cfg["band_bar_gap"])),
				width, float(_cfg["band_bar_h"]), float(line.get_ground_hp(column)) / hero.max_hp,
				Color(_cfg["band_bar_fill"]), Color(_cfg["band_bar_back"]), Color(_cfg["hp_bar_line"]))


func _draw_hud() -> void:
	var title: String = _text["fight_title"] % [_run.fight_index + 1, _run.fight_count(), _run.fight_name()]
	_draw_text(title, Vector2(float(_cfg["title_x"]), float(_cfg["title_y"])), int(_cfg["title_size"]))
	_draw_text(_text["ward"] % _run.line.ward,
			Vector2(float(_cfg["title_x"]), float(_cfg["ward_y"])), int(_cfg["ward_size"]))


func _draw_text(text: String, at: Vector2, size: int) -> void:
	var font: Font = ThemeDB.fallback_font
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size,
			int(_cfg["text_outline_px"]), Color(_cfg["text_outline"]))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(_cfg["text_colour"]))


func _draw_bar(at: Vector2, width: float, height: float, fraction: float, fill: Color,
		back: Color, line_colour: Color) -> void:
	draw_rect(Rect2(at, Vector2(width, height)), back)
	draw_rect(Rect2(at, Vector2(width * clampf(fraction, 0.0, 1.0), height)), fill)
	draw_rect(Rect2(at, Vector2(width, height)), line_colour, false, 1.0)


## 1 at the moment of a hit, falling to 0 over the hurt time.
func _hurt_amount(enemy: Fight.Enemy) -> float:
	if not _hurt.has(enemy):
		return 0.0
	return 1.0 - clampf(_hurt[enemy] / (float(_cfg["hurt_beats"]) * _beat), 0.0, 1.0)


## How far left the enemy has lunged: a single out-and-back over the lunge time.
func _lunge_offset(enemy: Fight.Enemy) -> float:
	if not _lunge.has(enemy):
		return 0.0
	var t: float = clampf(_lunge[enemy] / (float(_cfg["lunge_beats"]) * _beat), 0.0, 1.0)
	return sin(PI * t) * float(_cfg["lunge_px"])
