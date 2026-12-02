class_name Fight
extends RefCounted
## One fight: the band's line against a row of enemies, on the beat.
## Implements design/game-brief.md Features item 4 (story-004-fights).
##
## Each beat the line plays its column, then every living enemy counts down and
## attacks the front musician (through [method Line.take_hit]) when its cooldown
## ends. A Strike hits the front enemy, a Drain hits all, a Pluck hits the weakest
## (lowest HP, the front-most on a tie) and a stall delays every next attack.
## The fight is won when no enemy is left and lost when the line reports [signal Line.band_fell].
## The fight does not own the line, so the line carries over to the next fight.
##
## Usage:
## [codeblock]
## var fight := Fight.new(line, [wisp_def, wisp_def], 1.0, 1.0)
## fight.finished.connect(func(won: bool) -> void: pass)
## fight.on_beat(Conductor.beat_index)  # once per beat
## [/codeblock]

## An enemy took [param amount] damage (it may have just fallen).
signal enemy_hit(enemy: Enemy, amount: int)
## An enemy attacked the line for [param damage] before ward.
signal enemy_attacked(enemy: Enemy, damage: int)
## An enemy fell and has been removed from [member enemies].
signal enemy_fell(enemy: Enemy)
## The fight ended: [param won] true when every enemy fell. Emitted once.
signal finished(won: bool)

## Living enemies, front first.
var enemies: Array[Enemy] = []
## True once the fight has ended.
var is_over: bool = false

var _line: Line


## A living enemy with its scaled stats.
class Enemy extends RefCounted:
	var def: EnemyDef
	var hp: int
	var max_hp: int
	var damage: int
	## Beats until its next attack.
	var cooldown: int

	func _init(enemy_def: EnemyDef, hp_mult: float, dmg_mult: float, start_cooldown: int) -> void:
		def = enemy_def
		max_hp = roundi(enemy_def.max_hp * hp_mult)
		hp = max_hp
		damage = roundi(enemy_def.damage * dmg_mult)
		cooldown = start_cooldown


## Starts a fight of [param defs] (front first) against [param line], scaling HP by
## [param hp_mult] and damage by [param dmg_mult]. The first attacks are staggered:
## enemy i first attacks after [code]period + i % period[/code] beats.
func _init(line: Line, defs: Array[EnemyDef], hp_mult: float, dmg_mult: float) -> void:
	_line = line
	for i in defs.size():
		enemies.append(Enemy.new(defs[i], hp_mult, dmg_mult, defs[i].period + i % defs[i].period))
	_line.clear_echo()
	_line.damage_dealt.connect(_on_damage_dealt)
	_line.weakest_damage_dealt.connect(_on_weakest_damage_dealt)
	_line.stall_dealt.connect(_on_stall_dealt)
	_line.band_fell.connect(_on_band_fell)


## Advances one beat: the band plays [param beat_index], then the enemies act.
## Example: [code]fight.on_beat(Conductor.beat_index)[/code]
func on_beat(beat_index: int) -> void:
	if is_over:
		return
	_line.play_beat(beat_index)
	for enemy in enemies.duplicate():
		if is_over:
			return
		enemy.cooldown -= 1
		if enemy.cooldown <= 0:
			enemy.cooldown = enemy.def.period
			enemy_attacked.emit(enemy, enemy.damage)
			_line.take_hit(enemy.damage)


func _on_damage_dealt(amount: int, to_all: bool) -> void:
	if is_over or enemies.is_empty():
		return
	var targets: Array[Enemy] = enemies.duplicate()
	if not to_all:
		targets = [enemies[0]]
	for enemy in targets:
		_damage_enemy(enemy, amount)
	if enemies.is_empty():
		_finish(true)


func _on_weakest_damage_dealt(amount: int) -> void:
	if is_over or enemies.is_empty():
		return
	var weakest: Enemy = enemies[0]
	for enemy in enemies:
		if enemy.hp < weakest.hp:
			weakest = enemy
	_damage_enemy(weakest, amount)
	if enemies.is_empty():
		_finish(true)


func _on_stall_dealt(beats: int) -> void:
	if is_over:
		return
	for enemy in enemies:
		enemy.cooldown += beats


func _damage_enemy(enemy: Enemy, amount: int) -> void:
	enemy.hp -= amount
	enemy_hit.emit(enemy, amount)
	if enemy.hp <= 0:
		enemies.erase(enemy)
		enemy_fell.emit(enemy)


func _on_band_fell() -> void:
	_finish(false)


func _finish(won: bool) -> void:
	if is_over:
		return
	is_over = true
	_line.damage_dealt.disconnect(_on_damage_dealt)
	_line.weakest_damage_dealt.disconnect(_on_weakest_damage_dealt)
	_line.stall_dealt.disconnect(_on_stall_dealt)
	_line.band_fell.disconnect(_on_band_fell)
	finished.emit(won)
