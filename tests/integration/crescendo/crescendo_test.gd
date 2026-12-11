extends SceneTree

const CONFIG := {
	"gain_per_chord": 1,
	"loss_per_fall": 3,
	"stem_thresholds": [6, 12, 18],
	"release_margin": 2,
	"fade_beats": 4.0,
}
const BEAT_SECONDS := 0.5
const TEST_PROFILE_PATH: String = "user://crescendo_run_state_profile_test.json"

var _failures: int = 0


class Clock extends Node:
	signal beat_hit(bar: int, beat_index: int, is_downbeat: bool)

	var stem_count: int = 3
	var is_clock_running: bool = true
	var levels: Array[float] = [0.0, 0.0, 0.0]
	var stem_calls: int = 0

	func get_beat_length() -> float:
		return BEAT_SECONDS

	func set_stem_level(stem: int, level: float) -> void:
		stem_calls += 1
		if stem < stem_count:
			levels[stem] = level


class SpyAudio extends GameAudio:
	var played_frequencies: Array[float] = []
	var play_count: int = 0

	func _voice(_hero: HeroDef, hz: float) -> AudioStreamWAV:
		played_frequencies.append(hz)
		return AudioStreamWAV.new()

	func _play(_stream: AudioStreamWAV, _gain: float = 1.0, _pan: float = 0.0) -> void:
		play_count += 1


func _initialize() -> void:
	call_deferred("_run_tests")


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failures += 1


func _run_tests() -> void:
	_check_synchronized_stream()
	_check_baton_notes()
	var clock := Clock.new()
	root.add_child(clock)
	var crescendo := Crescendo.new(clock, CONFIG)
	root.add_child(crescendo)
	crescendo.set_process(false)
	var line := Line.new(4)
	var table := HarmonyTable.new(line)
	crescendo.start_run(table, line)

	for i in 6:
		table.chord_fired.emit(null, 0, false, 1, false)
	_check(crescendo.meter == 6 and crescendo.stems_on == 1, "Chord threshold")
	clock.beat_hit.emit(0, 3, false)
	crescendo._process(BEAT_SECONDS)
	_check(is_zero_approx(crescendo._levels[0]), "Sky tier must wait for the next downbeat")
	clock.beat_hit.emit(1, 0, true)
	crescendo._process(BEAT_SECONDS * 2.0)
	_check(is_equal_approx(crescendo._levels[0], 0.5), "Sky tier reaches halfway after two beats")
	_check(is_equal_approx(crescendo.sky_step, 0.5), "Sky follows the fading stem")
	clock.is_clock_running = false
	crescendo._process(BEAT_SECONDS)
	_check(is_equal_approx(crescendo._levels[0], 0.5), "Paused clock holds the fade")
	clock.is_clock_running = true
	var hero := HeroDef.new()
	line.place(0, hero)
	line.take_hit(hero.max_hp)
	_check(crescendo.meter == 3 and crescendo.stems_on == 0, "Fall crosses hysteresis boundary")
	crescendo._process(BEAT_SECONDS * 2.0)
	_check(is_equal_approx(crescendo._levels[0], 0.25), "Reversed fade takes a full bar")
	crescendo._process(BEAT_SECONDS * 2.0)
	_check(is_zero_approx(crescendo._levels[0]), "Reversed fade reaches zero")

	crescendo.force_meter(6)
	line.musician_fell.emit(0, null)
	crescendo._process(BEAT_SECONDS)
	for i in 3:
		table.chord_fired.emit(null, 0, false, 1, false)
	crescendo._process(BEAT_SECONDS)
	_check(is_equal_approx(crescendo._levels[0], 0.75), "Fade-in reversal waits at its current level")
	clock.beat_hit.emit(2, 0, true)
	crescendo._process(BEAT_SECONDS * 2.0)
	_check(is_equal_approx(crescendo._levels[0], 0.875), "Fade-in reversal takes a full bar")

	crescendo.force_meter(18)
	line.musician_fell.emit(0, null)
	_check(crescendo.meter == 15 and crescendo.stems_on == 2, "Third stem releases at 15")
	table.chord_fired.emit(null, 0, false, 1, false)
	_check(crescendo.meter == 16 and crescendo.stems_on == 2, "Hysteresis holds at 16")
	crescendo.start_run(table, line)
	_check(crescendo.meter == 0 and crescendo.stems_on == 0
			and is_zero_approx(crescendo.sky_step), "New run resets meter and sky")
	_check(is_zero_approx(crescendo._levels[0]) and is_zero_approx(crescendo._levels[1])
			and is_zero_approx(crescendo._levels[2]), "New run resets every sky tier")

	for i in 6:
		table.chord_fired.emit(null, 0, false, 1, false)
	line.musician_fell.emit(0, null)
	clock.beat_hit.emit(3, 0, true)
	crescendo._process(BEAT_SECONDS * 4.0)
	_check(is_zero_approx(crescendo._levels[0]), "A cancelled fade-in stays at zero")
	_check(clock.stem_calls == 0, "Crescendo must not change music stem levels")

	var high_floor := Crescendo.new(clock, CONFIG, 4)
	root.add_child(high_floor)
	high_floor.set_process(false)
	high_floor.force_meter(18)
	_check(is_equal_approx(high_floor.sky_step, 5.0), "Sky is capped at K5")
	high_floor.free()
	crescendo.free()
	_check_run_transitions(clock)
	clock.free()
	call_deferred("_finish_tests")


func _remove_test_profile() -> void:
	if FileAccess.file_exists(TEST_PROFILE_PATH):
		var absolute_path: String = ProjectSettings.globalize_path(TEST_PROFILE_PATH)
		DirAccess.remove_absolute(absolute_path)


func _finish_tests() -> void:
	root.get_node("Conductor")._player.stop()
	if _failures == 0:
		print("Crescendo integration checks passed")
	quit(1 if _failures else 0)


func _check_synchronized_stream() -> void:
	var conductor: Node = root.get_node("Conductor")
	var music: AudioStreamSynchronized = conductor._music
	_check(music.stream_count == 1 and music.get_sync_stream(0) != null,
			"Only the base music plays, without Crescendo layers")


func _check_baton_notes() -> void:
	var audio := SpyAudio.new()
	audio._cfg = {"column_pan": [0.0]}
	audio._line = Line.new(1)
	var hero := HeroDef.new()
	audio._line.effect_scale = 1
	audio._play_note(hero, 0)
	audio._line.effect_scale = 2
	audio._play_note(hero, 0)
	_check(audio.play_count == 2 and audio.played_frequencies == [hero.freq, hero.freq],
			"Baton amplification must not add an octave voice")
	audio.free()


func _check_run_transitions(clock: Clock) -> void:
	_remove_test_profile()
	var run_record := ChordRecord.new(TEST_PROFILE_PATH, {"drummer+viol": ["cantor"]})
	var run := RunState.new(run_record)
	var crescendo := Crescendo.new(clock, CONFIG)
	root.add_child(crescendo)
	crescendo.set_process(false)
	run.run_started.connect(func(line: Line, table: HarmonyTable) -> void:
		crescendo.start_run(table, line))
	run.stage_changed.connect(func(stage: RunState.Stage) -> void:
		clock.is_clock_running = stage == RunState.Stage.FIGHT or stage == RunState.Stage.RESULT)
	run.restart(4)
	crescendo.force_meter(12)
	run.fight._finish(true)
	for i in 16:
		if run.stage != RunState.Stage.RESULT:
			break
		run.on_beat(i % 4)
	_check(run.stage == RunState.Stage.CAMP, "Fight transitions to camp")
	crescendo._process(BEAT_SECONDS * 4.0)
	_check(crescendo.meter == 12 and crescendo.stems_on == 2
			and is_equal_approx(crescendo.sky_step, 2.0), "Camp preserves meter, stems and sky")
	_check(run.pick_reward(0), "Camp reward can be picked")
	run.leave_camp()
	_check(crescendo.meter == 12 and crescendo.stems_on == 2
			and is_equal_approx(crescendo.sky_step, 2.0), "Next fight preserves Crescendo")
	for i in 8:
		run.line.take_hit(100000)
	_check(run.stage == RunState.Stage.LOST, "Whole band falling ends the run")
	var held_level: float = crescendo._levels[0]
	var held_sky: float = crescendo.sky_step
	crescendo._process(BEAT_SECONDS * 4.0)
	_check(is_equal_approx(crescendo._levels[0], held_level)
			and is_equal_approx(crescendo.sky_step, held_sky), "Loss screen holds the fade")
	for connection in run.table.chord_fired.get_connections():
		if connection["callable"] != Callable(crescendo, "_on_chord_fired"):
			run.table.chord_fired.disconnect(connection["callable"])
	run.restart(4)
	_check(crescendo.meter == 0 and crescendo.stems_on == 0
			and is_zero_approx(crescendo.sky_step), "Restart resets Crescendo after a loss")
	crescendo.free()
	run.fight._finish(false)
	for connection in run.table.chord_fired.get_connections():
		run.table.chord_fired.disconnect(connection["callable"])
	_remove_test_profile()
