class_name Baton
extends RefCounted
## The conductor's baton: chords charge it, one tap queues it, and the bar that
## starts on the next downbeat plays doubled. Implements design/game-brief.md
## Controls and Features item 5 (story-007-baton-tap). There is no timing grade.
##
## States move only along [constant TRANSITIONS]; [method reset] (a new or finished
## fight) bypasses the table. Chords add charge only while CHARGING, so a full
## baton does not overflow and chords of the doubled bar add nothing.
##
## While AMPLIFYING the line's [member Line.effect_scale] is [member multiplier],
## which doubles solos and chord effects. A chord's two musicians are always in the
## same bar, so no chord straddles the doubled bar.
##
## Usage:
## [codeblock]
## var baton := Baton.new()
## baton.reset(line)                  # at the start of a fight
## table.chord_fired.connect(func(_p, _a, _b, _c, _d) -> void: baton.add_chord())
## baton.tap()                        # accepted only when READY
## baton.on_beat(beat_index)          # every beat, BEFORE the line plays it
## [/codeblock]

enum State { CHARGING, READY, QUEUED, AMPLIFYING }

## The state changed to [param state].
signal state_changed(state: State)

const CONFIG_PATH: String = "res://data/config.json"
## Allowed state changes (explicit table).
const TRANSITIONS: Dictionary = {
	State.CHARGING: [State.READY],
	State.READY: [State.QUEUED],
	State.QUEUED: [State.AMPLIFYING],
	State.AMPLIFYING: [State.CHARGING],
}

var state: State = State.CHARGING
## Chords collected toward the next tap.
var charge: int = 0
## Chords that fill the baton (from config).
var chords_to_charge: int = 0
## Effect multiplier of the doubled bar (from config).
var multiplier: int = 1

var _line: Line


## [param config] is the [code]baton[/code] section ([code]chords_to_charge[/code],
## [code]multiplier[/code]); empty reads it from the config file.
## Example: [code]Baton.new({"chords_to_charge": 1, "multiplier": 2})[/code]
func _init(config: Dictionary = {}) -> void:
	if config.is_empty():
		var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		assert(file != null, "Baton: missing %s" % CONFIG_PATH)
		config = JSON.parse_string(file.get_as_text())["baton"]
	chords_to_charge = int(config["chords_to_charge"])
	multiplier = int(config["multiplier"])


## Empties the baton for [param line] and ends any doubled bar. A queued tap is
## dropped. Example: [code]baton.reset(line)[/code]
func reset(line: Line) -> void:
	_line = line
	_line.effect_scale = 1
	charge = 0
	state = State.CHARGING
	state_changed.emit(state)


## A chord fired: one step of charge. Ignored unless CHARGING.
## Example: [code]baton.add_chord()[/code]
func add_chord() -> void:
	if state != State.CHARGING:
		return
	charge += 1
	if charge >= chords_to_charge:
		_go(State.READY)


## Queues the next bar to be doubled. Returns false (and changes nothing) unless
## the baton is READY. Example: [code]baton.tap()[/code]
func tap() -> bool:
	if state != State.READY:
		return false
	_go(State.QUEUED)
	return true


## Advances on a beat; only a downbeat ([param beat_index] 0) changes anything.
## Call it before the line plays the beat. Example: [code]baton.on_beat(0)[/code]
func on_beat(beat_index: int) -> void:
	if beat_index != 0:
		return
	match state:
		State.QUEUED:
			_line.effect_scale = multiplier
			charge = 0
			_go(State.AMPLIFYING)
		State.AMPLIFYING:
			_line.effect_scale = 1
			_go(State.CHARGING)


func _go(next: State) -> void:
	assert(next in TRANSITIONS[state], "Baton: illegal state change %d -> %d" % [state, next])
	state = next
	state_changed.emit(state)
