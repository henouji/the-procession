class_name ChordRecord
extends RefCounted
## Chords discovered across runs and their configured recruit unlocks. Implements
## design/gdd/chord-book.md. Holds no UI; [RunState] owns it across run restarts.
##
## Usage:
## [codeblock]
## var record := ChordRecord.new()
## table.chord_fired.connect(record.on_chord_fired)
## record.is_discovered(pair)   # true after the chord has fired in any run
## record.unlocked_hero_ids()
## [/codeblock]

const CONFIG_PATH: String = "res://data/config.json"
const SAVE_PATH: String = "user://chord_book.json"
const SAVE_VERSION: int = 1

var _save_path: String = SAVE_PATH
var _discovered_chord_ids: Array[String] = []
var _unlock_by_chord: Dictionary = {}
var _save_enabled: bool = true


## Loads discoveries from [param save_path]; an empty unlock map uses project config.
## Tests and tools may supply a separate path and unlock map.
func _init(save_path: String = SAVE_PATH, unlock_by_chord: Dictionary = {}) -> void:
	_save_path = save_path
	if unlock_by_chord.is_empty():
		var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		assert(file != null, "ChordRecord: missing %s" % CONFIG_PATH)
		var data: Dictionary = JSON.parse_string(file.get_as_text())
		_unlock_by_chord = data["chord_book"]["unlock_by_chord"]
	else:
		_unlock_by_chord = unlock_by_chord.duplicate(true)
	_load()


## True after [param pair] has fired in any run. Example: [code]record.is_discovered(pair)[/code]
func is_discovered(pair: HarmonyPair) -> bool:
	return _discovered_chord_ids.has(chord_id(pair))


## Marks [param pair] discovered and persists the record immediately.
## Returns false if the discovery already existed or could not be saved.
## Example: [code]record.discover(pair)[/code]
func discover(pair: HarmonyPair) -> bool:
	var id: String = chord_id(pair)
	if _discovered_chord_ids.has(id) or not _save_enabled:
		return false
	_discovered_chord_ids.append(id)
	return _save()


## Marks [param pair] discovered. Matches [signal HarmonyTable.chord_fired], so it
## connects directly. Example: [code]table.chord_fired.connect(record.on_chord_fired)[/code]
func on_chord_fired(pair: HarmonyPair, _first_column: int, _first_stacked: bool,
		_second_column: int, _second_stacked: bool) -> void:
	discover(pair)


## Recruit hero IDs unlocked by saved discoveries, in discovery/config order.
## Example: [code]reward.draw_offer(line, record.unlocked_hero_ids())[/code]
func unlocked_hero_ids() -> Array[String]:
	var result: Array[String] = []
	for id in _discovered_chord_ids:
		var mapped: Variant = _unlock_by_chord.get(id, [])
		if not mapped is Array:
			push_error("ChordRecord: unlock mapping for %s must be an array" % id)
			continue
		for value: Variant in mapped:
			if not value is String or value.is_empty():
				push_error("ChordRecord: invalid hero ID in unlock mapping for %s" % id)
				continue
			var hero_id: String = value
			if not result.has(hero_id):
				result.append(hero_id)
	return result


## Stable ID for an unordered harmony pair. Example: [code]ChordRecord.chord_id(pair)[/code]
static func chord_id(pair: HarmonyPair) -> String:
	var ids: Array[String] = [pair.hero_a, pair.hero_b]
	ids.sort()
	return "%s+%s" % [ids[0], ids[1]]


func _load() -> void:
	if not FileAccess.file_exists(_save_path):
		return
	var file: FileAccess = FileAccess.open(_save_path, FileAccess.READ)
	if file == null:
		push_error("ChordRecord: could not read %s (error %s)" % [
				_save_path, FileAccess.get_open_error()])
		_save_enabled = false
		return
	var contents: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(contents)
	if not parsed is Dictionary:
		_reject_save("must contain a JSON object")
		return
	var data: Dictionary = parsed
	if data.get("version") != SAVE_VERSION:
		_reject_save("has an unsupported version")
		return
	var stored_ids: Variant = data.get("discovered_chord_ids")
	if not stored_ids is Array:
		_reject_save("is missing discovered_chord_ids")
		return
	var loaded_ids: Array[String] = []
	for value: Variant in stored_ids:
		if not value is String or value.is_empty():
			_reject_save("contains an invalid chord ID")
			return
		var id: String = value
		if not loaded_ids.has(id):
			loaded_ids.append(id)
	_discovered_chord_ids = loaded_ids


func _save() -> bool:
	if not _save_enabled:
		return false
	var file: FileAccess = FileAccess.open(_save_path, FileAccess.WRITE)
	if file == null:
		push_error("ChordRecord: could not write %s (error %s)" % [
				_save_path, FileAccess.get_open_error()])
		return false
	var data: Dictionary = {
		"version": SAVE_VERSION,
		"discovered_chord_ids": _discovered_chord_ids,
	}
	file.store_string(JSON.stringify(data))
	file.flush()
	var error: Error = file.get_error()
	file.close()
	if error != OK:
		push_error("ChordRecord: failed writing %s (error %s)" % [_save_path, error])
		return false
	return true


func _reject_save(reason: String) -> void:
	push_error("ChordRecord: %s %s; leaving it untouched" % [_save_path, reason])
	_save_enabled = false
