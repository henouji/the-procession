class_name EnemyView
extends Node2D
## Draws the enemies, their HP bars above them, and the card with the fight title
## and ward. With [code]style.enabled[/code] in data/config.json each kind is its
## own jagged blue-black [AnimalShapes] figure with a cold rim and glowing eyes,
## sized and placed by [code]style.enemies[/code] and [code]style.fight[/code]; the
## eye glow flares as the attack tell. Otherwise the old look: wide, low, jagged,
## facing left, flat Ink with no eyes, Bruise Crimson cracks as the attack tell
## (art bible sections 3 to 5).
## Reads the fight and the line; it never changes either.
## Implements design/game-brief.md Features item 4 (story-004-fights).
##
## Usage:
## [codeblock]
## var view := EnemyView.new()
## view.world = world_view   # optional: pulse with the frame
## add_child(view)
## view.bind(run, Conductor.get_beat_length())
## [/codeblock]

## The backdrop whose downbeat pulse the enemies follow; may be null.
var world: WorldView

var _run: RunState
var _beat: float = 0.5
var _cfg: Dictionary = {}
var _stationery: Dictionary = {}
var _text: Dictionary = {}
var _hurt: Dictionary = {}    # Enemy -> seconds since hit
var _lunge: Dictionary = {}   # Enemy -> seconds since attack
var _outlines: Dictionary = {}  # enemy id -> unit outline
var _cracks: Dictionary = {}    # enemy id -> unit crack polygons
var _look: Dictionary = {}
var _animal: bool = false


## Starts drawing [param run]'s current fight, following each new fight and run.
## [param beat_length] is seconds per beat (Conductor.get_beat_length()).
func bind(run: RunState, beat_length: float) -> void:
	_run = run
	_beat = beat_length
	var file: FileAccess = FileAccess.open("res://data/config.json", FileAccess.READ)
	assert(file != null, "EnemyView: missing config")
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["enemy_view"]
	_stationery = Stationery.section(data)
	_text = data["run"]["text"]
	_look = data["style"]
	_animal = bool(_look["enabled"])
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
	_draw_hud()


func _on_fight_started(fight: Fight, _index: int, _name: String) -> void:
	_hurt.clear()
	_lunge.clear()
	for enemy in fight.enemies:
		if _animal:
			break
		_outlines[enemy.def.id] = MournerShapes.enemy_outline(enemy.def.id)
		_cracks[enemy.def.id] = MournerShapes.enemy_cracks(enemy.def.id)
	fight.enemy_hit.connect(func(enemy: Fight.Enemy, _amount: int) -> void: _hurt[enemy] = 0.0)
	fight.enemy_attacked.connect(func(enemy: Fight.Enemy, _damage: int) -> void: _lunge[enemy] = 0.0)


func _draw_enemies() -> void:
	var colour_body := Color(_cfg["body"])
	var frame: Transform2D = world.frame_transform() if world != null else Transform2D.IDENTITY
	var layout: Dictionary = _look["fight"] if _animal else _cfg
	var x: float = float(layout["first_x"])
	var ground_y: float = float(_look["line_y"] if _animal else _cfg["ground_y"])
	var previous_width: float = 0.0
	for i in _run.fight.enemies.size():
		var enemy: Fight.Enemy = _run.fight.enemies[i]
		var w: float = enemy.def.width
		var h: float = enemy.def.height
		var lift: float = 0.0
		if _animal:
			var kind: Dictionary = _look["enemies"][enemy.def.id]
			w = float(kind["width"])
			h = float(kind["height"])
			lift = float(kind["lift"])
		if i > 0:
			x += (previous_width + w) * 0.5 + float(layout["gap_px"])
		previous_width = w
		var foot := Vector2(x - _lunge_offset(enemy), ground_y - lift)
		var telling: bool = not _run.fight.is_over and enemy.cooldown <= int(_cfg["tell_beats"])
		var place := Transform2D(0.0, foot)
		if telling:
			# Rears on its back foot, lifting the head toward the line.
			var heel: Vector2 = foot + Vector2(w * 0.4, 0.0)
			place = Transform2D(deg_to_rad(float(_cfg["tell_rear_deg"])), heel) \
					* Transform2D(0.0, -heel) * place
		if _animal:
			AnimalShapes.draw_enemy(self, enemy.def.id, frame * place, Vector2(w, h),
					_hurt_amount(enemy), telling, _look)
		else:
			draw_set_transform_matrix(frame * place * Transform2D(0.0, Vector2(w, h), 0.0,
					Vector2.ZERO))
			draw_colored_polygon(_outlines[enemy.def.id],
					colour_body.lerp(Color(_cfg["hurt_flash"]), _hurt_amount(enemy)))
			if telling:
				for crack: PackedVector2Array in _cracks[enemy.def.id]:
					draw_colored_polygon(crack, Color(_stationery["crimson"]))
		# The bar is UI: outside the frame's scale and the lunge's rear.
		draw_set_transform_matrix(Transform2D.IDENTITY)
		_draw_hp_bar(Vector2(foot.x, foot.y - h - float(_cfg["hp_bar_gap"])), w,
				float(enemy.hp) / enemy.max_hp)


## Crimson on an Ink card, its bottom edge centred at [param bottom_centre].
func _draw_hp_bar(bottom_centre: Vector2, width: float, fraction: float) -> void:
	var height: float = float(_cfg["hp_bar_h"])
	var border: float = float(_stationery["border_px"])
	var bar := Rect2(bottom_centre - Vector2(width * 0.5, height + border), Vector2(width, height))
	draw_rect(bar.grow(border), Color(_stationery["card_border"]))
	draw_rect(bar, Color(_stationery["ink"]))
	draw_rect(Rect2(bar.position, Vector2(width * clampf(fraction, 0.0, 1.0), height)),
			Color(_stationery["crimson"]))


func _draw_hud() -> void:
	var title: String = _text["fight_title"] % [_run.fight_index + 1, _run.fight_count(), _run.fight_name()]
	var ward: String = _text["ward"] % _run.line.ward
	var font: Font = ThemeDB.fallback_font
	var title_size: int = int(_cfg["title_size"])
	var ward_size: int = int(_cfg["ward_size"])
	var pad: float = float(_cfg["card_pad_px"])
	var at := Vector2(float(_cfg["title_x"]), float(_cfg["title_y"]))
	var width: float = maxf(
			font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x,
			font.get_string_size(ward, HORIZONTAL_ALIGNMENT_LEFT, -1, ward_size).x)
	var top: float = at.y - font.get_ascent(title_size) - pad * 0.5
	var card := Rect2(at.x - pad, top, width + pad * 2.0,
			float(_cfg["ward_y"]) + font.get_descent(ward_size) + pad * 0.5 - top)
	draw_style_box(Stationery.card(_stationery, card.size.y), card)
	var bone := Color(_stationery["bone"])
	draw_string(font, at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size, bone)
	draw_string(font, Vector2(at.x, float(_cfg["ward_y"])), ward, HORIZONTAL_ALIGNMENT_LEFT, -1,
			ward_size, bone)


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
