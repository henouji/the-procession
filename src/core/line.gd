class_name Line
extends RefCounted
## The band's line: one column per beat, each holding a ground musician and
## optionally one stacked hero. Implements design/game-brief.md Features item 2
## and Goal & fail state (story-002-the-line).
##
## A fallen musician leaves a rest: the column stays, the bar never shortens.
## Chords (story 003), enemies (story 004) and reordering (story 005) are not here.
##
## Usage:
## [codeblock]
## var line := Line.new(Conductor.beats_per_bar)
## line.place(0, preload("res://data/heroes/drummer.tres"))
## line.place(0, preload("res://data/heroes/horn.tres"), true)
## line.connect_to(Conductor)
## line.take_hit(5)
## [/codeblock]

## A musician acted on its beat. [param column] is its column.
signal hero_acted(column: int, hero: HeroDef)
## A musician acted, with whether it is the stacked hero (the ground musician acts
## first in a column). Emitted just before [signal hero_acted]; chords listen to this.
signal musician_played(column: int, hero: HeroDef, is_stacked: bool)
## A Strike or Drain landed. The fight applies it: [param to_all] false means the front enemy.
signal damage_dealt(amount: int, to_all: bool)
## A Pluck landed. The fight applies it to the weakest enemy.
signal weakest_damage_dealt(amount: int)
## Every enemy's next attack must come [param beats] later. The fight applies it.
signal stall_dealt(beats: int)
## A ground musician fell; its column is now a rest or the stacked hero steps down.
signal musician_fell(column: int, hero: HeroDef)
## The stacked hero took the place of a fallen ground musician.
signal hero_stepped_down(column: int, hero: HeroDef)
## The last ground musician fell; the fight is lost. Emitted once.
signal band_fell

const CONFIG_PATH: String = "res://data/config.json"

## Current ward; absorbs enemy damage before any musician.
var ward: int = 0
## Maximum ward (from config).
var ward_cap: int = 0
## Multiplies musician solos and chord effects. The [Baton] raises it for one bar;
## enemy damage, camp healing and the ward cap are not affected.
var effect_scale: int = 1

var _ground: Array[Member] = []
var _stacked: Array[Member] = []
var _has_fallen: bool = false
var _echo_pending: bool = false


## A living musician in the line.
class Member extends RefCounted:
	var def: HeroDef
	var hp: int

	func _init(hero: HeroDef) -> void:
		def = hero
		hp = hero.max_hp


## Creates an empty line of [param columns] columns (the beats per bar).
func _init(columns: int) -> void:
	_ground.resize(columns)
	_stacked.resize(columns)
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "Line: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	ward_cap = int(data["line"]["ward_cap"])


## Number of columns (equals beats per bar, whatever the casualties).
func column_count() -> int:
	return _ground.size()


## Puts [param hero] into [param column], as the stacked hero when [param stacked]
## is true. Example: [code]line.place(2, bell_def)[/code]
func place(column: int, hero: HeroDef, stacked: bool = false) -> void:
	if stacked:
		_stacked[column] = Member.new(hero)
	else:
		_ground[column] = Member.new(hero)


## The ground musician's definition at [param column], or null for a rest.
func get_ground(column: int) -> HeroDef:
	return _ground[column].def if _ground[column] != null else null


## The stacked hero's definition at [param column], or null.
func get_stacked(column: int) -> HeroDef:
	return _stacked[column].def if _stacked[column] != null else null


## Current hit points of the ground musician at [param column]; 0 for a rest.
func get_ground_hp(column: int) -> int:
	return _ground[column].hp if _ground[column] != null else 0


## Current hit points of the stacked hero at [param column]; 0 when there is none.
func get_stacked_hp(column: int) -> int:
	return _stacked[column].hp if _stacked[column] != null else 0


## True when [param column] is a silent rest.
func is_rest(column: int) -> bool:
	return _ground[column] == null


## True once the whole band has fallen.
func is_defeated() -> bool:
	return _has_fallen


## Reorder command (story 005): swaps whatever occupies slot ([param column_a],
## [param stacked_a]) with slot ([param column_b], [param stacked_b]). Either slot
## may be empty, which moves the musician instead. Members keep their HP.
## Rules: ground<->ground, ground<->stacked and stacked<->stacked all swap;
## a stacked hero moved to an empty stacked slot leaves its old slot empty.
## A stacked hero never stays over a rest: any column left with a stacked hero and
## no ground musician has that hero step down to the ground (no event is emitted).
## Returns false (and changes nothing) when both slots are the same, out of range,
## or both empty. Example: [code]line.swap_slots(0, false, 2, true)[/code]
func swap_slots(column_a: int, stacked_a: bool, column_b: int, stacked_b: bool) -> bool:
	if column_a < 0 or column_b < 0 or column_a >= _ground.size() or column_b >= _ground.size():
		return false
	if column_a == column_b and stacked_a == stacked_b:
		return false
	var row_a: Array[Member] = _stacked if stacked_a else _ground
	var row_b: Array[Member] = _stacked if stacked_b else _ground
	if row_a[column_a] == null and row_b[column_b] == null:
		return false
	var held: Member = row_a[column_a]
	row_a[column_a] = row_b[column_b]
	row_b[column_b] = held
	for column in [column_a, column_b]:
		if _ground[column] == null and _stacked[column] != null:
			_ground[column] = _stacked[column]
			_stacked[column] = null
	return true


## Plays the column for [param beat_index]: the ground musician then the stacked
## hero act. A rest is silent. After a column holding an Echo musician, the next
## column performs its solos twice; the signals still fire once per musician, so a
## chord does not fire again. Example: [code]line.play_beat(0)[/code]
func play_beat(beat_index: int) -> void:
	if _has_fallen:
		return
	# Echo never carries across a rest or into the next bar.
	if beat_index == 0 or _ground[beat_index] == null:
		clear_echo()
	var times: int = 2 if _echo_pending else 1
	clear_echo()
	var members: Array[Member] = [_ground[beat_index], _stacked[beat_index]]
	for i in members.size():
		if members[i] != null:
			_act(beat_index, members[i], i == 1, times)
			if members[i].def.action == HeroDef.Action.ECHO:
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


## An enemy hit: ward absorbs first, the rest lands on the front ground musician.
## If it falls the stacked hero steps down, else the column becomes a rest.
## Example: [code]line.take_hit(16)[/code]
func take_hit(damage: int) -> void:
	var column: int = _front_column()
	if _has_fallen or column == -1:
		return
	var absorbed: int = mini(ward, damage)
	ward -= absorbed
	var target: Member = _ground[column]
	target.hp -= damage - absorbed
	if target.hp > 0:
		return
	musician_fell.emit(column, target.def)
	_ground[column] = _stacked[column]
	_stacked[column] = null
	if _ground[column] != null:
		hero_stepped_down.emit(column, _ground[column].def)
	elif _front_column() == -1:
		_has_fallen = true
		band_fell.emit()


## Front ground musician's column: the highest column with a living ground
## musician, or -1 when none remain.
func _front_column() -> int:
	for column in range(_ground.size() - 1, -1, -1):
		if _ground[column] != null:
			return column
	return -1


## Adds [param amount] ward, up to the cap. Example: [code]line.add_ward(7)[/code]
func add_ward(amount: int) -> void:
	ward = mini(ward_cap, ward + amount)


## Heals every living musician (ground and stacked) by [param amount], up to max HP.
func heal_all(amount: int) -> void:
	for column in _ground.size():
		for member: Member in [_ground[column], _stacked[column]]:
			if member != null:
				member.hp = mini(member.def.max_hp, member.hp + amount)


## Emits [signal damage_dealt] for an effect that is not a musician's own action,
## such as a chord. [param to_all] false means the front enemy.
func deal_damage(amount: int, to_all: bool) -> void:
	damage_dealt.emit(amount, to_all)


func _act(column: int, member: Member, is_stacked: bool, times: int) -> void:
	var def: HeroDef = member.def
	for _i in times:
		_solo(def)
	musician_played.emit(column, def, is_stacked)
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
		var member: Member = _ground[column]
		member.hp = mini(member.def.max_hp, member.hp + amount)


func _mend_most_wounded(amount: int) -> void:
	var best: Member = null
	var best_ratio: float = 1.0
	for column in _ground.size():
		for member: Member in [_ground[column], _stacked[column]]:
			if member == null:
				continue
			var ratio: float = float(member.hp) / member.def.max_hp
			if ratio < best_ratio:
				best_ratio = ratio
				best = member
	if best != null:
		best.hp = mini(best.def.max_hp, best.hp + amount)
