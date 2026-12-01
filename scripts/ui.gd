class_name UI
extends RefCounted
## Serene palette + chhote UI helpers (DBW ke ui_factory pattern par).

const BG := Color("#F3F1E7")
const PANEL := Color("#FFFDF6")
const INK := Color("#26332A")
const MUTED := Color("#5C6656")
const ACCENT := Color("#2E7D46")
const ACCENT_DARK := Color("#1F5C32")
const GOLD := Color("#C08A12")
const LINE := Color("#D9DCC4")

static func label(text: String, size: int, color: Color = INK, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if bold:
		l.add_theme_font_override("font", _bold_font())
	return l

static func _bold_font() -> Font:
	# System bold font — koi external font file nahi.
	var f := SystemFont.new()
	f.font_weight = 700
	return f

static func button(text: String, size: int = 26, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	var normal := StyleBoxFlat.new()
	normal.bg_color = ACCENT if primary else PANEL
	normal.border_color = ACCENT_DARK if primary else LINE
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = (ACCENT.lightened(0.12) if primary else Color("#F4F1E2"))
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = (ACCENT_DARK if primary else Color("#EAE5CE"))
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_color_override("font_color", Color.WHITE if primary else INK)
	b.add_theme_color_override("font_hover_color", Color.WHITE if primary else INK)
	b.add_theme_color_override("font_pressed_color", Color.WHITE if primary else INK)
	return b

static func panel_style(bg: Color = PANEL, radius: int = 18, border: Color = LINE) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 16
	s.content_margin_bottom = 16
	return s

const DANGER := Color("#C0392B")
const GOLD_SOFT := Color("#E9C766")
const MARK := Color("#7A8574")
const REGIONS: Array[Color] = [
	Color("#F6C3CF"), Color("#FBE3A1"), Color("#B7E0A8"), Color("#A3DCC9"),
	Color("#A9C8F0"), Color("#D5C2EF"), Color("#FFC9A3"), Color("#FFAB9E"),
	Color("#DDE89A"), Color("#EFB7DD"),
]
