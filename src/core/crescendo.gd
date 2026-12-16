class_name Crescendo
extends Node
## The run-long Crescendo meter. Every chord fired adds points and every fallen
## musician costs points; as the meter climbs, the sky warms without adding music
## layers. Implements design/gdd/crescendo.md
## (story-011-crescendo-built-out). Holds no UI; listen to [signal meter_changed]
## and [signal sky_moved].
##
## A visual tier comes in at its threshold and leaves [code]release_margin[/code]
## points below it. Each tier fades over [code]fade_beats[/code] on the clock:
## fade-ins start on the next downbeat, nothing moves while the clock is paused,
## and a reversal starts from the current level and takes a full fade. The sky step
## is the world floor plus the sum of the tier levels.
## Only [method start_run] resets any of it.
##
## Usage:
## [codeblock]
## var crescendo := Crescendo.new(Conductor)
## add_child(crescendo)                    # the fades need the node in the tree
## crescendo.start_run(run.table, run.line) # again for every new run
## [/codeblock]

## The meter now reads [param value] (also emitted with 0 when a run starts).
signal meter_changed(value: int)
## The sky is now at [param step]: a fractional K step while a tier fades, never
## above [constant MAX_SKY_STEP]. Also emitted when a run starts.
signal sky_moved(step: float)

const CONFIG_PATH: String = "res://data/config.json"
## The warmest step this meter reaches (K5); K6 belongs to the Mourning King.
const MAX_SKY_STEP: int = 5

## Points gathered this run; keeps counting past the top threshold.
var meter: int = 0
## Meter points that bring stem n in, strictly increasing (from config).
var stem_thresholds: Array[int] = []
## Stems that are on or fading in (0 to [code]stem_thresholds.size()[/code]).
var stems_on: int = 0
## The current sky step, a fractional K step (see [signal sky_moved]).
var sky_step: float = 0.0

var _conductor: Node
var _gain: int = 0
var _loss: int = 0
var _release_margin: int = 0
var _fade_beats: float = 0.0
var _world_floor: int = 0
var _on: Array[bool] = []
var _levels: PackedFloat32Array = PackedFloat32Array()
var _fade_from: PackedFloat32Array = PackedFloat32Array()
var _fade_elapsed: PackedFloat32Array = PackedFloat32Array()
var _waiting_for_downbeat: Array[bool] = []
var _table: HarmonyTable
var _line: Line


## [param conductor] provides [code]beat_hit[/code], [code]get_beat_length()[/code]
## and [code]is_clock_running[/code]. [param config] is
## the [code]crescendo[/code] section and [param world_floor] the sky step before any
## stem ([code]world.step[/code]); empty config reads both from the config file.
func _init(conductor: Node, config: Dictionary = {}, world_floor: int = 0) -> void:
	if config.is_empty():
		var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		assert(file != null, "Crescendo: missing %s" % CONFIG_PATH)
		var data: Dictionary = JSON.parse_string(file.get_as_text())
		config = data["crescendo"]
		world_floor = int(data["world"]["step"])
	_conductor = conductor
	_gain = int(config["gain_per_chord"])
	_loss = int(config["loss_per_fall"])
	_release_margin = int(config["release_margin"])
	_fade_beats = float(config["fade_beats"])
	for threshold: Variant in config["stem_thresholds"]:
		stem_thresholds.append(int(threshold))
	var problem: String = config_error(config)
	assert(problem.is_empty(), "Crescendo: %s" % problem)
	_world_floor = clampi(world_floor, 0, MAX_SKY_STEP)
	for stem in stem_thresholds.size():
		_on.append(false)
		_levels.append(0.0)
		_fade_from.append(0.0)
		_fade_elapsed.append(0.0)
		_waiting_for_downbeat.append(false)
	conductor.beat_hit.connect(_on_beat_hit)


## Starts a new run: empties the meter, resets every tier and sets the sky to the
## floor at once, and listens to [param table]'s chords and [param line]'s falls.
## Example: [code]crescendo.start_run(table, line)[/code]
func start_run(table: HarmonyTable, line: Line) -> void:
	if _table != null:
		_table.chord_fired.disconnect(_on_chord_fired)
		_line.musician_fell.disconnect(_on_musician_fell)
	_table = table
	_line = line
	table.chord_fired.connect(_on_chord_fired)
	line.musician_fell.connect(_on_musician_fell)
	force_meter(0)


## Sets the meter to [param value] (floored at 0) and re-evaluates the stems; with
## [param instant] the stems and sky jump to where they would settle, else they fade.
## Used by [method start_run] and to stage a meter for a screenshot.
## Example: [code]crescendo.force_meter(12)[/code]
func force_meter(value: int, instant: bool = true) -> void:
	if instant:
		for stem in stem_thresholds.size():
			_on[stem] = false
	meter = maxi(value, 0)
	_evaluate_stems()
	if instant:
		for stem in stem_thresholds.size():
			_levels[stem] = 1.0 if _on[stem] else 0.0
			_fade_from[stem] = _levels[stem]
			_fade_elapsed[stem] = 0.0
			_waiting_for_downbeat[stem] = false
		_publish_sky()
	meter_changed.emit(meter)


func _process(delta: float) -> void:
	# The Conductor clock is paused between fights and on the camp and end screens.
	if not _conductor.is_clock_running:
		return
	var duration: float = _fade_beats * _conductor.get_beat_length()
	var moved: bool = false
	for stem in _levels.size():
		if _waiting_for_downbeat[stem]:
			continue
		var target: float = 1.0 if _on[stem] else 0.0
		if _levels[stem] == target:
			continue
		_fade_elapsed[stem] = minf(_fade_elapsed[stem] + delta, duration)
		_levels[stem] = lerpf(_fade_from[stem], target, _fade_elapsed[stem] / duration)
		moved = true
	if moved:
		_publish_sky()


func _on_chord_fired(_pair: HarmonyPair, _first_column: int, _first_stacked: bool,
		_second_column: int, _second_stacked: bool) -> void:
	_add(_gain)


func _on_musician_fell(_column: int, _hero: HeroDef) -> void:
	_add(-_loss)


func _on_beat_hit(_bar: int, _beat_index: int, is_downbeat: bool) -> void:
	if not is_downbeat:
		return
	for stem in _waiting_for_downbeat.size():
		if _waiting_for_downbeat[stem]:
			_waiting_for_downbeat[stem] = false
			_fade_from[stem] = _levels[stem]
			_fade_elapsed[stem] = 0.0


func _add(points: int) -> void:
	meter = maxi(meter + points, 0)
	_evaluate_stems()
	meter_changed.emit(meter)


## A stem turns on at its threshold and off below threshold minus the margin;
## in between it keeps its state.
func _evaluate_stems() -> void:
	stems_on = 0
	for stem in stem_thresholds.size():
		var was_on: bool = _on[stem]
		if meter >= stem_thresholds[stem]:
			_on[stem] = true
		elif meter < stem_thresholds[stem] - _release_margin:
			_on[stem] = false
		if _on[stem] != was_on:
			_fade_from[stem] = _levels[stem]
			_fade_elapsed[stem] = 0.0
			_waiting_for_downbeat[stem] = _on[stem]
		if _on[stem]:
			stems_on += 1


func _publish_sky() -> void:
	var total: float = 0.0
	for level in _levels:
		total += level
	sky_step = minf(_world_floor + total, float(MAX_SKY_STEP))
	sky_moved.emit(sky_step)


## What is wrong with the [code]crescendo[/code] [param config] section, or an empty
## string when it is valid. Loading a config this rejects asserts (GDD Edge Cases).
## Example: [code]Crescendo.config_error({"stem_thresholds": [6, 6, 18], ...})[/code]
static func config_error(config: Dictionary) -> String:
	if int(config["gain_per_chord"]) < 0 or int(config["loss_per_fall"]) < 0:
		return "gain_per_chord and loss_per_fall must not be negative"
	if float(config["fade_beats"]) <= 0.0:
		return "fade_beats must be above 0"
	var thresholds: Array = config["stem_thresholds"]
	if thresholds.is_empty():
		return "stem_thresholds is empty"
	var margin: int = int(config["release_margin"])
	if margin < 0 or int(thresholds[0]) <= margin:
		return "the first stem threshold must be above release_margin"
	for stem in range(1, thresholds.size()):
		if int(thresholds[stem]) <= int(thresholds[stem - 1]):
			return "stem_thresholds must strictly increase"
	return ""
