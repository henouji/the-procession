class_name HarmonyTable
extends RefCounted
## The harmony table: which unordered pairs of musicians make a chord, and the
## detection that fires one. Implements design/game-brief.md Features item 3
## (story-003-harmony-table).
##
## A chord fires on the SECOND musician of a pair to play. Play order is column
## by column, ground then stacked, so when a musician plays its possible partners
## are the previous column's ground and stacked musicians and, for a stacked
## musician, the ground musician of its own column.
##
## Usage:
## [codeblock]
## var line: Line = HarmonyTable.build_first_fight_line(Conductor.beats_per_bar)
## var table := HarmonyTable.new(line)  # the owner must hold it in a member variable: it is RefCounted, and the line's signal connection does not keep it alive
## table.chord_fired.connect(func(pair, col_a, st_a, col_b, st_b): pass)
## line.connect_to(Conductor)
## [/codeblock]

## A chord fired. The first musician to play is at ([param first_column],
## [param first_stacked]); the second, which completed the pair, at
## ([param second_column], [param second_stacked]). Its effect is already applied.
signal chord_fired(pair: HarmonyPair, first_column: int, first_stacked: bool,
		second_column: int, second_stacked: bool)

const CONFIG_PATH: String = "res://data/config.json"
const HERO_PATH: String = "res://data/heroes/%s.tres"

var _line: Line
var _pairs: Dictionary = {}


## Loads the pairs listed in config and starts listening to [param line].
func _init(line: Line) -> void:
	_line = line
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "HarmonyTable: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	for path: String in data["harmony"]["pairs"]:
		add_pair(load(path) as HarmonyPair)
	_line.musician_played.connect(_on_musician_played)


## Adds (or replaces) a chord in the table. Example: [code]table.add_pair(pair)[/code]
func add_pair(pair: HarmonyPair) -> void:
	_pairs[_key(pair.hero_a, pair.hero_b)] = pair


## The chord for two musician ids in either order, or null when they make none.
func find_pair(id_a: String, id_b: String) -> HarmonyPair:
	return _pairs.get(_key(id_a, id_b))


## Number of chords in the table.
func pair_count() -> int:
	return _pairs.size()


## Every chord the line's CURRENT order would fire in one bar, in play order, without
## playing a beat. Each entry is a Dictionary with [code]pair[/code] (HarmonyPair),
## [code]first_column[/code], [code]first_stacked[/code], [code]second_column[/code],
## [code]second_stacked[/code]. Uses the same adjacency as firing: the second musician
## to play (column by column, ground then stacked) pairs with the previous column's
## ground and stacked, and a stacked hero also with its own column's ground.
## Example: [code]for chord in table.preview_chords(): print(chord["pair"].display_name)[/code]
func preview_chords() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for column in _line.column_count():
		for stacked in [false, true]:
			var hero: HeroDef = _line.get_stacked(column) if stacked else _line.get_ground(column)
			if hero == null:
				continue
			if stacked:
				_preview_try(found, hero, column, true, column, false)
			if column > 0:
				_preview_try(found, hero, column, stacked, column - 1, false)
				_preview_try(found, hero, column, stacked, column - 1, true)
	return found


## Builds the first fight's line (ids from config, back to front) with exactly one
## chord pair adjacent. [param columns] is the beats per bar.
static func build_first_fight_line(columns: int) -> Line:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "HarmonyTable: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	var line := Line.new(columns)
	var ids: Array = data["harmony"]["first_fight_line"]
	for column in ids.size():
		line.place(column, load(HERO_PATH % ids[column]) as HeroDef)
	return line


func _on_musician_played(column: int, hero: HeroDef, is_stacked: bool) -> void:
	if is_stacked:
		_try(hero, column, true, column, false)
	if column > 0:
		_try(hero, column, is_stacked, column - 1, false)
		_try(hero, column, is_stacked, column - 1, true)


## Fires the chord if [param hero] (just played) and the musician at the earlier
## position complete a pair.
func _try(hero: HeroDef, column: int, is_stacked: bool, other_column: int,
		other_stacked: bool) -> void:
	var other: HeroDef = _line.get_stacked(other_column) if other_stacked \
			else _line.get_ground(other_column)
	if other == null:
		return
	var pair: HarmonyPair = find_pair(hero.id, other.id)
	if pair == null:
		return
	# Read once: a killing blow ends the fight, which resets the line's scale.
	var scale: int = _line.effect_scale
	if pair.damage > 0:
		_line.deal_damage(pair.damage * scale, pair.damage_to_all)
	if pair.ward > 0:
		_line.add_ward(pair.ward * scale)
	if pair.heal_all > 0:
		_line.heal_all(pair.heal_all * scale)
	if pair.stall_beats > 0:
		_line.stall_enemies(pair.stall_beats * scale)
	chord_fired.emit(pair, other_column, other_stacked, column, is_stacked)


func _preview_try(found: Array[Dictionary], hero: HeroDef, column: int, is_stacked: bool,
		other_column: int, other_stacked: bool) -> void:
	var other: HeroDef = _line.get_stacked(other_column) if other_stacked 			else _line.get_ground(other_column)
	if other == null:
		return
	var pair: HarmonyPair = find_pair(hero.id, other.id)
	if pair != null:
		found.append({"pair": pair, "first_column": other_column, "first_stacked": other_stacked,
				"second_column": column, "second_stacked": is_stacked})


func _key(id_a: String, id_b: String) -> String:
	return "%s+%s" % [id_a, id_b] if id_a < id_b else "%s+%s" % [id_b, id_a]
