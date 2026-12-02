extends Node2D
## Demo for story-003-harmony-table: runs the first fight's starting line on the
## Conductor so its one chord (viol then drummer = DIRGE) fires every bar.
## There are no enemies yet; chord damage and ward land on the line's signals.

const SKY: Color = Color("6C7A9C")

# Held as a member: a RefCounted table is freed when _ready returns otherwise.
var _table: HarmonyTable


func _ready() -> void:
	var sky := ColorRect.new()
	sky.color = SKY
	sky.size = get_viewport_rect().size
	add_child(sky)
	var line: Line = HarmonyTable.build_first_fight_line(Conductor.beats_per_bar)
	_table = HarmonyTable.new(line)
	var view := LineView.new()
	add_child(view)
	view.bind(line, _table, Conductor.get_beat_length())
	var audio := GameAudio.new()
	add_child(audio)
	audio.bind(null, Conductor)
	audio.bind_line(line, _table)
	line.connect_to(Conductor)
