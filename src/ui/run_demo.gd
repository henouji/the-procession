extends Node2D
## Playable demo for story-004-fights: a whole run (3 fights) on the Conductor, with
## the win and loss screens and one-tap restart. The camp stage shows the chord hero
## offer (story 006), then the reorder screen (story 005). The Crescendo meter
## (story 009) stays on screen across all of them. The baton (story 007) is drawn
## between the sky and the figures, and its taps are passed to the run. The Chord
## Book (story 010) opens over the reorder screen. The backdrop (story 014)
## marches during fights and the result pause, and is still otherwise.

const REORDER_SCENE: PackedScene = preload("res://src/ui/reorder_screen.tscn")
const CHORD_BOOK_SCENE: PackedScene = preload("res://src/ui/chord_book.tscn")

# Held as members: RefCounted objects are freed when _ready returns otherwise.
var _run: RunState
var _world: WorldView
var _views: Node2D
var _end_screen: EndScreen
var _reorder: ReorderScreen
var _reward_screen: RewardScreen
var _crescendo: Crescendo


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
	var meter := CrescendoMeter.new()
	add_child(meter)
	meter.bind(_crescendo)
	_run.connect_to(Conductor)
	_restart()


func _restart() -> void:
	_run.restart(Conductor.beats_per_bar)


## Rebuilds the views for the new run's line (the old line is dropped).
func _on_run_started(line: Line, table: HarmonyTable) -> void:
	for child in _views.get_children():
		child.queue_free()
	_reorder.bind(line, table)
	_crescendo.start_run(table)
	var line_view := LineView.new()
	line_view.world = _world
	_views.add_child(line_view)
	line_view.bind(line, table, Conductor.get_beat_length())
	var enemy_view := EnemyView.new()
	enemy_view.world = _world
	_views.add_child(enemy_view)
	enemy_view.bind(_run, Conductor.get_beat_length())
	var notes := NotePlayer.new()
	_views.add_child(notes)
	notes.bind(line, table)


func _on_stage_changed(stage: RunState.Stage) -> void:
	_world.marching = stage == RunState.Stage.FIGHT or stage == RunState.Stage.RESULT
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


func _on_pick_requested(index: int) -> void:
	if _run.pick_reward(index):
		_reward_screen.close()
		_reorder.open()
