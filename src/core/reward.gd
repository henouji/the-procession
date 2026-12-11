class_name Reward
extends RefCounted
## The chord hero reward: the pool, the seeded offer draw and the pick.
## Implements design/game-brief.md Core loop and Features item 6
## (story-006-chord-hero-reward). Holds no UI; [RunState] owns one per run.
##
## A hero already picked this run, or already in the line, is never offered again.
## A picked hero joins stacked on the first column (back to front) with a free
## stacked slot over a living musician where it makes a chord, else the first such
## column. With no free stacked slot it fills the first rest on the ground.
##
## Usage:
## [codeblock]
## var reward := Reward.new()
## reward.draw_offer(line)
## reward.pick(0, line, table)
## reward.reset()   # on a fresh run
## [/codeblock]

const CONFIG_PATH: String = "res://data/config.json"
## Returned by [method landing_slot] when the line has no room.
const NO_SLOT: Vector2i = Vector2i(-1, -1)

## The heroes currently on offer; empty when there is nothing to pick.
var offer: Array[HeroDef] = []

var _pool: Array[HeroDef] = []
var _locked_pool: Dictionary = {}
var _picked_ids: Array[String] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _seed: int = 0
var _offer_size: int = 0


## [param config] is the [code]reward[/code] section ([code]seed[/code],
## [code]offer_size[/code], [code]pool[/code], optional [code]locked_pool[/code]);
## empty reads it from the config file.
## Example: [code]Reward.new({"seed": 7, "offer_size": 2, "pool": paths})[/code]
func _init(config: Dictionary = {}) -> void:
	if config.is_empty():
		var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		assert(file != null, "Reward: missing %s" % CONFIG_PATH)
		config = JSON.parse_string(file.get_as_text())["reward"]
	_seed = int(config["seed"])
	_offer_size = int(config["offer_size"])
	for path: String in config["pool"]:
		_pool.append(load(path) as HeroDef)
	for hero_id: String in config.get("locked_pool", {}):
		var hero: HeroDef = load(config["locked_pool"][hero_id]) as HeroDef
		assert(hero != null and hero.id == hero_id,
				"Reward: locked_pool entry %s must load a matching HeroDef" % hero_id)
		_locked_pool[hero_id] = hero
	reset()


## Starts a fresh run: reseeds the draw and forgets the offer and picks.
## Example: [code]reward.reset()[/code]
func reset() -> void:
	_rng.seed = _seed
	_picked_ids.clear()
	offer.clear()


## Draws up to [code]offer_size[/code] distinct heroes into [member offer] and
## returns it. Only IDs in [param unlocked_hero_ids] are included from [member _locked_pool].
## Example: [code]var heroes := reward.draw_offer(line, record.unlocked_hero_ids())[/code]
func draw_offer(line: Line, unlocked_hero_ids: Array[String] = []) -> Array[HeroDef]:
	offer.clear()
	if not _has_room(line):
		return offer
	var taken: Array[String] = _picked_ids.duplicate()
	for member in _band(line):
		taken.append(member.id)
	var candidates: Array[HeroDef] = []
	for hero in _pool:
		if hero.id not in taken and not _contains_hero(candidates, hero.id):
			candidates.append(hero)
	for hero_id in unlocked_hero_ids:
		if not _locked_pool.has(hero_id):
			push_error("Reward: unlocked hero %s is missing from locked_pool" % hero_id)
			continue
		var hero: HeroDef = _locked_pool[hero_id]
		if hero.id not in taken and not _contains_hero(candidates, hero.id):
			candidates.append(hero)
	# Fisher-Yates on our own generator: Array.shuffle uses the global one.
	for i in range(candidates.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var held: HeroDef = candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = held
	offer.assign(candidates.slice(0, _offer_size))
	return offer


func _contains_hero(heroes: Array[HeroDef], hero_id: String) -> bool:
	for hero in heroes:
		if hero.id == hero_id:
			return true
	return false


## Puts the offered hero at [param index] into [param line] and clears the offer.
## Returns false (and changes nothing) for a bad index or a full line.
## Example: [code]reward.pick(1, line, table)[/code]
func pick(index: int, line: Line, table: HarmonyTable) -> bool:
	if index < 0 or index >= offer.size():
		return false
	var hero: HeroDef = offer[index]
	var slot: Vector2i = landing_slot(hero, line, table)
	if slot == NO_SLOT:
		return false
	line.place(slot.x, hero, slot.y == 1)
	_picked_ids.append(hero.id)
	offer.clear()
	return true


## Where [param hero] would join: x is the column, y is 1 for stacked and 0 for
## ground; [constant NO_SLOT] when there is no room.
## Example: [code]var column: int = reward.landing_slot(hero, line, table).x[/code]
func landing_slot(hero: HeroDef, line: Line, table: HarmonyTable) -> Vector2i:
	var first_free: int = -1
	for column in line.column_count():
		if line.is_rest(column) or line.get_stacked(column) != null:
			continue
		if _makes_chord(hero, column, line, table):
			return Vector2i(column, 1)
		if first_free == -1:
			first_free = column
	if first_free != -1:
		return Vector2i(first_free, 1)
	for column in line.column_count():
		if line.is_rest(column):
			return Vector2i(column, 0)
	return NO_SLOT


## The chords [param hero] makes with the musicians now in [param line], wherever
## they stand. Each entry has [code]pair[/code] (HarmonyPair) and
## [code]partner[/code] (HeroDef).
## Example: [code]for chord in reward.chords_for(hero, line, table): pass[/code]
func chords_for(hero: HeroDef, line: Line, table: HarmonyTable) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for partner in _band(line):
		var pair: HarmonyPair = table.find_pair(hero.id, partner.id)
		if pair != null:
			found.append({"pair": pair, "partner": partner})
	return found


func _band(line: Line) -> Array[HeroDef]:
	var band: Array[HeroDef] = []
	for column in line.column_count():
		for hero: HeroDef in [line.get_ground(column), line.get_stacked(column)]:
			if hero != null:
				band.append(hero)
	return band


func _has_room(line: Line) -> bool:
	for column in line.column_count():
		if line.is_rest(column) or line.get_stacked(column) == null:
			return true
	return false


## True when [param hero] stacked on [param column] would neighbour a partner:
## its own ground musician, or anyone in the column before or after.
func _makes_chord(hero: HeroDef, column: int, line: Line, table: HarmonyTable) -> bool:
	var neighbours: Array[HeroDef] = [line.get_ground(column)]
	for other: int in [column - 1, column + 1]:
		if other >= 0 and other < line.column_count():
			neighbours.append(line.get_ground(other))
			neighbours.append(line.get_stacked(other))
	for neighbour in neighbours:
		if neighbour != null and table.find_pair(hero.id, neighbour.id) != null:
			return true
	return false
