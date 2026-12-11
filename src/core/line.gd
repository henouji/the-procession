class_name Line
extends RefCounted
## The band's line: one hero stack per beat, with shared health for every duplicate.
## Implements design/game-brief.md Core loop and Your systems: The Line (story 019).
##
## A fallen stack leaves a rest: the column stays, the bar never shortens. Duplicates
## increase health but never add actions.
##
## Usage:
## [codeblock]
## var line := Line.new(Conductor.beats_per_bar)
## line.place(0, preload("res://data/heroes/drummer.tres"))
## line.add_duplicate(0, preload("res://data/heroes/drummer.tres"))
## line.connect_to(Conductor)
## line.take_hit(5)
## [/codeblock]

## A musician acted on its beat. [param column] is its column.
signal hero_acted(column: int, hero: HeroDef)
## A column acted; the third argument remains false for compatibility.
signal musician_played(column: int, hero: HeroDef, is_stacked: bool)
## A Strike or Drain landed. The fight applies it: [param to_all] false means the front enemy.
signal damage_dealt(amount: int, to_all: bool)
## A Pluck landed. The fight applies it to the weakest enemy.
signal weakest_damage_dealt(amount: int)
## Every enemy's next attack must come [param beats] later. The fight applies it.
signal stall_dealt(beats: int)
## A hero stack fell; its column is now a rest.
signal musician_fell(column: int, hero: HeroDef)
## The last active hero stack fell; the fight is lost. Emitted once.
signal band_fell

const CONFIG_PATH: String = "res://data/config.json"
## Maximum supported beat columns in one band.
const MAX_COLUMNS: int = 4

## Current ward; absorbs enemy damage before any musician.
var ward: int = 0
## Maximum ward (from config).
var ward_cap: int = 0
## Multiplies musician solos and chord effects. The [Baton] raises it for one bar;
## enemy damage, camp healing and the ward cap are not affected.
var effect_scale: int = 1

var _columns: Array[HeroColumn] = []
var _has_fallen: bool = false
var _echo_pending: bool = false


## One active hero and all matching duplicates in a column.
class HeroColumn extends RefCounted:
	var def: HeroDef
	var count: int
	var hp: int
	var max_hp: int

	func _init(hero: HeroDef) -> void:
		def = hero
		count = 1
		hp = hero.max_hp
		max_hp = hero.max_hp


## Creates an empty line of [param columns] columns (the beats per bar).
## [param configured_ward_cap] allows tests to supply config without file access.
func _init(columns: int, configured_ward_cap: int = -1) -> void:
	assert(columns > 0 and columns <= MAX_COLUMNS,
			"Line: column count must be between 1 and %d" % MAX_COLUMNS)
	_columns.resize(columns)
	if configured_ward_cap >= 0:
		ward_cap = configured_ward_cap
	else:
		var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		assert(file != null, "Line: missing %s" % CONFIG_PATH)
		var data: Dictionary = JSON.parse_string(file.get_as_text())
		ward_cap = int(data["line"]["ward_cap"])


## Number of columns (equals beats per bar, whatever the casualties).
func column_count() -> int:
	return _columns.size()


## Replaces [param column] with a fresh stack of [param hero]. The optional
## [param stacked] argument is retained for existing callers; when true and the
## same hero is already there, it adds a duplicate. Example: [code]line.place(2, bell_def)[/code]
func place(column: int, hero: HeroDef, stacked: bool = false) -> void:
	assert(column >= 0 and column < _columns.size(), "Line: column is out of range")
	if stacked and _columns[column] != null and _columns[column].def.id == hero.id:
		add_duplicate(column, hero)
	else:
		_columns[column] = HeroColumn.new(hero)


## The hero definition at [param column], or null for a rest.
## Example: [code]var hero: HeroDef = line.get_hero(0)[/code]
func get_hero(column: int) -> HeroDef:
	return _columns[column].def if _columns[column] != null else null


## The ground musician's definition at [param column], retained as a compatibility alias.
func get_ground(column: int) -> HeroDef:
	return get_hero(column)


## The former back-row slot is always empty; duplicates now share one column.
func get_stacked(column: int) -> HeroDef:
	return null


## Current shared hit points at [param column]; 0 for a rest.
## Example: [code]var hp: int = line.get_current_hp(0)[/code]
func get_current_hp(column: int) -> int:
	return _columns[column].hp if _columns[column] != null else 0


## Maximum shared hit points at [param column]; 0 for a rest.
## Example: [code]var max_hp: int = line.get_max_hp(0)[/code]
func get_max_hp(column: int) -> int:
	return _columns[column].max_hp if _columns[column] != null else 0


## Number of matching heroes in [param column]; 0 for a rest.
## Example: [code]var copies: int = line.get_stack_count(0)[/code]
func get_stack_count(column: int) -> int:
	return _columns[column].count if _columns[column] != null else 0


## Current shared hit points at [param column]; retained as a compatibility alias.
func get_ground_hp(column: int) -> int:
	return get_current_hp(column)


## The former back-row slot has no separate health pool.
func get_stacked_hp(column: int) -> int:
	return 0


## Adds [param hero]'s base health to a matching column. Returns false if the
## column is empty or contains another hero. Example: [code]line.add_duplicate(0, drummer)[/code]
func add_duplicate(column: int, hero: HeroDef) -> bool:
	if column < 0 or column >= _columns.size() or _columns[column] == null:
		return false
	var stack: HeroColumn = _columns[column]
	if stack.def.id != hero.id:
		return false
	stack.count += 1
	stack.hp += stack.def.max_hp
	stack.max_hp += stack.def.max_hp
	return true


## Finds [param hero_id]'s active column, or -1 if it is not in the line.
## Example: [code]var column: int = line.find_hero_column("drummer")[/code]
func find_hero_column(hero_id: String) -> int:
	for column in _columns.size():
		if _columns[column] != null and _columns[column].def.id == hero_id:
			return column
	return -1


## Returns the first rest, or -1 if every column is occupied.
## Example: [code]var rest: int = line.first_rest_column()[/code]
func first_rest_column() -> int:
	for column in _columns.size():
		if _columns[column] == null:
			return column
	return -1


## Replaces [param column] with a fresh one-hero stack.
## Example: [code]line.replace_column(0, lute_def)[/code]
func replace_column(column: int, hero: HeroDef) -> bool:
	if column < 0 or column >= _columns.size():
		return false
	_columns[column] = HeroColumn.new(hero)
	return true


## True when [param column] is a silent rest.
func is_rest(column: int) -> bool:
	return _columns[column] == null


## True once the whole band has fallen.
func is_defeated() -> bool:
	return _has_fallen


## Swaps two whole columns, preserving each stack and shared health. Either may be
## empty. Returns false for the same, out-of-range, or two empty columns.
## Example: [code]line.swap_columns(0, 2)[/code]
func swap_columns(column_a: int, column_b: int) -> bool:
	if column_a < 0 or column_b < 0 or column_a >= _columns.size() or column_b >= _columns.size():
		return false
	if column_a == column_b:
		return false
	if _columns[column_a] == null and _columns[column_b] == null:
		return false
	var held: HeroColumn = _columns[column_a]
	_columns[column_a] = _columns[column_b]
	_columns[column_b] = held
	return true


## Compatibility wrapper: slot rows now identify the same whole hero column.
func swap_slots(column_a: int, _stacked_a: bool, column_b: int, _stacked_b: bool) -> bool:
	return swap_columns(column_a, column_b)


## Plays the column for [param beat_index] once. A rest is silent. After an Echo
## hero, the next column performs its solo twice; signals still fire only once.
func play_beat(beat_index: int) -> void:
	if _has_fallen:
		return
	# Echo never carries across a rest or into the next bar.
	if beat_index == 0 or _columns[beat_index] == null:
		clear_echo()
	var times: int = 2 if _echo_pending else 1
	clear_echo()
	var stack: HeroColumn = _columns[beat_index]
	if stack == null:
		return
	_act(beat_index, stack.def, times)
	if stack.def.action == HeroDef.Action.ECHO:
		_echo_pending = true


## Drops a pending Echo. A new fight calls this. Example: [code]line.clear_echo()[/code]
func clear_echo() -> void:
	_echo_pending = false


## Emits [signal stall_dealt]: enemies attack [param beats] later.
## Example: [code]line.stall_enemies(1)[/code]
func stall_enemies(beats: int) -> void:
	stall_dealt.emit(beats)


## Plays a column on every [signal Conductor.beat_hit]. [param conductor] is the
## beat clock node.
func connect_to(conductor: Node) -> void:
	conductor.beat_hit.connect(
			func(_bar: int, beat_index: int, _is_downbeat: bool) -> void: play_beat(beat_index))


## An enemy hit: ward absorbs first, the rest lands on the front hero stack. If
## shared health reaches zero, the entire column becomes a rest.
## Example: [code]line.take_hit(16)[/code]
func take_hit(damage: int) -> void:
	var column: int = _front_column()
	if _has_fallen or column == -1:
		return
	var incoming: int = maxi(0, damage)
	var absorbed: int = mini(ward, incoming)
	ward -= absorbed
	var target: HeroColumn = _columns[column]
	target.hp -= incoming - absorbed
	if target.hp > 0:
		return
	musician_fell.emit(column, target.def)
	_columns[column] = null
	if _front_column() == -1:
		_has_fallen = true
		band_fell.emit()


## Front hero column: the highest column with a living hero
## musician, or -1 when none remain.
func _front_column() -> int:
	for column in range(_columns.size() - 1, -1, -1):
		if _columns[column] != null:
			return column
	return -1


## Adds [param amount] ward, up to the cap. Example: [code]line.add_ward(7)[/code]
func add_ward(amount: int) -> void:
	ward = mini(ward_cap, ward + amount)


## Heals every living stack by [param amount], up to its shared maximum health.
func heal_all(amount: int) -> void:
	for stack: HeroColumn in _columns:
		if stack != null:
			stack.hp = mini(stack.max_hp, stack.hp + amount)


## Emits [signal damage_dealt] for an effect that is not a musician's own action,
## such as a chord. [param to_all] false means the front enemy.
func deal_damage(amount: int, to_all: bool) -> void:
	damage_dealt.emit(amount, to_all)


func _act(column: int, def: HeroDef, times: int) -> void:
	for _i in times:
		_solo(def)
	musician_played.emit(column, def, false)
	hero_acted.emit(column, def)


func _solo(def: HeroDef) -> void:
	var power: int = def.power * effect_scale
	match def.action:
		HeroDef.Action.GUARD:
			ward = mini(ward_cap, ward + power)
		HeroDef.Action.STRIKE:
			damage_dealt.emit(power, false)
		HeroDef.Action.MEND:
			_mend_most_wounded(power)
		HeroDef.Action.DRAIN:
			damage_dealt.emit(power, true)
		HeroDef.Action.PLUCK:
			weakest_damage_dealt.emit(power)
		HeroDef.Action.HYMN:
			_heal_front(power)
		HeroDef.Action.ECHO:
			pass  # handled by play_beat


func _heal_front(amount: int) -> void:
	var column: int = _front_column()
	if column != -1:
		var stack: HeroColumn = _columns[column]
		stack.hp = mini(stack.max_hp, stack.hp + amount)


func _mend_most_wounded(amount: int) -> void:
	var best: HeroColumn = null
	var best_ratio: float = 1.0
	for stack: HeroColumn in _columns:
		if stack == null:
			continue
		var ratio: float = float(stack.hp) / stack.max_hp
		if ratio < best_ratio:
			best_ratio = ratio
			best = stack
	if best != null:
		best.hp = mini(best.max_hp, best.hp + amount)
