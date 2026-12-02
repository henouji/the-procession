extends Node
## The single beat clock. Derives beats from a looping base track's playback
## position (not a frame timer). Other systems connect to [signal beat_hit].
## The base track also carries one extra music layer, silent until
## [method set_layer_level] raises it (story-009-crescendo-thin).
##
## Usage:
## [codeblock]
## # Autoload "Conductor" (see project.godot); no instancing needed.
## Conductor.beat_hit.connect(func(bar: int, beat: int, is_downbeat: bool) -> void: pass)
## Conductor.pause_clock()
## Conductor.resume_clock()
## Conductor.set_layer_level(1.0)  # the extra layer, already in sync
## [/codeblock]

## Emitted once per beat. [param beat_index] is 0..beats_per_bar-1.
signal beat_hit(bar: int, beat_index: int, is_downbeat: bool)

const CONFIG_PATH: String = "res://data/config.json"
const SAMPLE_RATE: int = 22050
const TICK_SECONDS: float = 0.03
const TICK_HZ: float = 880.0
const TICK_AMPLITUDE: float = 0.15
## Sub-stream of the extra layer inside the synchronized stream (0 is the base).
const LAYER_STREAM: int = 1
## Lowest layer level, -80 dB: linear_to_db(0) is not a finite number.
const SILENT_LEVEL: float = 0.0001

## Beats per minute (from config).
var bpm: float = 0.0
## Beats per bar (from config).
var beats_per_bar: int = 0
## Seconds subtracted from the audio position before beats are computed (from config).
var visual_offset: float = 0.0

## Bars completed so far; 0 during the first bar.
var bar: int = 0
## Current beat within the bar, 0..beats_per_bar-1.
var beat_index: int = 0
## True while the current beat is beat 0 of the bar.
var is_downbeat: bool:
	get:
		return beat_index == 0

var _max_mix_age: float = 0.0
var _player: AudioStreamPlayer
var _music: AudioStreamSynchronized
var _layer_config: Dictionary = {}
var _loop_length: float = 0.0
var _loops: int = 0
var _song_estimate: float = 0.0
var _last_tick_usec: int = 0
var _last_beat_number: int = -1
var _running: bool = false


func _ready() -> void:
	_load_config()
	_player = AudioStreamPlayer.new()
	_player.stream = _make_music()
	add_child(_player)
	_player.play()
	_song_estimate = _player.get_playback_position()
	_last_tick_usec = Time.get_ticks_usec()
	_running = true


func _process(_delta: float) -> void:
	if not _running:
		return
	_advance()


## Seconds per beat. Once the loop exists this is the loop's own grid
## (loop length / beats per bar), so beats never drift against the audio.
func get_beat_length() -> float:
	if _loop_length > 0.0:
		return _loop_length / beats_per_bar
	return 60.0 / bpm


## Pauses the base track, the extra layer and the clock. No [signal beat_hit] fires
## afterwards, even when this is called from a beat_hit handler.
## Example: [code]conductor.pause_clock()[/code]
func pause_clock() -> void:
	_running = false
	_player.stream_paused = true


## Plays the base track from the start and counts beats from 0 again; the extra
## layer keeps its level. The start screen calls this on the first tap
## (story-008-web-windows-export), and every fight starts with it, on a downbeat
## (story-015-beat-pause-between-fights).
## Example: [code]conductor.restart_clock()[/code]
func restart_clock() -> void:
	_player.stream_paused = false
	_player.play()
	bar = 0
	beat_index = 0
	_loops = 0
	_song_estimate = 0.0
	_last_beat_number = -1
	_last_tick_usec = Time.get_ticks_usec()
	_running = true


## Resumes from the exact paused position; re-reads the position so no beat
## is skipped or repeated. Example: [code]conductor.resume_clock()[/code]
func resume_clock() -> void:
	_player.stream_paused = false
	# Re-anchor from the current position; paused time is never counted.
	_song_estimate = _loops * _loop_length + _player.get_playback_position()
	_last_tick_usec = Time.get_ticks_usec()
	_running = true


## Sets the extra layer's volume, 0 (silent) to 1 (full). The layer always plays
## with the base loop, so raising it never restarts or shifts it.
## Example: [code]conductor.set_layer_level(0.5)[/code]
func set_layer_level(level: float) -> void:
	_music.set_sync_stream_volume(LAYER_STREAM, linear_to_db(maxf(level, SILENT_LEVEL)))


func _advance() -> void:
	var position: float = _player.get_playback_position()
	# get_playback_position() wraps at the loop end. Re-derive the loop count
	# from last frame's estimate plus the real wall-clock gap (Godot caps the
	# process delta, so it cannot be used); it only needs to be right within half
	# a loop, so a stall longer than a loop cannot miss a wrap. Never decreases.
	var now_usec: int = Time.get_ticks_usec()
	var gap: float = (now_usec - _last_tick_usec) / 1_000_000.0
	_last_tick_usec = now_usec
	_loops = maxi(_loops, roundi((_song_estimate + gap - position) / _loop_length))
	_song_estimate = _loops * _loop_length + position
	# The mix age is capped: while nothing is mixed (a browser before the first
	# input) it grows without limit, and beats would run ahead of the audio.
	var song_time: float = _loops * _loop_length + position \
			+ minf(AudioServer.get_time_since_last_mix(), _max_mix_age) \
			- AudioServer.get_output_latency() - visual_offset
	var beat_number: int = floori(song_time / get_beat_length())
	# Monotonic guard: a beat number is emitted at most once. A handler may pause
	# the clock, which ends the loop.
	while _running and _last_beat_number < beat_number:
		_last_beat_number += 1
		if _last_beat_number < 0:
			continue
		bar = _last_beat_number / beats_per_bar
		beat_index = _last_beat_number % beats_per_bar
		beat_hit.emit(bar, beat_index, is_downbeat)


func _load_config() -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "Conductor: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	var section: Dictionary = data["conductor"]
	bpm = float(section["bpm"])
	beats_per_bar = int(section["beats_per_bar"])
	visual_offset = float(section["visual_offset_ms"]) / 1000.0
	_max_mix_age = float(section["max_mix_age_ms"]) / 1000.0
	_layer_config = data["crescendo"]
	assert(not _layer_config["layer_notes_hz"].is_empty(), "Conductor: no layer notes")


## The base loop and the extra layer as one stream, so the two share every sample
## position. The layer starts silent.
func _make_music() -> AudioStreamSynchronized:
	var base: AudioStreamWAV = _make_loop()
	_music = AudioStreamSynchronized.new()
	_music.stream_count = LAYER_STREAM + 1
	_music.set_sync_stream(0, base)
	_music.set_sync_stream(LAYER_STREAM, _make_layer(base.loop_end))
	set_layer_level(0.0)
	return _music


## Placeholder layer: one decaying note per beat over [param frame_count] frames,
## on the same beat grid as the base loop's ticks.
func _make_layer(frame_count: int) -> AudioStreamWAV:
	var notes: Array = _layer_config["layer_notes_hz"]
	var amplitude: float = float(_layer_config["layer_amplitude"])
	var attack_frames: float = float(_layer_config["layer_attack_seconds"]) * SAMPLE_RATE
	var bytes := PackedByteArray()
	bytes.resize(frame_count * 2)
	for i in frame_count:
		var beat: int = i * beats_per_bar / frame_count
		var start: int = beat * frame_count / beats_per_bar
		var length: int = (beat + 1) * frame_count / beats_per_bar - start
		var in_beat: int = i - start
		var envelope: float = minf(1.0, in_beat / maxf(attack_frames, 1.0)) \
				* (1.0 - float(in_beat) / length)
		var freq: float = float(notes[beat % notes.size()])
		var s: float = sin(TAU * freq * in_beat / SAMPLE_RATE) * amplitude * envelope
		bytes.encode_s16(i * 2, roundi(s * 32767.0))
	return _wrap_loop(bytes)


## A forward-looping 16-bit mono stream over the whole of [param bytes].
func _wrap_loop(bytes: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = bytes.size() / 2
	return wav


## Placeholder base loop: exactly one bar of 16-bit mono PCM with a quiet tick per beat.
func _make_loop() -> AudioStreamWAV:
	var frame_count: int = roundi(60.0 / bpm * beats_per_bar * SAMPLE_RATE)
	var tick_frames: int = roundi(TICK_SECONDS * SAMPLE_RATE)
	var bytes := PackedByteArray()
	bytes.resize(frame_count * 2)
	for i in frame_count:
		# Ticks sit on the loop's own beat grid (loop length / beats_per_bar).
		var in_beat: int = i - (i * beats_per_bar / frame_count) * frame_count / beats_per_bar
		if in_beat < tick_frames:
			var envelope: float = 1.0 - float(in_beat) / tick_frames
			var s: float = sin(TAU * TICK_HZ * in_beat / SAMPLE_RATE) * TICK_AMPLITUDE * envelope
			bytes.encode_s16(i * 2, roundi(s * 32767.0))
	_loop_length = float(frame_count) / SAMPLE_RATE
	return _wrap_loop(bytes)
