extends Node2D
## Playable demo for story-004-fights: a whole run (3 fights) on the Conductor, with
## the win and loss screens and one-tap restart. The camp stage shows the chord hero
## offer (story 006), then the reorder screen (story 005). The Crescendo meter
## (story 009) stays on screen across all of them. The baton (story 007) is drawn
## between the sky and the figures, and its taps are passed to the run. The Chord
## Book (story 010) opens over the reorder screen. The backdrop (story 014)
## marches during fights and the result pause, and is still otherwise. A start
## screen holds the first fight still until one tap (story 008): a browser plays no
## sound before the first input. The beat runs only in fights and the result pause
## (story 015): it stops at the camp and the end screens, and each fight restarts
## it on a downbeat. Every gameplay sound comes from one GameAudio (story 018),
## rebound to each new run's line.

const REORDER_SCENE: PackedScene = preload("res://src/ui/reorder_screen.tscn")
const CHORD_BOOK_SCENE: PackedScene = preload("res://src/ui/chord_book.tscn")

## Command-line argument that sets the starting Crescendo meter (debug).
const METER_ARG: String = "--crescendo-meter="

# Held as members: RefCounted objects are freed when _ready returns otherwise.
var _run: RunState
var _world: WorldView
var _views: Node2D
var _end_screen: EndScreen
var _reorder: ReorderScreen
var _reward_screen: RewardScreen
var _crescendo: Crescendo
var _audio: GameAudio
var _pending_reward_index: int = -1


func _ready() -> void:
	_world = WorldView.new()
	add_child(_world)
	_world.bind(Conductor)
	_run = RunState.new()
	var baton_fx := BatonFx.new()
	baton_fx.world = _world
	add_child(baton_fx)
	baton_fx.bind(_run, Conductor)
	baton_fx.tap_requested.connect(func() -> void: _run.tap_baton())
	_views = Node2D.new()
	add_child(_views)
	_run.run_started.connect(_on_run_started)
	_run.stage_changed.connect(_on_stage_changed)
	_end_screen = EndScreen.new()
	add_child(_end_screen)
	_end_screen.restart_requested.connect(_restart)
	_reorder = REORDER_SCENE.instantiate() as ReorderScreen
	add_child(_reorder)
	_reorder.continue_requested.connect(func() -> void: _run.leave_camp())
	_reorder.replacement_requested.connect(_on_replacement_requested)
	_reorder.replacement_cancelled.connect(_on_replacement_cancelled)
	_reorder.reduce_pulse_changed.connect(func(reduced: bool) -> void:
			_world.reduce_pulse = reduced)
	var chord_book := CHORD_BOOK_SCENE.instantiate() as ChordBook
	add_child(chord_book)
	_reorder.chord_book_requested.connect(func() -> void: chord_book.open(_run.chord_record))
	chord_book.closed.connect(_reorder.focus_chord_book_button)
	_reward_screen = RewardScreen.new()
	add_child(_reward_screen)
	_reward_screen.pick_requested.connect(_on_pick_requested)
	_crescendo = Crescendo.new(Conductor)
	add_child(_crescendo)
	_crescendo.sky_moved.connect(func(step: float) -> void:
			_world.sky_step = step
			_reorder.sky_step = step)
	var meter := CrescendoMeter.new()
	add_child(meter)
	meter.bind(_crescendo)
	_audio = GameAudio.new()
	add_child(_audio)
	_audio.bind(_run, Conductor)
	_audio.bind_screens(_reward_screen, _reorder)
	_run.connect_to(Conductor)
	_restart()
	_force_meter_from_args()
	_hold_for_first_tap()


## Stops the clock and covers the screen with one full-screen button. The press is
## taken by the button, so it never reaches the baton.
func _hold_for_first_tap() -> void:
	var file: FileAccess = FileAccess.open("res://data/config.json", FileAccess.READ)
	assert(file != null, "RunDemo: missing config")
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	var cfg: Dictionary = data["start_screen"]
	var look: Dictionary = Stationery.section(data)
	Conductor.pause_clock()
	_world.marching = false
	var layer := CanvasLayer.new()
	layer.layer = 11  # above the end screen
	add_child(layer)
	var button := Button.new()
	button.text = cfg["text"]
	button.set_anchors_preset(Control.PRESET_FULL_RECT)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(Color(look["ink"]), float(cfg["fill_alpha"]))
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		button.add_theme_stylebox_override(state, fill)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state: String in ["font_color", "font_hover_color", "font_pressed_color",
			"font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color(look["bone"]))
	button.add_theme_font_override("font", Stationery.display_font(look))
	button.add_theme_font_size_override("font_size", int(cfg["font_size"]))
	button.pressed.connect(func() -> void:
			layer.queue_free()
			_world.marching = true
			Conductor.restart_clock())
	layer.add_child(button)
	button.grab_focus()


## Debug, for screenshots: run with [code]-- --crescendo-meter=N[/code] to start the
## run with the Crescendo meter at N, its visual tiers and sky already settled.
func _force_meter_from_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(METER_ARG):
			_crescendo.force_meter(int(arg.trim_prefix(METER_ARG)))


func _restart() -> void:
	_run.restart(Conductor.beats_per_bar)


## Rebuilds the views for the new run's line (the old line is dropped).
func _on_run_started(line: Line, table: HarmonyTable) -> void:
	for child in _views.get_children():
		child.queue_free()
	_reorder.bind(line, table)
	_crescendo.start_run(table, line)
	var line_view := LineView.new()
	line_view.world = _world
	_views.add_child(line_view)
	line_view.bind(line, table, Conductor.get_beat_length())
	var enemy_view := EnemyView.new()
	enemy_view.world = _world
	_views.add_child(enemy_view)
	enemy_view.bind(_run, Conductor.get_beat_length())
	_audio.bind_line(line, table)


func _on_stage_changed(stage: RunState.Stage) -> void:
	_world.marching = stage == RunState.Stage.FIGHT or stage == RunState.Stage.RESULT
	# RESULT leaves the clock running: its length is counted in beats.
	match stage:
		RunState.Stage.FIGHT:
			Conductor.restart_clock()
		RunState.Stage.CAMP, RunState.Stage.WON, RunState.Stage.LOST:
			Conductor.pause_clock()
	_reorder.close()
	_reward_screen.close()
	if stage == RunState.Stage.CAMP:
		if _run.reward.offer.is_empty():
			_reorder.open()
		else:
			_reward_screen.open(_run)
	match stage:
		RunState.Stage.WON:
			_end_screen.show_end(true)
		RunState.Stage.LOST:
			_end_screen.show_end(false)
		_:
			_end_screen.hide_end()


func _on_pick_requested(index: int, _hero: HeroDef) -> void:
	if _run.reward_needs_replacement(index):
		_pending_reward_index = index
		_reward_screen.close()
		_reorder.open_for_replacement()
		return
	if _run.pick_reward(index):
		_reward_screen.close()
		_reorder.open()
	else:
		push_error("RunDemo: failed to pick the selected reward")


func _on_replacement_requested(column: int) -> void:
	if _pending_reward_index < 0:
		push_error("RunDemo: replacement selected without a pending reward")
		return
	if not _run.pick_reward_replacing(_pending_reward_index, column):
		push_error("RunDemo: failed to replace the selected hero column")
		return
	_pending_reward_index = -1
	_reorder.open()


func _on_replacement_cancelled() -> void:
	_pending_reward_index = -1
	_reorder.close()
	_reward_screen.open(_run)
