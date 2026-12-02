class_name ChordRecord
extends RefCounted
## Which chords have fired this run: the data behind the Chord Book. A record only,
## with no unlocks and no power. Implements design/game-brief.md Your systems:
## Chord Book (story-010-chord-book-thin). Holds no UI; [RunState] owns one per run.
##
## Usage:
## [codeblock]
## var record := ChordRecord.new()
## table.chord_fired.connect(record.on_chord_fired)
## record.is_discovered(pair)   # true once the chord has fired
## record.reset()               # on a fresh run
## [/codeblock]

## Used as a set: the keys are the HarmonyPair resources that have fired.
var _discovered: Dictionary = {}


## True when [param pair] has fired since the last [method reset].
## Example: [code]record.is_discovered(pair)[/code]
func is_discovered(pair: HarmonyPair) -> bool:
	return _discovered.has(pair)


## Forgets every chord. Example: [code]record.reset()[/code]
func reset() -> void:
	_discovered.clear()


## Marks [param pair] discovered. Matches [signal HarmonyTable.chord_fired], so it
## connects directly. Example: [code]table.chord_fired.connect(record.on_chord_fired)[/code]
func on_chord_fired(pair: HarmonyPair, _first_column: int, _first_stacked: bool,
		_second_column: int, _second_stacked: bool) -> void:
	_discovered[pair] = true
