class_name RunState
extends RefCounted
## One run: fight, result, camp, next fight, until the last fight is cleared (won)
## or the whole band falls (lost). Implements design/game-brief.md Features item 4
## and Goal & fail state (story-004-fights).
##
## Stages move only along [constant TRANSITIONS]. CAMP is the hook for the reorder
## screen (story 005) and the reward pick (story 006): listen to [signal stage_changed],
## do the camp work ([method pick_reward] while [member reward] holds an offer),
## then call [method leave_camp]. [method restart] begins a fresh run from any stage.
## During a fight [method tap_baton] spends the [member baton] (story 007).
##
## Usage:
## [codeblock]
## var run := RunState.new()   # hold it in a member variable
## run.connect_to(Conductor)
## run.stage_changed.connect(func(stage: RunState.Stage) -> void: pass)
## run.restart()
## [/codeblock]

enum Stage { FIGHT, RESULT, CAMP, WON, LOST }

## A fresh run began with a new [param line] and harmony [param table].
signal run_started(line: Line, table: HarmonyTable)
## A fight began; [param fight] is the new fight.
signal fight_started(fight: Fight, index: int, fight_name: String)
## The stage changed to [param stage].
signal stage_changed(stage: Stage)

const CONFIG_PATH: String = "res://data/config.json"
## Allowed stage changes (explicit table). Restarting bypasses it.
const TRANSITIONS: Dictionary = {
	Stage.FIGHT: [Stage.RESULT, Stage.LOST],
	Stage.RESULT: [Stage.CAMP, Stage.WON],
	Stage.CAMP: [Stage.FIGHT],
	Stage.WON: [],
	Stage.LOST: [],
}

var stage: Stage = Stage.FIGHT
## Index of the current fight, 0-based.
var fight_index: int = 0
## The band's line for this run; survivors carry over between fights.
var line: Line
## The harmony table for [member line]. Held here because it is RefCounted.
var table: HarmonyTable
## The current fight.
var fight: Fight
## The hero stack/switch reward: pool, seeded offer and picks (story 019).
var reward: Reward = Reward.new()
## The baton: charged by this run's chords, emptied for each fight (story 007).
var baton: Baton = Baton.new()
## Persistent chord discoveries and recruit unlocks shown by the Chord Book (story 012).
var chord_record: ChordRecord

var _config: Dictionary = {}
var _result_beats_left: int = 0


func _init(record: ChordRecord = null) -> void:
	chord_record = ChordRecord.new() if record == null else record
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "RunState: missing %s" % CONFIG_PATH)
	_config = JSON.parse_string(file.get_as_text())["run"]


## Number of fights in a run (from config).
func fight_count() -> int:
	return _config["fights"].size()


## Name of the current fight (from config).
func fight_name() -> String:
	return _config["fights"][fight_index]["name"]


## Drives the run from [param conductor]'s beats. Example: [code]run.connect_to(Conductor)[/code]
func connect_to(conductor: Node) -> void:
	conductor.beat_hit.connect(
			func(_bar: int, beat_index: int, _is_downbeat: bool) -> void: on_beat(beat_index))


## Advances one beat of the run (the fight, or the result pause).
func on_beat(beat_index: int) -> void:
	match stage:
		Stage.FIGHT:
			# The baton first, so a queued tap covers the whole bar from its downbeat.
			baton.on_beat(beat_index)
			fight.on_beat(beat_index)
		Stage.RESULT:
			_result_beats_left -= 1
			if _result_beats_left <= 0:
				_after_result()


## Starts a fresh run: a new first-fight line and fight 1. Works from any stage,
## so it is the one-tap restart. [param columns] is the beats per bar.
## Example: [code]run.restart(Conductor.beats_per_bar)[/code]
func restart(columns: int) -> void:
	line = HarmonyTable.build_first_fight_line(columns)
	table = HarmonyTable.new(line)
	# The chord that lands the killing blow reports after the fight has ended.
	table.chord_fired.connect(func(_pair: HarmonyPair, _first_column: int, _first_stacked: bool,
			_second_column: int, _second_stacked: bool) -> void:
		if stage == Stage.FIGHT:
			baton.add_chord())
	# Not gated on the stage: a killing-blow chord has still fired.
	table.chord_fired.connect(chord_record.on_chord_fired)
	reward.reset()
	fight_index = 0
	run_started.emit(line, table)
	_begin_fight()
	stage_changed.emit(stage)


## Taps the baton: the bar starting on the next downbeat is doubled. Returns false
## (and changes nothing) outside the FIGHT stage or when the baton is not ready.
## Example: [code]run.tap_baton()[/code]
func tap_baton() -> bool:
	return stage == Stage.FIGHT and baton.tap()


## Takes the offered hero at [param index] into the band. Returns false (and changes
## nothing) outside the CAMP stage or for an index that is not on offer.
## Example: [code]run.pick_reward(0)[/code]
func pick_reward(index: int) -> bool:
	if stage != Stage.CAMP:
		return false
	return reward.pick(index, line, table)


## True when [param index] is a different hero and the band is full, so a column
## must be selected before the reward can be taken.
## Example: [code]if run.reward_needs_replacement(0): pass[/code]
func reward_needs_replacement(index: int) -> bool:
	return stage == Stage.CAMP and reward.needs_replacement(index, line)


## Picks an offered hero, replacing [param column] when the full band requires it.
## Example: [code]run.pick_reward_replacing(0, 2)[/code]
func pick_reward_replacing(index: int, column: int) -> bool:
	if stage != Stage.CAMP:
		return false
	return reward.pick(index, line, table, column)


## Leaves the camp and starts the next fight. Only valid in the CAMP stage, after
## any offer has been picked.
func leave_camp() -> void:
	assert(stage == Stage.CAMP, "RunState: leave_camp outside the camp")
	assert(reward.offer.is_empty(), "RunState: leave_camp with a reward not picked")
	fight_index += 1
	_begin_fight()
	stage_changed.emit(stage)


func _begin_fight() -> void:
	var entry: Dictionary = _config["fights"][fight_index]
	var defs: Array[EnemyDef] = []
	for id: String in entry["enemies"]:
		defs.append(load(_config["enemy_path"] % id) as EnemyDef)
	fight = Fight.new(line, defs, float(entry["hp_mult"]), float(entry["dmg_mult"]))
	fight.finished.connect(_on_fight_finished)
	baton.reset(line)
	stage = Stage.FIGHT
	fight_started.emit(fight, fight_index, entry["name"])


func _on_fight_finished(won: bool) -> void:
	baton.reset(line)
	if won:
		_result_beats_left = int(_config["result_beats"])
		_go(Stage.RESULT)
	else:
		_go(Stage.LOST)


func _after_result() -> void:
	if fight_index >= fight_count() - 1:
		_go(Stage.WON)
		return
	# Survivors recover and ward drops; the fallen stay rests.
	line.heal_all(int(_config["camp_heal"]))
	line.ward = 0
	reward.draw_offer(line, chord_record.unlocked_hero_ids())
	_go(Stage.CAMP)


func _go(next: Stage) -> void:
	assert(next in TRANSITIONS[stage], "RunState: illegal stage change %d -> %d" % [stage, next])
	stage = next
	stage_changed.emit(stage)
