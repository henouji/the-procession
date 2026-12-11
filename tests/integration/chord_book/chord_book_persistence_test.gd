extends SceneTree

const PROFILE_PATH: String = "user://chord_book_story012_test.json"
const TEST_UNLOCKS: Dictionary = {"drummer+viol": ["cantor"]}

var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failures += 1


func _run_tests() -> void:
	_remove_test_profile()
	var pair := HarmonyPair.new()
	pair.hero_a = "drummer"
	pair.hero_b = "viol"
	var record := ChordRecord.new(PROFILE_PATH, TEST_UNLOCKS)
	_check(not record.is_discovered(pair), "A new record starts with blank discoveries")
	_check(record.unlocked_hero_ids().is_empty(), "A locked hero is unavailable before discovery")

	_check(record.discover(pair), "First discovery should save")
	_check(record.is_discovered(pair), "First discovery should be recorded")
	_check(record.unlocked_hero_ids() == ["cantor"], "STOMP should unlock Cantor")
	_check(not record.discover(pair), "A repeated discovery should be idempotent")

	var reversed_pair := HarmonyPair.new()
	reversed_pair.hero_a = "viol"
	reversed_pair.hero_b = "drummer"
	_check(record.is_discovered(reversed_pair), "Pair order should not change its record ID")

	var loaded_record := ChordRecord.new(PROFILE_PATH, TEST_UNLOCKS)
	_check(loaded_record.is_discovered(pair), "Discovery should survive record reload")
	_check(loaded_record.unlocked_hero_ids() == ["cantor"],
			"Unlocked recruit should remain available after record reload")

	var reward := Reward.new({
		"seed": 1,
		"offer_size": 2,
		"pool": [],
		"locked_pool": {"cantor": "res://data/heroes/cantor.tres"},
	})
	var line := Line.new(4)
	_check(reward.draw_offer(line).is_empty(), "Locked hero should not be offered")
	var offer: Array[HeroDef] = reward.draw_offer(line, loaded_record.unlocked_hero_ids())
	_check(offer.size() == 1 and offer[0].id == "cantor",
			"Unlocked hero should enter the recruit offer pool")

	_remove_test_profile()
	print("Chord Book profile integration checks passed" if _failures == 0
			else "Chord Book profile integration checks failed: %d" % _failures)
	quit(1 if _failures else 0)


func _remove_test_profile() -> void:
	if FileAccess.file_exists(PROFILE_PATH):
		var absolute_path: String = ProjectSettings.globalize_path(PROFILE_PATH)
		DirAccess.remove_absolute(absolute_path)
