class_name Crescendo
extends Node
## The run-long Crescendo meter. Every chord fired adds points and every fallen
## musician costs points; as the meter climbs, three music stems join the
## Conductor's base loop and the sky warms. Implements design/gdd/crescendo.md
## (story-011-crescendo-built-out). Holds no UI; listen to [signal meter_changed]
## and [signal sky_moved].
##
## A stem comes in at its threshold and leaves [code]release_margin[/code] points
## below it. Each stem fades over [code]fade_beats[/code] on the Conductor's clock:
## nothing moves while the clock is paused, and a reversal turns around from the
## current level. The sky step is the world floor plus the sum of the stem levels, so
## it warms with the stems. Only [method start_run] resets any of it.
##
## Usage:
## [codeblock]
## var crescendo := Crescendo.new(Conductor)
## add_child(crescendo)                    # the fades need the node in the tree
## crescendo.start_run(run.table, run.line) # again for every new run
## [/codeblock]

## The meter now reads [param value] (also emitted with 0 when a run starts).
signal meter_changed(value: int)
## The sky is now at [param step]: a fractional K step while a stem fades, never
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
var _table: HarmonyTable
var _line: Line


## [param conductor] provides [code]set_stem_level()[/code], [code]stem_count[/code],
## [code]get_beat_length()[/code] and [code]is_clock_running[/code]. [param config] is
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
	_validate()
	_world_floor = clampi(world_floor, 0, MAX_SKY_STEP)
	for stem in stem_thresholds.size():
		_on.append(false)
		_levels.append(0.0)
		if stem >= conductor.stem_count:
			push_warning("Crescendo: the Conductor has no sub-stream for stem %d; it stays silent"
					% stem)


## Starts a new run: empties the meter, silences every stem and sets the sky to the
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
			_conductor.set_stem_level(stem, _levels[stem])
		_publish_sky()
	meter_changed.emit(meter)


func _process(delta: float) -> void:
	# The Conductor clock is paused between fights and on the camp and end screens.
	if not _conductor.is_clock_running:
		return
	var step: float = delta / (_fade_beats * _conductor.get_beat_length())
	var moved: bool = false
	for stem in _levels.size():
		var target: float = 1.0 if _on[stem] else 0.0
		if _levels[stem] == target:
			continue
		_levels[stem] = move_toward(_levels[stem], target, step)
		_conductor.set_stem_level(stem, _levels[stem])
		moved = true
	if moved:
		_publish_sky()


func _on_chord_fired(_pair: HarmonyPair, _first_column: int, _first_stacked: bool,
		_second_column: int, _second_stacked: bool) -> void:
	_add(_gain)


func _on_musician_fell(_column: int, _hero: HeroDef) -> void:
	_add(-_loss)


func _add(points: int) -> void:
	meter = maxi(meter + points, 0)
	_evaluate_stems()
	meter_changed.emit(meter)


## A stem turns on at its threshold and off below threshold minus the margin;
## in between it keeps its state.
func _evaluate_stems() -> void:
	stems_on = 0
	for stem in stem_thresholds.size():
		if meter >= stem_thresholds[stem]:
			_on[stem] = true
		elif meter < stem_thresholds[stem] - _release_margin:
			_on[stem] = false
		if _on[stem]:
			stems_on += 1


func _publish_sky() -> void:
	var total: float = 0.0
	for level in _levels:
		total += level
	sky_step = minf(_world_floor + total, float(MAX_SKY_STEP))
	sky_moved.emit(sky_step)


func _validate() -> void:
	assert(_gain >= 0 and _loss >= 0, "Crescendo: gain_per_chord and loss_per_fall must not be negative")
	assert(_fade_beats > 0.0, "Crescendo: fade_beats must be above 0")
	assert(not stem_thresholds.is_empty(), "Crescendo: stem_thresholds is empty")
	assert(_release_margin >= 0 and stem_thresholds[0] > _release_margin,
			"Crescendo: the first stem threshold must be above release_margin")
	for stem in range(1, stem_thresholds.size()):
		assert(stem_thresholds[stem] > stem_thresholds[stem - 1],
				"Crescendo: stem_thresholds must strictly increase")
