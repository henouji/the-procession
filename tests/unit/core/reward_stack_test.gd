extends SceneTree

const WARD_CAP: int = 20

var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	test_offer_prefers_a_duplicate_and_a_different_hero()
	test_duplicate_can_be_offered_again_for_unlimited_stacking()
	test_new_hero_fills_a_rest_before_replacement()
	test_full_band_replaces_only_the_selected_column()
	print("Reward stack unit tests passed" if _failures == 0
			else "Reward stack unit tests failed: %d" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failures += 1


func _hero(hero_id: String, health: int) -> HeroDef:
	var hero := HeroDef.new()
	hero.id = hero_id
	hero.display_name = hero_id
	hero.max_hp = health
	return hero


func _reward(pool: Array[HeroDef]) -> Reward:
	var config: Dictionary = {"seed": 19, "offer_size": 2, "pool": []}
	return Reward.new(config, pool)


func _offer_index(reward: Reward, hero_id: String) -> int:
	for index in reward.offer.size():
		if reward.offer[index].id == hero_id:
			return index
	return -1


func test_offer_prefers_a_duplicate_and_a_different_hero() -> void:
	var matching := _hero("drummer", 10)
	var new_a := _hero("lute", 8)
	var new_b := _hero("flute", 7)
	var pool: Array[HeroDef] = [matching, new_a, new_b]
	var line := Line.new(3, WARD_CAP)
	line.place(0, matching)
	var reward := _reward(pool)

	var offer: Array[HeroDef] = reward.draw_offer(line)

	_check(offer.size() == 2, "Two distinct choices should be offered when available")
	_check(offer.any(func(hero: HeroDef) -> bool: return hero.id == matching.id),
			"Offer should include a matching duplicate when one is available")
	_check(offer.any(func(hero: HeroDef) -> bool: return hero.id != matching.id),
			"Offer should include a different hero when one is available")


func test_duplicate_can_be_offered_again_for_unlimited_stacking() -> void:
	var matching := _hero("drummer", 10)
	var other := _hero("lute", 8)
	var pool: Array[HeroDef] = [matching, other]
	var line := Line.new(2, WARD_CAP)
	line.place(0, matching)
	var reward := _reward(pool)
	reward.draw_offer(line)
	var matching_index: int = -1
	for index in reward.offer.size():
		if reward.offer[index].id == matching.id:
			matching_index = index

	var picked: bool = reward.pick(matching_index, line, null)
	var next_offer: Array[HeroDef] = reward.draw_offer(line)

	_check(picked and line.get_stack_count(0) == 2,
			"Matching reward should add to the existing stack")
	_check(next_offer.any(func(hero: HeroDef) -> bool: return hero.id == matching.id),
			"Previously picked matching heroes should remain eligible for another stack")
	var repeated_index: int = _offer_index(reward, matching.id)
	var picked_again: bool = reward.pick(repeated_index, line, null)
	_check(picked_again and line.get_stack_count(0) == 3
			and line.get_current_hp(0) == 30 and line.get_max_hp(0) == 30,
			"Matching duplicates should have no designed stack cap")


func test_new_hero_fills_a_rest_before_replacement() -> void:
	var existing := _hero("drummer", 10)
	var offered := _hero("lute", 8)
	var pool: Array[HeroDef] = [offered]
	var line := Line.new(3, WARD_CAP)
	line.place(0, existing)
	var reward := _reward(pool)
	reward.draw_offer(line)

	var offered_index: int = _offer_index(reward, offered.id)
	var picked: bool = reward.pick(offered_index, line, null)

	_check(picked and line.get_hero(1).id == offered.id,
			"A different hero should fill the first empty column")
	_check(line.get_stack_count(1) == 1 and line.get_current_hp(1) == offered.max_hp,
			"A new hero in an empty column should start at base health")


func test_full_band_replaces_only_the_selected_column() -> void:
	var kept := _hero("kept", 10)
	var old := _hero("old", 8)
	var offered := _hero("new", 6)
	var pool: Array[HeroDef] = [offered]
	var line := Line.new(2, WARD_CAP)
	line.place(0, kept)
	line.place(1, old)
	line.add_duplicate(1, old)
	line.take_hit(5)
	var reward := _reward(pool)
	reward.draw_offer(line)
	var offered_index: int = _offer_index(reward, offered.id)

	_check(reward.needs_replacement(offered_index, line),
			"A different hero offered to a full band should require a selected column")
	_check(not reward.pick(offered_index, line, null),
			"A full band must not replace a column without player selection")
	_check(reward.pick(offered_index, line, null, 1),
			"Player-selected replacement should accept the offered hero")
	_check(line.get_hero(0).id == kept.id and line.get_current_hp(0) == kept.max_hp,
			"Replacing one column must preserve the other column")
	_check(line.get_hero(1).id == offered.id and line.get_stack_count(1) == 1
			and line.get_current_hp(1) == offered.max_hp,
			"Replacement must discard the old stack and start at base health")
