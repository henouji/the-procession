class_name CrescendoMeter
extends CanvasLayer
## The Crescendo meter: a labelled bar on an Ink card in the top-right corner,
## above the fight, camp offer and reorder screens (design/art/art-bible.md
## sections 4 and 7). Implements design/game-brief.md Your systems: Crescendo
## (story-009-crescendo-thin). The bar's full scale is the top sky tier threshold, with a
## tick at each lower one (story-011-crescendo-built-out). Display only: it reads the
## meter and takes no input.
##
## Usage:
## [codeblock]
## var meter := CrescendoMeter.new()
## add_child(meter)
## meter.bind(crescendo)
## [/codeblock]

const CONFIG_PATH: String = "res://data/config.json"

var _crescendo: Crescendo
var _cfg: Dictionary = {}
var _stationery: Dictionary = {}
var _board: Control


func _init() -> void:
	layer = 7


func _ready() -> void:
	var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
	assert(file != null, "CrescendoMeter: missing %s" % CONFIG_PATH)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	_cfg = data["crescendo"]
	_stationery = Stationery.section(data)
	_board = Control.new()
	_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.draw.connect(_draw_meter)
	add_child(_board)


## Shows [param crescendo]'s meter and follows it. Call after adding to the tree.
## Example: [code]meter.bind(crescendo)[/code]
func bind(crescendo: Crescendo) -> void:
	_crescendo = crescendo
	crescendo.meter_changed.connect(func(_value: int) -> void: _board.queue_redraw())
	_board.queue_redraw()


func _draw_meter() -> void:
	if _crescendo == null:
		return
	var pad: float = float(_cfg["pad_px"])
	var width: float = float(_cfg["width_px"])
	var bar_h: float = float(_cfg["bar_h_px"])
	var font_size: int = int(_cfg["font_size"])
	var font: Font = ThemeDB.fallback_font
	var text_h: float = font.get_height(font_size)
	var plate_size := Vector2(width + pad * 2.0, text_h + bar_h + pad * 3.0)
	var origin := Vector2(_board.size.x - float(_cfg["margin_right_px"]) - plate_size.x,
			float(_cfg["margin_top_px"]))
	var bone := Color(_stationery["bone"])
	_board.draw_style_box(Stationery.card(_stationery, plate_size.y), Rect2(origin, plate_size))
	_board.draw_string(font, origin + Vector2(pad, pad + font.get_ascent(font_size)),
			_cfg["text"]["label"], HORIZONTAL_ALIGNMENT_LEFT, width, font_size, bone)
	var bar := Rect2(origin + Vector2(pad, pad * 2.0 + text_h), Vector2(width, bar_h))
	var full: int = _crescendo.stem_thresholds[-1]
	var fraction: float = clampf(float(_crescendo.meter) / full, 0.0, 1.0)
	_board.draw_rect(Rect2(bar.position, Vector2(width * fraction, bar_h)),
			Color(_cfg["fill_colour"]))
	# A tick at each tier threshold below the full scale: Ink over the fill, Bone over
	# the empty bar.
	var tick_px: float = float(_cfg["outline_px"])
	for threshold in _crescendo.stem_thresholds.slice(0, -1):
		var x: float = bar.position.x + width * float(threshold) / full
		var colour: Color = Color(_stationery["ink"]) if _crescendo.meter >= threshold else bone
		_board.draw_rect(Rect2(x - tick_px * 0.5, bar.position.y, tick_px, bar_h), colour)
	_board.draw_rect(bar, bone, false, float(_cfg["outline_px"]))
