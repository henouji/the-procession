extends Node
## The single beat clock. Derives beats from a looping base track's playback
## position (not a frame timer). Other systems connect to [signal beat_hit].
## Its base track is a chiptune march rendered at startup by [ChipSynth]
## (story-018-chiptune-audio); Crescendo does not add music layers.
##
## Usage:
## [codeblock]
## # Autoload "Conductor" (see project.godot); no instancing needed.
## Conductor.beat_hit.connect(func(bar: int, beat: int, is_downbeat: bool) -> void: pass)
## Conductor.pause_clock()
## Conductor.resume_clock()
## [/codeblock]

## Emitted once per beat. [param beat_index] is 0..beats_per_bar-1.
signal beat_hit(bar: int, beat_index: int, is_downbeat: bool)

const CONFIG_PATH: String = "res://data/config.json"
## Beats per minute (from config).
var bpm: float = 0.0
## Beats per bar (from config).
var beats_per_bar: int = 0
## Deprecated: the base music has no Crescendo stems; always 0.
var stem_count: int = 0
## True while the clock runs; false from [method pause_clock] until it resumes or restarts.
var is_clock_running: bool:
	get:
		return _running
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
var _audio_config: Dictionary = {}
var _loop_beats: int = 0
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
	_player.volume_db = linear_to_db(float(_audio_config["master_gain"]))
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
## (loop length / beats in the loop), so beats never drift against the audio.
func get_beat_length() -> float:
	if _loop_length > 0.0:
		return _loop_length / _loop_beats
	return 60.0 / bpm


## Pauses the base track and the clock. No [signal beat_hit] fires
## afterwards, even when this is called from a beat_hit handler.
## Example: [code]conductor.pause_clock()[/code]
func pause_clock() -> void:
	_running = false
	_player.stream_paused = true


## Plays the base track from the start and counts beats from 0 again.
## The start screen calls this on the first tap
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


## Deprecated: music stems are no longer played. Remove calls to this method;
## Crescendo's visual tiers use the beat clock independently.
## Example: [code]conductor.set_stem_level(1, 0.5)[/code] warns and has no effect.
func set_stem_level(stem: int, _level: float) -> void:
	push_warning("Conductor: stem %d is unavailable; music layering is disabled" % stem)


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
	_audio_config = data["audio"]


## The base chip march (kick, snare, hats, oom-pah bass), over
## [code]audio.groove.bars[/code] bars, with no Crescendo sub-streams.
func _make_music() -> AudioStreamSynchronized:
	var rate: int = int(_audio_config["sample_rate"])
	var synth := ChipSynth.new(rate, int(_audio_config["env_steps"]), int(_audio_config["seed"]),
			60.0 / bpm)
	var groove: Dictionary = _audio_config["groove"]
	var sounds: Dictionary = _audio_config["sounds"]
	_loop_beats = beats_per_bar * int(groove["bars"])
	assert(_loop_beats > 0, "Conductor: the loop needs at least one beat")
	var frame_count: int = roundi(60.0 / bpm * _loop_beats * rate)
	_loop_length = float(frame_count) / rate
	_music = AudioStreamSynchronized.new()
	_music.stream_count = 1
	_music.set_sync_stream(0, synth.to_stream(
			synth.render_groove(groove, sounds, _loop_beats, frame_count), true))
	return _music
