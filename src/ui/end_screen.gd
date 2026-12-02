class_name EndScreen
extends CanvasLayer
## The win and loss screens: a flat fill, a title, a subtitle and one restart button.
## Marigold for a win, Silence (desaturated) for a loss (art bible sections 4 and 7).
## Implements design/game-brief.md Goal & fail state (story-004-fights): restart is one tap.
## Display only: it asks for a restart through [signal restart_requested].
##
## Usage:
## [codeblock]
## var end_screen := EndScreen.new()
## add_child(end_screen)
## end_screen.restart_requested.connect(run.restart)
## end_screen.show_end(true)
## [/codeblock]

## The player chose to start a fresh run.
signal restart_requested

const CONFIG_PATH: String = "res://data/config.json"

var _fill: ColorRect
var _title: Label
var _subtitle: Label
var _button: Button
var _cfg: Dictionary = {}
var _text: Dictionary = {}


func _init() -> void:
	layer = 10
	visible = false


func _ready() -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "EndScreen: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["end_screen"]
	_text = data["run"]["text"]
	_fill = ColorRect.new()
	_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fill)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", int(_cfg["gap_px"]))
	add_child(column)
	_title = _make_label(int(_cfg["title_size"]))
	_subtitle = _make_label(int(_cfg["subtitle_size"]))
	_button = Button.new()
	_button.text = _text["restart"]
	_button.custom_minimum_size = Vector2(0.0, float(_cfg["subtitle_size"]) * 2.0)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.add_theme_font_size_override("font_size", int(_cfg["subtitle_size"]))
	_button.pressed.connect(func() -> void: restart_requested.emit())
	column.add_child(_title)
	column.add_child(_subtitle)
	column.add_child(_button)


## Shows the win screen when [param won] is true, else the loss screen.
## Example: [code]end_screen.show_end(false)[/code]
func show_end(won: bool) -> void:
	var prefix: String = "win" if won else "lose"
	var fill := Color(_cfg[prefix + "_fill"])
	fill.a = float(_cfg["fill_alpha"])
	_fill.color = fill
	var text_colour := Color(_cfg[prefix + "_text"])
	for label: Label in [_title, _subtitle]:
		label.add_theme_color_override("font_color", text_colour)
	_title.text = _text[prefix + "_title"]
	_subtitle.text = _text[prefix + "_subtitle"]
	visible = true
	_button.grab_focus()


## Hides the screen. Example: [code]end_screen.hide_end()[/code]
func hide_end() -> void:
	visible = false


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	return label
