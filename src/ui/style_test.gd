extends Node2D
## Style test for story-017 (animal silhouette restyle): the bear (Drum) and heron
## (Viol) side by side firing their chord every bar on the real Line, HarmonyTable,
## LineView and ChordPopup, one jagged enemy, the twilight backdrop and a cream chord
## ribbon. Launch it directly: res://src/ui/style_test.tscn. Nothing else uses it,
## so the current look of the March, Camp and fight screens is unchanged.

const HERO_PATH: String = "res://data/heroes/%s.tres"

# Held as a member: a RefCounted table is freed when _ready returns otherwise.
var _table: HarmonyTable
var _look: Dictionary


func _ready() -> void:
	var file: FileAccess = FileAccess.open("res://data/config.json", FileAccess.READ)
	assert(file != null, "StyleTest: missing config")
	_look = JSON.parse_string(file.get_as_text())["style"]
	add_child(TwilightBackdrop.new())
	var enemy_layer := Node2D.new()
	enemy_layer.draw.connect(func() -> void:
		var enemy: Dictionary = _look["enemy"]
		AnimalShapes.draw_enemy(enemy_layer, enemy["id"],
				Transform2D(0.0, Vector2(float(enemy["x"]), float(enemy["foot_y"]))),
				Vector2(float(enemy["width"]), float(enemy["height"])), 0.0, false, _look))
	add_child(enemy_layer)
	var line := Line.new(Conductor.beats_per_bar)
	var ids: Array = _look["test"]["line"]
	for column in ids.size():
		if ids[column] != "":
			line.place(column, load(HERO_PATH % ids[column]) as HeroDef)
	_table = HarmonyTable.new(line)
	var view := LineView.new()
	view.animal_look = true
	add_child(view)
	view.bind(line, _table, Conductor.get_beat_length())
	line.connect_to(Conductor)
