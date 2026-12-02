class_name ChipSynth
extends RefCounted
## Renders chiptune sounds from layer specs into mono samples and
## [AudioStreamWAV] streams: pulse, 4-bit stepped triangle, noise and
## short-period ("metal") noise, with 4-bit volume steps. Implements
## story-018-chiptune-audio; the sound target is prototypes/procession-audio-sample.
##
## A sound spec is a [Dictionary] from [code]data/config.json[/code] [code]audio[/code]:
## [code]{"gain", "echo_beats", "echo_gain", "layers": [...]}[/code]. Each layer has
## [code]wave[/code] and [code]dur[/code], a pitch ([code]hz[/code], or [code]ratio[/code]
## of the base pitch passed to [method render]), and optional [code]at[/code] /
## [code]at_beats[/code], [code]gain[/code], [code]duty[/code], [code]env[/code],
## [code]sweep_from[/code] / [code]sweep_tau[/code], [code]glide_to[/code],
## [code]vibrato[/code], [code]tremolo[/code], [code]pwm[/code], [code]hump_hz[/code],
## [code]arp[/code] / [code]step[/code]. data/config-notes.md describes each field.
## Noise is seeded, so the same spec always renders the same samples.
##
## Usage:
## [codeblock]
## var synth := ChipSynth.new(22050, 15, 1, 0.5)
## var samples: PackedFloat32Array = synth.render(spec, 329.63)  # a voice at E4
## player.stream = synth.to_stream(samples)
## [/codeblock]

enum Wave { PULSE, TRIANGLE, NOISE, METAL }

const WAVES: Dictionary = {
	"pulse": Wave.PULSE, "tri": Wave.TRIANGLE, "noise": Wave.NOISE, "metal": Wave.METAL,
}
## Steps in the repeating pattern of "metal" noise; a short period sounds pitched.
const METAL_PERIOD: int = 93
## A decay envelope fades to silence over this last stretch, so no sound ends in a click.
const EDGE_SECONDS: float = 0.02
## Vibrato reaches full depth this long after its delay.
const VIBRATO_RAMP_SECONDS: float = 0.1

## Samples per second of everything rendered.
var sample_rate: int = 0
## Seconds per beat, for [code]at_beats[/code] and [code]echo_beats[/code].
var beat_seconds: float = 0.0

var _steps: float = 0.0
var _rng := RandomNumberGenerator.new()
var _metal := PackedFloat32Array()


## [param rate] samples per second, [param env_steps] volume steps (15 = 4-bit),
## [param seed_value] for the noise, [param beat_length] seconds per beat.
func _init(rate: int, env_steps: int, seed_value: int, beat_length: float) -> void:
	assert(rate > 0 and env_steps > 0, "ChipSynth: rate and env_steps must be above 0")
	sample_rate = rate
	beat_seconds = beat_length
	_steps = float(env_steps)
	_rng.seed = seed_value
	_metal.resize(METAL_PERIOD)
	for i in METAL_PERIOD:
		_metal[i] = 1.0 if _rng.randf() < 0.5 else -1.0


## Whole frames in [param seconds], at least 1.
## Example: [code]synth.frames(0.5)[/code] is 11025 at 22050 Hz.
func frames(seconds: float) -> int:
	return maxi(1, roundi(seconds * sample_rate))


## Renders a sound [param spec]; layers given as a [code]ratio[/code] are pitched
## from [param base_hz]. Example: [code]synth.render(voices["horn"], hero.freq)[/code]
func render(spec: Dictionary, base_hz: float = 0.0) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for layer: Dictionary in spec["layers"]:
		var hz: float = float(layer["hz"]) if layer.has("hz") \
				else base_hz * float(layer.get("ratio", 1.0))
		var start: float = float(layer.get("at", 0.0)) \
				+ float(layer.get("at_beats", 0.0)) * beat_seconds
		var ratios: Array = layer.get("arp", [1.0])
		var step: float = float(layer.get("step", 0.0))
		for k in ratios.size():
			add(out, render_layer(layer, hz * float(ratios[k])), start + k * step)
	var echo_gain: float = float(spec.get("echo_gain", 0.0))
	if echo_gain > 0.0:
		add(out, out.duplicate(), float(spec["echo_beats"]) * beat_seconds, echo_gain)
	scale(out, float(spec.get("gain", 1.0)))
	return out


## A fast arpeggio of two pitches, [param first_hz] then [param second_hz], each
## then an octave up, folded by octaves into the spec's [code]fold_hz[/code] range.
## Example: [code]synth.render_arpeggio(sounds["chord_sting"], 110.0, 329.63)[/code]
func render_arpeggio(spec: Dictionary, first_hz: float, second_hz: float) -> PackedFloat32Array:
	var low: float = float(spec["fold_hz"][0])
	var high: float = float(spec["fold_hz"][1])
	var a: float = _fold(first_hz, low, high)
	var b: float = _fold(second_hz, low, high)
	var out := PackedFloat32Array()
	var step: float = float(spec["step"])
	var notes: Array[float] = [a, b, a * 2.0, b * 2.0]
	for k in notes.size():
		add(out, render({"layers": spec["layers"]}, notes[k]), k * step)
	scale(out, float(spec.get("gain", 1.0)))
	return out


## One seamless loop of [param beat_count] beats in exactly [param frame_count]
## frames: the groove's hits and bass line, sounds sharing [param sounds]. A tail
## that passes the loop end wraps to its start.
func render_groove(groove: Dictionary, sounds: Dictionary, beat_count: int,
		frame_count: int) -> PackedFloat32Array:
	var out := _silence(frame_count)
	var gain: float = float(groove["gain"])
	for hit: Dictionary in groove["hits"]:
		var sound: PackedFloat32Array = render(sounds[hit["sound"]])
		var hit_gain: float = gain * float(hit.get("gain", 1.0))
		for beat: float in _hit_beats(hit, beat_count):
			add_wrapped(out, sound, _beat_frame(beat, beat_count, frame_count), hit_gain)
	var bass_hz: Array = groove["bass_hz"]
	var bass_spec: Dictionary = sounds[groove["bass_sound"]]
	var bass_gain: float = gain * float(groove["bass_gain"])
	var rendered: Dictionary = {}
	for beat in beat_count:
		var hz: float = float(bass_hz[beat % bass_hz.size()])
		if not rendered.has(hz):
			rendered[hz] = render(bass_spec, hz)
		add_wrapped(out, rendered[hz], _beat_frame(beat, beat_count, frame_count), bass_gain)
	return out


## One seamless loop like [method render_groove]: [param spec] once per beat,
## pitched from [param notes_hz] in turn, at [param gain].
func render_beat_loop(spec: Dictionary, gain: float, notes_hz: Array, beat_count: int,
		frame_count: int) -> PackedFloat32Array:
	var out := _silence(frame_count)
	for beat in beat_count:
		var note: PackedFloat32Array = render(spec, float(notes_hz[beat % notes_hz.size()]))
		add_wrapped(out, note, _beat_frame(beat, beat_count, frame_count), gain)
	return out


## Root-mean-square level of the first [param seconds] of [param samples].
func rms(samples: PackedFloat32Array, seconds: float) -> float:
	var count: int = mini(samples.size(), frames(seconds))
	var total: float = 0.0
	for i in count:
		total += samples[i] * samples[i]
	return sqrt(total / maxi(count, 1))


## A 16-bit mono stream of [param samples], clipped to -1..1; [param loop] loops
## the whole of it. Example: [code]player.stream = synth.to_stream(samples)[/code]
func to_stream(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, roundi(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav


## Adds [param src] times [param gain] into [param dest] from [param at_seconds],
## growing [param dest] as needed.
func add(dest: PackedFloat32Array, src: PackedFloat32Array, at_seconds: float,
		gain: float = 1.0) -> void:
	var offset: int = maxi(0, roundi(at_seconds * sample_rate))
	var end: int = offset + src.size()
	if end > dest.size():
		var old_size: int = dest.size()
		dest.resize(end)
		for i in range(old_size, end):
			dest[i] = 0.0
	for i in src.size():
		dest[offset + i] += src[i] * gain


## Adds [param src] times [param gain] into [param dest] from frame [param offset],
## wrapping past the end of [param dest] to its start (for loops).
func add_wrapped(dest: PackedFloat32Array, src: PackedFloat32Array, offset: int,
		gain: float) -> void:
	var size: int = dest.size()
	for i in src.size():
		dest[(offset + i) % size] += src[i] * gain


## Multiplies every sample of [param samples] by [param gain].
func scale(samples: PackedFloat32Array, gain: float) -> void:
	if is_equal_approx(gain, 1.0):
		return
	for i in samples.size():
		samples[i] *= gain


## One layer at [param hz] (or a noise layer at [param hz] steps per second).
func render_layer(layer: Dictionary, hz: float) -> PackedFloat32Array:
	assert(WAVES.has(layer["wave"]), "ChipSynth: unknown wave %s" % layer["wave"])
	var wave: Wave = WAVES[layer["wave"]]
	var dur: float = float(layer["dur"])
	var count: int = frames(dur)
	var gain: float = float(layer.get("gain", 1.0))
	var duty: float = float(layer.get("duty", 0.5))
	var sweep_from: float = float(layer.get("sweep_from", 1.0))
	var sweep_tau: float = maxf(float(layer.get("sweep_tau", 1.0)), 0.0001)
	var glide_to: float = float(layer.get("glide_to", 1.0))
	var hump_hz: float = float(layer.get("hump_hz", 0.0))
	var vibrato: Array = layer.get("vibrato", [0.0, 0.0, 0.0])
	var tremolo: Array = layer.get("tremolo", [0.0, 0.0])
	var pwm: Array = layer.get("pwm", [0.0, 0.0])
	var env: Dictionary = layer.get("env", {"decay": dur})
	var vib_rate: float = float(vibrato[0])
	var vib_depth: float = float(vibrato[1])
	var vib_delay: float = float(vibrato[2])
	var trem_rate: float = float(tremolo[0])
	var trem_depth: float = float(tremolo[1])
	var pwm_rate: float = float(pwm[0])
	var pwm_depth: float = float(pwm[1])

	var out := PackedFloat32Array()
	out.resize(count)
	var phase: float = 0.0
	var noise_value: float = 1.0
	var metal_index: int = 0
	for i in count:
		var t: float = float(i) / sample_rate
		var f: float = hz * (1.0 + (sweep_from - 1.0) * exp(-t / sweep_tau))
		if glide_to != 1.0:
			f *= pow(glide_to, t / dur)
		if vib_depth > 0.0:
			f *= 1.0 + vib_depth * sin(TAU * vib_rate * t) \
					* clampf((t - vib_delay) / VIBRATO_RAMP_SECONDS, 0.0, 1.0)
		if hump_hz > 0.0:
			f += hump_hz * sin(PI * t / dur)
		phase += f / sample_rate
		var s: float = 0.0
		match wave:
			Wave.PULSE:
				phase -= floorf(phase)
				var width: float = duty + pwm_depth * sin(TAU * pwm_rate * t)
				s = 1.0 if phase < width else -1.0
			Wave.TRIANGLE:
				phase -= floorf(phase)
				s = roundf((4.0 * absf(phase - 0.5) - 1.0) * 7.5) / 7.5
			Wave.NOISE:
				if phase >= 1.0:
					phase -= floorf(phase)
					noise_value = 1.0 if _rng.randf() < 0.5 else -1.0
				s = noise_value
			Wave.METAL:
				if phase >= 1.0:
					phase -= floorf(phase)
					metal_index = (metal_index + 1) % METAL_PERIOD
				s = _metal[metal_index]
		var level: float = _envelope(env, t, dur)
		if trem_depth > 0.0:
			level *= 1.0 - trem_depth + trem_depth * sin(TAU * trem_rate * t)
		out[i] = s * level * gain
	return out


## Volume at [param t] of a layer lasting [param dur]: adsr, decay or hump,
## stepped to the synth's volume steps.
func _envelope(env: Dictionary, t: float, dur: float) -> float:
	var level: float
	if env.has("adsr"):
		var a: float = float(env["adsr"][0])
		var d: float = maxf(float(env["adsr"][1]), 0.0001)
		var s: float = float(env["adsr"][2])
		var r: float = maxf(float(env["adsr"][3]), 0.0001)
		level = t / a if t < a else s + (1.0 - s) * exp(-(t - a) / d)
		level *= clampf((dur - t) / r, 0.0, 1.0)
	elif env.has("hump"):
		level = sin(PI * t / dur)
	else:
		level = exp(-t / maxf(float(env["decay"]), 0.0001)) \
				* clampf((dur - t) / EDGE_SECONDS, 0.0, 1.0)
	return roundf(clampf(level, 0.0, 1.0) * _steps) / _steps


func _silence(frame_count: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(frame_count)
	out.fill(0.0)
	return out


## Beats (within the loop) a groove hit sounds on: its [code]beats[/code] list, or
## every [code]every[/code] beats from [code]offset[/code].
func _hit_beats(hit: Dictionary, beat_count: int) -> Array[float]:
	var beats: Array[float] = []
	if hit.has("beats"):
		for beat: Variant in hit["beats"]:
			beats.append(float(beat))
		return beats
	var every: float = float(hit["every"])
	assert(every > 0.0, "ChipSynth: groove hit 'every' must be above 0")
	var beat: float = float(hit.get("offset", 0.0))
	while beat < beat_count:
		beats.append(beat)
		beat += every
	return beats


## The frame where [param beat] starts, on the loop's own grid.
func _beat_frame(beat: float, beat_count: int, frame_count: int) -> int:
	return roundi(beat * frame_count / beat_count) % frame_count


func _fold(hz: float, low: float, high: float) -> float:
	assert(hz > 0.0 and high >= low * 2.0, "ChipSynth: bad fold range or pitch")
	while hz < low:
		hz *= 2.0
	while hz > high:
		hz /= 2.0
	return hz
