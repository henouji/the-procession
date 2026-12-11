extends SceneTree

const WARD_CAP: int = 20

var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	test_duplicate_health_adds_to_shared_current_and_maximum()
	test_damage_and_healing_respect_shared_health_boundaries()
	test_replacement_discards_stack_and_reordering_preserves_it()
	test_duplicates_do_not_add_combat_actions()
	test_new_run_rebuilds_stacks_and_health()
	print("Line stack unit tests passed" if _failures == 0
			else "Line stack unit tests failed: %d" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failures += 1


func _hero(hero_id: String, health: int, power: int = 1) -> HeroDef:
	var hero := HeroDef.new()
	hero.id = hero_id
	hero.display_name = hero_id
	hero.max_hp = health
	hero.action = HeroDef.Action.STRIKE
	hero.power = power
	return hero


func test_duplicate_health_adds_to_shared_current_and_maximum() -> void:
	var line := Line.new(2, WARD_CAP)
	var hero := _hero("drummer", 12)
	line.place(0, hero)

	var added: bool = line.add_duplicate(0, hero)

	_check(added, "Matching duplicate should join its column")
	_check(line.get_stack_count(0) == 2, "Duplicate should increase the stack count")
	_check(line.get_current_hp(0) == 24 and line.get_max_hp(0) == 24,
			"Duplicate should add base health to shared current and maximum health")


func test_damage_and_healing_respect_shared_health_boundaries() -> void:
	var line := Line.new(2, WARD_CAP)
	var front := _hero("front", 10)
	var stack := _hero("stack", 12)
	line.place(0, front)
	line.place(1, stack)
	line.add_duplicate(1, stack)

	line.take_hit(7)
	_check(line.get_current_hp(1) == 17, "Damage should reduce shared stack health")
	line.heal_all(5)
	_check(line.get_current_hp(1) == 22, "Healing should restore shared stack health")
	line.heal_all(100)
	_check(line.get_current_hp(1) == line.get_max_hp(1),
			"Healing should not exceed the shared maximum")

	line.take_hit(1000)
	_check(line.is_rest(1), "Excess damage should fell the entire front stack")
	_check(line.get_current_hp(0) == 10, "Excess damage must not spill into another column")
	_check(not line.is_defeated(), "The run continues while another column is alive")
	line.take_hit(1000)
	_check(line.is_defeated(), "The band falls when its final column reaches zero")


func test_replacement_discards_stack_and_reordering_preserves_it() -> void:
	var line := Line.new(2, WARD_CAP)
	var old_hero := _hero("old", 8)
	var other := _hero("other", 10)
	var replacement := _hero("replacement", 6)
	line.place(0, old_hero)
	line.add_duplicate(0, old_hero)
	line.take_hit(3)
	line.place(1, other)

	var replaced: bool = line.replace_column(0, replacement)

	_check(replaced, "An active column should be replaceable")
	_check(line.get_hero(0).id == "replacement" and line.get_stack_count(0) == 1,
			"Replacement should discard the prior stack")
	_check(line.get_current_hp(0) == replacement.max_hp
			and line.get_max_hp(0) == replacement.max_hp,
			"Replacement should start at base health")

	var swapped: bool = line.swap_columns(0, 1)

	_check(swapped and line.get_hero(1).id == "replacement",
			"Reordering should move the whole hero column")
	_check(line.get_hero(0).id == "other" and line.get_current_hp(1) == replacement.max_hp,
			"Reordering should preserve each column's shared health")


func test_duplicates_do_not_add_combat_actions() -> void:
	var line := Line.new(1, WARD_CAP)
	var hero := _hero("striker", 10, 4)
	line.place(0, hero)
	line.add_duplicate(0, hero)
	line.add_duplicate(0, hero)
	var actions: Array[int] = []
	line.damage_dealt.connect(func(amount: int, _to_all: bool) -> void:
		actions.append(amount))

	line.play_beat(0)

	_check(actions == [hero.power], "A stack should perform one action on its beat")


func test_new_run_rebuilds_stacks_and_health() -> void:
	var run := RunState.new()
	run.restart(4)
	var old_line: Line = run.line
	var last_column: int = old_line.column_count() - 1
	var hero: HeroDef = old_line.get_hero(last_column)
	old_line.add_duplicate(last_column, hero)
	old_line.take_hit(1)
	_check(old_line.get_stack_count(last_column) == 2
			and old_line.get_current_hp(last_column) < old_line.get_max_hp(last_column),
			"Run fixture should have a damaged duplicate stack")

	run.restart(4)

	var new_line: Line = run.line
	var new_last_hero: HeroDef = new_line.get_hero(last_column)
	_check(new_line != old_line, "A new run should create a fresh line")
	_check(new_line.get_stack_count(last_column) == 1,
			"Starting a new run should clear every duplicate")
	_check(new_line.get_current_hp(last_column) == new_last_hero.max_hp
			and new_line.get_max_hp(last_column) == new_last_hero.max_hp,
			"Starting a new run should restore base health")
