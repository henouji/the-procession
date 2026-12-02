class_name GameAudio
extends Node
## Every gameplay sound except the base march and the Crescendo layer (those are
## the Conductor's): the musicians' notes, chords, the baton, enemies, fight stings
## and jingles, and the camp's UI sounds, in the chiptune palette of
## prototypes/procession-audio-sample (story-018-chiptune-audio). Replaces the
## sine NotePlayer of story-003-harmony-table.
##
## Each musician has its own voice (data/config.json [code]audio.voices[/code], by
## [member HeroDef.id]) pitched from [member HeroDef.freq] and panned by column. In
## a baton-doubled bar ([member Line.effect_scale] above 1) every note also sounds
## an octave voice. A chord replays the first player's note, so it rings with the
## second's, then a fast arpeggio of the pair, then one sound per chord effect.
## Sounds are rendered once and cached; the coming fight's chords are rendered at
## [signal RunState.fight_started], before the clock restarts.
##
## Usage:
## [codeblock]
## var audio := GameAudio.new()
## add_child(audio)
## audio.bind(run, Conductor)                      # once
## audio.bind_screens(reward_screen, reorder_screen)
## audio.bind_line(line, table)                    # on every RunState.run_started
## [/codeblock]

const CONFIG_PATH: String = "res://data/config.json"
## Prefix of the runtime audio buses that pan sounds; one bus per pan value.
const PAN_BUS_PREFIX: String = "Chip pan "
## Lowest volume a player is set to: linear_to_db(0) is not a finite number.
const SILENT_GAIN: float = 0.0001

var _cfg: Dictionary = {}
var _synth: ChipSynth
var _double_ratio: float = 1.0
var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _cache: Dictionary = {}  # String key -> AudioStreamWAV
var _run: RunState
var _line: Line
var _table: HarmonyTable
var _fight: Fight
var _last_chord_frame: int = -1
var _chords_this_frame: int = 0
var _last_hovered: HeroDef


## Loads the config, makes the player pool and renders the fixed sounds; listens
## to [param run] and [param conductor] from now on. [param run] may be null for a
## line with no fights (the chord demo): then only notes and chords sound.
## Example: [code]audio.bind(run, Conductor)[/code]
func bind(run: RunState, conductor: Node) -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "GameAudio: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["audio"]
	_double_ratio = float(data["notes"]["amplified_freq_ratio"])
	_synth = ChipSynth.new(int(_cfg["sample_rate"]), int(_cfg["env_steps"]), int(_cfg["seed"]),
			conductor.get_beat_length())
	for i in int(data["notes"]["voices"]):
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	_warm_fixed_sounds()
	_run = run
	if run == null:
		return
	run.fight_started.connect(_on_fight_started)
	run.stage_changed.connect(_on_stage_changed)
	run.baton.state_changed.connect(_on_baton_state_changed)
	conductor.beat_hit.connect(_on_beat_hit)


## Plays the camp's UI sounds for [param reward_screen] and [param reorder_screen].
## Example: [code]audio.bind_screens(reward_screen, reorder_screen)[/code]
func bind_screens(reward_screen: RewardScreen, reorder_screen: ReorderScreen) -> void:
	reward_screen.card_hovered.connect(_on_card_hovered)
	reward_screen.pick_requested.connect(_on_pick_requested)
	reorder_screen.musician_lifted.connect(_on_musician_lifted)
	reorder_screen.musicians_swapped.connect(_on_musicians_swapped)
	reorder_screen.continue_requested.connect(func() -> void: _play(_sound("ui_continue")))


## Sounds [param line]'s musicians and [param table]'s chords, and stops sounding
## the previous run's. Example: [code]audio.bind_line(line, table)[/code]
func bind_line(line: Line, table: HarmonyTable) -> void:
	if _line != null:
		_line.musician_played.disconnect(_on_musician_played)
		_line.hero_acted.disconnect(_on_hero_acted)
		_line.musician_fell.disconnect(_on_musician_fell)
		_table.chord_fired.disconnect(_on_chord_fired)
	_line = line
	_table = table
	line.musician_played.connect(_on_musician_played)
	line.hero_acted.connect(_on_hero_acted)
	line.musician_fell.connect(_on_musician_fell)
	table.chord_fired.connect(_on_chord_fired)
	_warm_line()


# --- the band ----------------------------------------------------------------

func _on_musician_played(column: int, hero: HeroDef, _is_stacked: bool) -> void:
	_play_note(hero, column)


## One musician's note, with its octave voice while the line is doubled.
func _play_note(hero: HeroDef, column: int) -> void:
	var pan: float = _column_pan(column)
	_play(_voice(hero, hero.freq), 1.0, pan)
	if _line.effect_scale > 1:
		_play(_voice(hero, hero.freq * _double_ratio), float(_cfg["double_gain"]), pan)


func _on_hero_acted(_column: int, hero: HeroDef) -> void:
	var action: String = String(HeroDef.Action.find_key(hero.action)).to_lower()
	if _run != null and _run.stage == RunState.Stage.FIGHT \
			and (_cfg["action_hit_actions"] as Array).has(action):
		_play_after(float(_cfg["action_hit_delay_s"]), _sound("action_hit"), 1.0,
				float(_cfg["enemy_pan"]))


func _on_chord_fired(pair: HarmonyPair, first_column: int, first_stacked: bool,
		second_column: int, second_stacked: bool) -> void:
	var first: HeroDef = _hero_at(first_column, first_stacked)
	var second: HeroDef = _hero_at(second_column, second_stacked)
	_play_note(first, first_column)
	# A second chord in the same beat (a stacked hero's) waits, so both read.
	var frame: int = Engine.get_process_frames()
	_chords_this_frame = _chords_this_frame + 1 if frame == _last_chord_frame else 0
	_last_chord_frame = frame
	var delay: float = float(_cfg["chord_sting_delay_s"]) \
			+ _chords_this_frame * float(_cfg["chord_stagger_s"])
	var boost: float = float(_cfg["chord_doubled_boost"]) if _line.effect_scale > 1 else 1.0
	var pan: float = (_column_pan(first_column) + _column_pan(second_column)) / 2.0
	_play_after(delay, _sting(first, second), boost, pan)
	delay += float(_cfg["chord_fx_delay_s"])
	for effect: String in _chord_effects(pair):
		var on_enemy: bool = effect != "ward" and effect != "heal_all"
		var fx_pan: float = float(_cfg["enemy_pan"]) if on_enemy else float(_cfg["band_pan"])
		_play_after(delay, _sound(_cfg["chord_effect_sounds"][effect]), boost, fx_pan)
		delay += float(_cfg["chord_fx_gap_s"])


## The effects of [param pair], in the order they sound. Hit-all replaces the
## single hit when a chord has both.
func _chord_effects(pair: HarmonyPair) -> Array[String]:
	var effects: Array[String] = []
	if pair.damage > 0:
		effects.append("damage_to_all" if pair.damage_to_all else "damage")
	if pair.ward > 0:
		effects.append("ward")
	if pair.heal_all > 0:
		effects.append("heal_all")
	if pair.stall_beats > 0:
		effects.append("stall_beats")
	return effects


func _on_musician_fell(column: int, hero: HeroDef) -> void:
	_play_after(float(_cfg["fall_delay_s"]), _pitched("musician_falls", hero.freq), 1.0,
			_column_pan(column))


# --- fights and the run ------------------------------------------------------

func _on_fight_started(fight: Fight, _index: int, _fight_name: String) -> void:
	if _fight != null and _fight.enemy_attacked.is_connected(_on_enemy_attacked):
		_fight.enemy_attacked.disconnect(_on_enemy_attacked)
		_fight.enemy_fell.disconnect(_on_enemy_fell)
	_fight = fight
	fight.enemy_attacked.connect(_on_enemy_attacked)
	fight.enemy_fell.connect(_on_enemy_fell)
	_warm_line()


## Enemies attack after the band plays, and before the hit lands: a ward that
## covers the whole hit blocks it, otherwise the front musician is hurt.
func _on_enemy_attacked(enemy: Fight.Enemy, damage: int) -> void:
	var sounds: Dictionary = _cfg["enemy_attack_sounds"]
	_play(_sound(sounds.get(enemy.def.id, sounds["default"])), 1.0, float(_cfg["enemy_pan"]))
	var column: int = _front_column()
	if column == -1:
		return
	var delay: float = float(_cfg["hurt_delay_s"])
	if _line.ward >= damage:
		_play_after(delay, _sound("ward_block"), 1.0, _column_pan(column))
	else:
		_play_after(delay, _pitched("hurt", _line.get_ground(column).freq), 1.0, _column_pan(column))


func _on_enemy_fell(enemy: Fight.Enemy) -> void:
	var sounds: Dictionary = _cfg["enemy_fall_sounds"]
	_play(_sound(sounds.get(enemy.def.id, sounds["default"])), 1.0, float(_cfg["enemy_pan"]))


## Each fight's clock restarts at bar 0, so its first downbeat opens the fight.
func _on_beat_hit(bar: int, beat_index: int, _is_downbeat: bool) -> void:
	if bar != 0 or beat_index != 0 or _run.stage != RunState.Stage.FIGHT or _fight == null:
		return
	var heavy: bool = false
	for enemy in _fight.enemies:
		heavy = heavy or (_cfg["heavy_enemies"] as Array).has(enemy.def.id)
	_play(_sound("sting_heavy" if heavy else "sting_light"))


func _on_stage_changed(stage: RunState.Stage) -> void:
	match stage:
		RunState.Stage.RESULT:
			_play(_sound("cleared"))
		RunState.Stage.WON:
			_play(_sound("win"))
		RunState.Stage.LOST:
			_play(_sound("lose"))


func _on_baton_state_changed(state: Baton.State) -> void:
	match state:
		Baton.State.READY:
			_play(_sound("baton_ready"))
		Baton.State.QUEUED:
			_play(_sound("baton_tap"))
		Baton.State.AMPLIFYING:
			_play(_sound("crash"))


# --- camp UI -----------------------------------------------------------------

func _on_card_hovered(hero: HeroDef) -> void:
	if hero != _last_hovered:
		_last_hovered = hero
		_play(_sound("ui_hover"))


func _on_pick_requested(_index: int, hero: HeroDef) -> void:
	_last_hovered = null
	_play(_sound("ui_pick"))
	_play_after(float(_cfg["pick_preview_delay_s"]), _voice(hero, hero.freq),
			float(_cfg["pick_preview_gain"]))


func _on_musician_lifted(column: int) -> void:
	_play(_sound("ui_lift"), 1.0, _column_pan(column))


func _on_musicians_swapped(_from_column: int, to_column: int) -> void:
	_play(_sound("ui_drop"), 1.0, _column_pan(to_column))


# --- rendering and playing ---------------------------------------------------

## A musician's voice at [param hz], levelled to [code]musician_rms[/code] and trimmed.
func _voice(hero: HeroDef, hz: float) -> AudioStreamWAV:
	var key: String = "voice:%s:%.3f" % [hero.id, hz]
	if not _cache.has(key):
		var voices: Dictionary = _cfg["voices"]
		var spec: Dictionary = voices.get(hero.id, voices["default"])
		var samples: PackedFloat32Array = _synth.render(spec, hz)
		var level: float = _synth.rms(samples, float(_cfg["musician_rms_window_s"]))
		_synth.scale(samples, float(_cfg["musician_rms"]) / maxf(level, SILENT_GAIN)
				* float(spec.get("trim", 1.0)))
		_cache[key] = _synth.to_stream(samples)
	return _cache[key]


## A sound from [code]audio.sounds[/code] with fixed pitches.
func _sound(name: String) -> AudioStreamWAV:
	var key: String = "sound:" + name
	if not _cache.has(key):
		_cache[key] = _synth.to_stream(_synth.render(_cfg["sounds"][name]))
	return _cache[key]


## A sound from [code]audio.sounds[/code] pitched from [param hz].
func _pitched(name: String, hz: float) -> AudioStreamWAV:
	var key: String = "pitched:%s:%.3f" % [name, hz]
	if not _cache.has(key):
		_cache[key] = _synth.to_stream(_synth.render(_cfg["sounds"][name], hz))
	return _cache[key]


## The chord arpeggio of [param first] then [param second].
func _sting(first: HeroDef, second: HeroDef) -> AudioStreamWAV:
	var key: String = "sting:%.3f:%.3f" % [first.freq, second.freq]
	if not _cache.has(key):
		_cache[key] = _synth.to_stream(_synth.render_arpeggio(_cfg["sounds"]["chord_sting"],
				first.freq, second.freq))
	return _cache[key]


## Renders every sound whose layers all have fixed pitches.
func _warm_fixed_sounds() -> void:
	var sounds: Dictionary = _cfg["sounds"]
	for name: String in sounds:
		var fixed: bool = name != "chord_sting"
		for layer: Dictionary in sounds[name]["layers"]:
			fixed = fixed and layer.has("hz")
		if fixed:
			_sound(name)


## Renders what the current line will play: each musician's voices, hurt and
## fall sounds, and the arpeggios of the chords its order fires.
func _warm_line() -> void:
	for column in _line.column_count():
		for hero: HeroDef in [_line.get_ground(column), _line.get_stacked(column)]:
			if hero == null:
				continue
			_voice(hero, hero.freq)
			_voice(hero, hero.freq * _double_ratio)
			_pitched("hurt", hero.freq)
			_pitched("musician_falls", hero.freq)
	for chord: Dictionary in _table.preview_chords():
		_sting(_hero_at(chord["first_column"], chord["first_stacked"]),
				_hero_at(chord["second_column"], chord["second_stacked"]))


func _play(stream: AudioStreamWAV, gain: float = 1.0, pan: float = 0.0) -> void:
	var player: AudioStreamPlayer = _free_player()
	player.stream = stream
	player.volume_db = linear_to_db(maxf(gain * float(_cfg["master_gain"]), SILENT_GAIN))
	player.bus = _pan_bus(pan)
	player.play()


func _play_after(delay: float, stream: AudioStreamWAV, gain: float = 1.0,
		pan: float = 0.0) -> void:
	if delay <= 0.0:
		_play(stream, gain, pan)
		return
	get_tree().create_timer(delay).timeout.connect(_play.bind(stream, gain, pan))


## The next idle player after the last one used, or the next one if all are busy.
func _free_player() -> AudioStreamPlayer:
	for i in _players.size():
		var player: AudioStreamPlayer = _players[(_next_player + i) % _players.size()]
		if not player.playing:
			_next_player = (_next_player + i + 1) % _players.size()
			return player
	var oldest: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	return oldest


## A bus that pans to [param pan] (-1 left, 1 right) into Master, made on first use.
func _pan_bus(pan: float) -> StringName:
	if is_zero_approx(pan):
		return &"Master"
	var bus_name := StringName(PAN_BUS_PREFIX + "%+.2f" % pan)
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		var index: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, &"Master")
		var panner := AudioEffectPanner.new()
		panner.pan = pan
		AudioServer.add_bus_effect(index, panner)
	return bus_name


func _column_pan(column: int) -> float:
	var pans: Array = _cfg["column_pan"]
	return float(pans[clampi(column, 0, pans.size() - 1)])


func _hero_at(column: int, stacked: bool) -> HeroDef:
	return _line.get_stacked(column) if stacked else _line.get_ground(column)


## The front ground musician's column, as [method Line.take_hit] picks it, or -1.
func _front_column() -> int:
	for column in range(_line.column_count() - 1, -1, -1):
		if _line.get_ground(column) != null:
			return column
	return -1
