class_name Crescendo
extends Node
## The run-long Crescendo meter, thin: every chord fired adds a fixed amount, and
## reaching the threshold fades in the Conductor's extra music layer.
## Implements design/game-brief.md Your systems: Crescendo
## (story-009-crescendo-thin). Holds no UI; listen to [signal meter_changed].
##
## The meter lasts as long as the run: only [method start_run] resets it.
##
## Usage:
## [codeblock]
## var crescendo := Crescendo.new(Conductor)
## add_child(crescendo)              # the fade needs the node in the tree
## crescendo.start_run(run.table)    # again for every new run
## [/codeblock]

## The meter now reads [param value] (also emitted with 0 when a run starts).
signal meter_changed(value: int)

const CONFIG_PATH: String = "res://data/config.json"

## Points gathered this run; keeps counting past [member threshold].
var meter: int = 0
## Points at which the layer fades in (from config).
var threshold: int = 0

var _conductor: Node
var _gain: int = 0
var _fade_beats: float = 0.0
var _fade: Tween


## [param conductor] provides [code]set_layer_level()[/code] and
## [code]get_beat_length()[/code]. [param config] is the [code]crescendo[/code]
## section; empty reads it from the config file.
func _init(conductor: Node, config: Dictionary = {}) -> void:
	if config.is_empty():
		var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		assert(file != null, "Crescendo: missing %s" % CONFIG_PATH)
		config = JSON.parse_string(file.get_as_text())["crescendo"]
	_conductor = conductor
	_gain = int(config["gain_per_chord"])
	threshold = int(config["threshold"])
	assert(threshold > 0, "Crescendo: threshold must be above 0")
	_fade_beats = float(config["fade_beats"])


## Starts a new run: empties the meter, silences the layer at once and listens to
## [param table]'s chords. Example: [code]crescendo.start_run(table)[/code]
func start_run(table: HarmonyTable) -> void:
	if _fade != null:
		_fade.kill()
	_conductor.set_layer_level(0.0)
	meter = 0
	table.chord_fired.connect(_on_chord_fired)
	meter_changed.emit(meter)


func _on_chord_fired(_pair: HarmonyPair, _first_column: int, _first_stacked: bool,
		_second_column: int, _second_stacked: bool) -> void:
	var before: int = meter
	meter += _gain
	meter_changed.emit(meter)
	if before < threshold and meter >= threshold:
		_fade = create_tween()
		_fade.tween_method(_conductor.set_layer_level, 0.0, 1.0,
				_fade_beats * _conductor.get_beat_length())
