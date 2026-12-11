class_name Reward
extends RefCounted
## The hero stack/switch reward: the pool, seeded offer draw and pick.
## Implements design/game-brief.md Core loop and Your systems: Hero reward (story 019).
##
## Offers prefer one matching hero and one different hero. Matching offers add
## shared health to their existing stack; different heroes fill a rest or replace
## the player-selected column.
##
## Usage:
## [codeblock]
## var reward := Reward.new()
## reward.draw_offer(line)
## reward.pick(0, line, table, replacement_column)
## reward.reset()   # on a fresh run
## [/codeblock]

const CONFIG_PATH: String = "res://data/config.json"
## Returned by [method landing_slot] when the line has no room.
const NO_SLOT: Vector2i = Vector2i(-1, -1)

## The heroes currently on offer; empty when there is nothing to pick.
var offer: Array[HeroDef] = []

var _pool: Array[HeroDef] = []
var _locked_pool: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _seed: int = 0
var _offer_size: int = 0


## [param config] is the [code]reward[/code] section. [param pool_override] supplies
## in-memory hero definitions for isolated tests; empty loads paths from config.
func _init(config: Dictionary = {}, pool_override: Array[HeroDef] = []) -> void:
	if config.is_empty():
		var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		assert(file != null, "Reward: missing %s" % CONFIG_PATH)
		config = JSON.parse_string(file.get_as_text())["reward"]
	_seed = int(config["seed"])
	_offer_size = int(config["offer_size"])
	if pool_override.is_empty():
		for path: String in config["pool"]:
			_pool.append(load(path) as HeroDef)
	else:
		_pool.assign(pool_override)
	for hero_id: String in config.get("locked_pool", {}):
		var hero: HeroDef = load(config["locked_pool"][hero_id]) as HeroDef
		assert(hero != null and hero.id == hero_id,
				"Reward: locked_pool entry %s must load a matching HeroDef" % hero_id)
		_locked_pool[hero_id] = hero
	reset()


## Starts a fresh run: reseeds the draw and clears the offer.
## Example: [code]reward.reset()[/code]
func reset() -> void:
	_rng.seed = _seed
	offer.clear()


## Draws up to [code]offer_size[/code] distinct heroes into [member offer] and
## returns it. Only IDs in [param unlocked_hero_ids] are included from [member _locked_pool].
## Example: [code]var heroes := reward.draw_offer(line, record.unlocked_hero_ids())[/code]
func draw_offer(line: Line, unlocked_hero_ids: Array[String] = []) -> Array[HeroDef]:
	offer.clear()
	var matching: Array[HeroDef] = []
	var different: Array[HeroDef] = []
	for column in line.column_count():
		var active_hero: HeroDef = line.get_hero(column)
		if active_hero != null:
			_append_candidate(active_hero, line, matching, different)
	for hero in _pool:
		_append_candidate(hero, line, matching, different)
	for hero_id in unlocked_hero_ids:
		if not _locked_pool.has(hero_id):
			push_error("Reward: unlocked hero %s is missing from locked_pool" % hero_id)
			continue
		var hero: HeroDef = _locked_pool[hero_id]
		_append_candidate(hero, line, matching, different)
	_shuffle(matching)
	_shuffle(different)
	if _offer_size >= 2 and not matching.is_empty() and not different.is_empty():
		offer.append(matching[matching.size() - 1])
		matching.remove_at(matching.size() - 1)
		offer.append(different[different.size() - 1])
		different.remove_at(different.size() - 1)
	var remaining: Array[HeroDef] = []
	remaining.append_array(matching)
	remaining.append_array(different)
	_shuffle(remaining)
	while offer.size() < _offer_size and not remaining.is_empty():
		offer.append(remaining[remaining.size() - 1])
		remaining.remove_at(remaining.size() - 1)
	return offer


func _contains_hero(heroes: Array[HeroDef], hero_id: String) -> bool:
	for hero in heroes:
		if hero.id == hero_id:
			return true
	return false


func _append_candidate(hero: HeroDef, line: Line, matching: Array[HeroDef],
		different: Array[HeroDef]) -> void:
	if _contains_hero(matching, hero.id) or _contains_hero(different, hero.id):
		return
	if line.find_hero_column(hero.id) >= 0:
		matching.append(hero)
	else:
		different.append(hero)


func _shuffle(heroes: Array[HeroDef]) -> void:
	for i in range(heroes.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var held: HeroDef = heroes[i]
		heroes[i] = heroes[j]
		heroes[j] = held


## Whether picking [param index] requires the player to choose a column to replace.
## Example: [code]var replace: bool = reward.needs_replacement(1, line)[/code]
func needs_replacement(index: int, line: Line) -> bool:
	if index < 0 or index >= offer.size():
		return false
	var hero: HeroDef = offer[index]
	return line.find_hero_column(hero.id) == -1 and line.first_rest_column() == -1


## Applies the offered hero and clears the offer. A full line requires a valid
## [param replacement_column] for a different hero; matching duplicates need none.
func pick(index: int, line: Line, _table: HarmonyTable, replacement_column: int = -1) -> bool:
	if index < 0 or index >= offer.size():
		return false
	var hero: HeroDef = offer[index]
	var existing_column: int = line.find_hero_column(hero.id)
	if existing_column >= 0:
		if not line.add_duplicate(existing_column, hero):
			return false
	elif line.first_rest_column() >= 0:
		if not line.replace_column(line.first_rest_column(), hero):
			return false
	elif replacement_column < 0 or replacement_column >= line.column_count() \
			or line.is_rest(replacement_column):
		return false
	else:
		if not line.replace_column(replacement_column, hero):
			return false
	offer.clear()
	return true


## The column a matching or new hero would occupy, or [constant NO_SLOT] when a
## full line needs an explicit replacement choice.
## Example: [code]var slot: Vector2i = reward.landing_slot(hero, line, table)[/code]
func landing_slot(hero: HeroDef, line: Line, _table: HarmonyTable) -> Vector2i:
	var existing_column: int = line.find_hero_column(hero.id)
	if existing_column >= 0:
		return Vector2i(existing_column, 0)
	var rest_column: int = line.first_rest_column()
	if rest_column >= 0:
		return Vector2i(rest_column, 0)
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
		var hero: HeroDef = line.get_hero(column)
		if hero != null:
			band.append(hero)
	return band
