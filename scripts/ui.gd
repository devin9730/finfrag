# Colours, letters and the parts that the menus and the score display are made of.
class_name Ui
extends RefCounted

const TIN := Color("#ffc62e")
const RED := Color("#e2382d")
const CREAM := Color("#fff6dc")
const DEEP := Color("#06262e")
const SEA := Color("#0d4752")
const INK := Color("#14212a")
const PALE := Color("#a9d3d1")
const GLASS := Color(0, 0.11, 0.14, 0.66)

static var _plain: SystemFont
static var _big: SystemFont


static func plain() -> Font:
	if _plain == null:
		_plain = SystemFont.new()
		_plain.font_names = PackedStringArray(["Barlow Condensed", "Bahnschrift", "Arial Narrow", "Roboto Condensed", "Arial"])
		_plain.font_weight = 600
		_plain.font_stretch = 75
	return _plain


static func big() -> Font:
	if _big == null:
		_big = SystemFont.new()
		_big.font_names = PackedStringArray(["Bowlby One", "Impact", "Haettenschweiler", "Arial Black"])
	return _big


static func box(c: Color, radius := 6, pad := Vector2(10, 6)) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = c
	b.set_corner_radius_all(radius)
	b.content_margin_left = pad.x
	b.content_margin_right = pad.x
	b.content_margin_top = pad.y
	b.content_margin_bottom = pad.y
	return b


static func edged(c: Color, radius := 6, pad := Vector2(10, 6), edge := TIN, width := 3) -> StyleBoxFlat:
	var b := box(c, radius, pad)
	b.set_border_width_all(width)
	b.border_color = edge
	return b


static func label(text := "", size := 18, c := CREAM, heavy := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", big() if heavy else plain())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# a label that wraps its lines to the width it is given
static func words(text := "", size := 18, c := CREAM) -> Label:
	var l := label(text, size, c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func shadowed(l: Label) -> Label:
	l.add_theme_color_override("font_shadow_color", Color(0, 0.08, 0.11, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


static func paint(b: Button, c: Color, over: Color, text := CREAM, radius := 8, pad := Vector2(14, 8)) -> void:
	b.add_theme_stylebox_override("normal", box(c, radius, pad))
	b.add_theme_stylebox_override("hover", box(over, radius, pad))
	b.add_theme_stylebox_override("pressed", box(over, radius, pad))
	b.add_theme_stylebox_override("hover_pressed", box(over, radius, pad))
	b.add_theme_stylebox_override("disabled", box(c.lerp(Color(0.2, 0.22, 0.23), 0.7), radius, pad))
	b.add_theme_stylebox_override("focus", _ring(radius))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, text)
	b.add_theme_color_override("font_disabled_color", Color(text, 0.6))


static func _ring(radius: int) -> StyleBoxFlat:
	var f := StyleBoxFlat.new()
	f.draw_center = false
	f.set_corner_radius_all(radius)
	f.set_border_width_all(2)
	f.border_color = Color.WHITE
	return f


# the big red button
static func go(text: String, what: Callable, size := 26) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", big())
	b.add_theme_font_size_override("font_size", size)
	paint(b, RED, Color("#f34a3e"), Color.WHITE)
	b.custom_minimum_size.y = 58
	b.pressed.connect(what)
	return b


static func alt(text: String, what: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", plain())
	b.add_theme_font_size_override("font_size", 19)
	paint(b, SEA, Color("#15606e"))
	b.custom_minimum_size.y = 44
	b.pressed.connect(what)
	return b


static func field(hint: String, most := 0) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = hint
	e.max_length = most
	e.add_theme_font_override("font", plain())
	e.add_theme_font_size_override("font_size", 19)
	e.add_theme_color_override("font_color", CREAM)
	e.add_theme_color_override("font_placeholder_color", Color(PALE, 0.75))
	e.add_theme_stylebox_override("normal", box(SEA))
	e.add_theme_stylebox_override("read_only", box(DEEP.lightened(0.05)))
	e.add_theme_stylebox_override("focus", _ring(6))
	e.custom_minimum_size.y = 42
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return e


static func column(gap := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v


static func row(gap := 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return h
