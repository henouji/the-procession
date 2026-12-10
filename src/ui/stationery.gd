class_name Stationery
extends RefCounted
## The "funeral stationery" UI pieces (design/art/art-bible.md sections 3, 4 and
## 7, story-014-art-bible-pass): Ink cards with thick borders, swallowtail
## ribbons, the hero HP ribbon, card buttons and the display serif. Nothing here
## glows or animates. Every function takes the [code]stationery[/code] section of
## data/config.json as [param cfg].
##
## Usage:
## [codeblock]
## canvas.draw_style_box(Stationery.card(cfg, rect.size.y), rect)
## [/codeblock]


## The [code]stationery[/code] section of the whole config [param data], with
## [code]style.hud[/code] laid over it when [code]style.enabled[/code] is true: the
## animal look's dark plum plates, warm rims and cream text (story 017).
## Example: [code]_stationery = Stationery.section(data)[/code]
static func section(data: Dictionary) -> Dictionary:
	var cfg: Dictionary = data["stationery"].duplicate()
	if bool(data["style"]["enabled"]):
		cfg.merge(data["style"]["hud"], true)
	return cfg


## An Ink card [param height] pixels tall with a thick border of
## [code]card_border[/code] (Ink in the old look, a warm rim in the animal look).
static func card(cfg: Dictionary, height: float) -> StyleBoxFlat:
	return bordered(cfg, height, Color(cfg["card_border"]), int(cfg["border_px"]))


## A card with a border of [param colour] and [param border_px], such as the
## thicker Brass border of a selection.
static func bordered(cfg: Dictionary, height: float, colour: Color, border_px: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(Color(cfg["ink"]), float(cfg["plate_alpha"]))
	box.border_color = colour
	box.set_border_width_all(border_px)
	box.set_corner_radius_all(roundi(height * float(cfg["corner_ratio"])))
	return box


## Dresses [param button] as a card: Bone text, Brass border on hover, press and focus.
static func style_button(button: Button, cfg: Dictionary, height: float, font_size: int) -> void:
	var brass := Color(cfg["brass"])
	var selected: StyleBoxFlat = bordered(cfg, height, brass, int(cfg["select_px"]))
	button.add_theme_stylebox_override("normal", card(cfg, height))
	button.add_theme_stylebox_override("hover",
			bordered(cfg, height, brass, int(cfg["border_px"])))
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("hover_pressed", selected)
	var focus: StyleBoxFlat = bordered(cfg, height, brass, int(cfg["select_px"]))
	focus.draw_center = false  # drawn over the other states
	button.add_theme_stylebox_override("focus", focus)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color",
			"font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color(cfg["bone"]))
	button.add_theme_font_size_override("font_size", font_size)


## The condensed display serif, for text of 28 px or more only: the bundled
## variable font at the configured OpenType axis values.
static func display_font(cfg: Dictionary) -> FontVariation:
	var font := FontVariation.new()
	font.base_font = load(cfg["display_font"]) as Font
	var server: TextServer = TextServerManager.get_primary_interface()
	var axes: Dictionary = {}
	for axis: String in cfg["display_axes"]:
		axes[server.name_to_tag(axis)] = float(cfg["display_axes"][axis])
	font.variation_opentype = axes
	return font


## A swallowtail outline filling [param rect], each end notched by [param notch].
static func swallowtail(rect: Rect2, notch: float) -> PackedVector2Array:
	var middle: float = rect.get_center().y
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
			Vector2(rect.end.x - notch, middle), rect.end, Vector2(rect.position.x, rect.end.y),
			Vector2(rect.position.x + notch, middle)])


## A banner: solid Ink swallowtail with its thick border and two flat Brass rules.
static func draw_ribbon(canvas: CanvasItem, rect: Rect2, notch: float, cfg: Dictionary) -> void:
	_draw_grown(canvas, swallowtail(rect, notch), float(cfg["border_px"]), Color(cfg["ink"]))
	var rule: float = float(cfg["rule_px"])
	var inset: float = float(cfg["rule_inset_px"])
	for y: float in [rect.position.y + inset, rect.end.y - inset - rule]:
		canvas.draw_rect(Rect2(rect.position.x + notch, y, rect.size.x - notch * 2.0, rule),
				Color(cfg["brass"]))


## The cream chord ribbon of the animal look: a tan tail piece dropped behind and
## swallowtailed at both ends, a cream plate over it, each with a dark border.
## [param rect] is the plate; the tails stick out [code]tail_w[/code] either side.
## [param look] is the [code]style.ribbon[/code] config section.
static func draw_cream_ribbon(canvas: CanvasItem, rect: Rect2, look: Dictionary) -> void:
	var border: float = float(look["border_px"])
	var ink := Color(look["ink"])
	var tail_w: float = float(look["tail_w"])
	var tails := Rect2(rect.position + Vector2(-tail_w, float(look["tail_drop"])),
			rect.size + Vector2(tail_w * 2.0, 0.0))
	var outline: PackedVector2Array = swallowtail(tails, float(look["notch"]))
	_draw_grown(canvas, outline, border, ink)
	canvas.draw_colored_polygon(outline, Color(look["tail"]))
	for part: PackedVector2Array in Geometry2D.offset_polygon(PackedVector2Array([rect.position,
			Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]),
			border, Geometry2D.JOIN_ROUND):
		canvas.draw_colored_polygon(part, ink)
	canvas.draw_rect(rect, Color(look["cream"]))


## A hero's HP: a thin swallowtail ribbon with a [code]hp_border[/code] edge over
## Ink, Bone for what is left, centred at [param top_centre]. [param fraction] is
## HP over max HP.
static func draw_hp_ribbon(canvas: CanvasItem, top_centre: Vector2, fraction: float,
		cfg: Dictionary) -> void:
	var ribbon: Dictionary = cfg["hp_ribbon"]
	var size := Vector2(float(ribbon["w"]), float(ribbon["h"]))
	var notch: float = float(ribbon["notch"])
	var rect := Rect2(top_centre - Vector2(size.x * 0.5, 0.0), size)
	_draw_grown(canvas, swallowtail(rect, notch), float(cfg["border_px"]),
			Color(cfg["hp_border"]))
	canvas.draw_colored_polygon(swallowtail(rect, notch), Color(cfg["ink"]))
	var inset: float = float(ribbon["inset"])
	var bar: Rect2 = rect.grow_individual(-notch, -inset, -notch, -inset)
	bar.size.x *= clampf(fraction, 0.0, 1.0)
	canvas.draw_rect(bar, Color(cfg["bone"]))


static func _draw_grown(canvas: CanvasItem, outline: PackedVector2Array, grow: float,
		colour: Color) -> void:
	for part: PackedVector2Array in Geometry2D.offset_polygon(outline, grow):
		canvas.draw_colored_polygon(part, colour)
