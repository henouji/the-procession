class_name NotePlayer
extends Node
## Gives each musician a pitched note on its beat, and a dual tone when a chord
## fires. Implements the "both notes sound together" criterion of
## story-003-harmony-table (design/game-brief.md Features item 3).
##
## Each note is a short decaying sine at [member HeroDef.freq], generated once per
## pitch like the Conductor's tick. A chord replays the first player's note, so it
## rings together with the second player's note that sounds on the same beat.
## In a baton-doubled bar ([member Line.effect_scale] above 1) every note also
## sounds a second, higher voice (story-007-baton-tap).
##
## Usage:
## [codeblock]
## var notes := NotePlayer.new()
## add_child(notes)
## notes.bind(line, table)
## [/codeblock]

const CONFIG_PATH: String = "res://data/config.json"
const SAMPLE_RATE: int = 22050

var _seconds: float = 0.0
var _amplitude: float = 0.0
var _amplified_ratio: float = 1.0
var _streams: Dictionary = {}  # frequency -> AudioStreamWAV
var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0


## Starts sounding [param line]'s musicians and [param table]'s chords.
func bind(line: Line, table: HarmonyTable) -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "NotePlayer: missing %s" % CONFIG_PATH)
	var section: Dictionary = JSON.parse_string(file.get_as_text())["notes"]
	_seconds = float(section["note_seconds"])
	_amplitude = float(section["note_amplitude"])
	_amplified_ratio = float(section["amplified_freq_ratio"])
	for i in int(section["voices"]):
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	line.musician_played.connect(
			func(_column: int, hero: HeroDef, _is_stacked: bool) -> void: _sound(hero.freq, line))
	table.chord_fired.connect(_on_chord_fired.bind(line))


func _on_chord_fired(_pair: HarmonyPair, first_column: int, first_stacked: bool,
		_second_column: int, _second_stacked: bool, line: Line) -> void:
	var first: HeroDef = line.get_stacked(first_column) if first_stacked \
			else line.get_ground(first_column)
	_sound(first.freq, line)


## One musician's note, with its higher voice while the line is doubled.
func _sound(freq: float, line: Line) -> void:
	_play(freq)
	if line.effect_scale > 1:
		_play(freq * _amplified_ratio)


func _play(freq: float) -> void:
	var voice: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	voice.stream = _stream_for(freq)
	voice.play()


## One decaying sine of [member _seconds], 16-bit mono PCM.
func _stream_for(freq: float) -> AudioStreamWAV:
	if _streams.has(freq):
		return _streams[freq]
	var frame_count: int = roundi(_seconds * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(frame_count * 2)
	for i in frame_count:
		var envelope: float = 1.0 - float(i) / frame_count
		var s: float = sin(TAU * freq * i / SAMPLE_RATE) * _amplitude * envelope * envelope
		bytes.encode_s16(i * 2, roundi(s * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	_streams[freq] = wav
	return wav
