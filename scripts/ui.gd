class_name UI
extends RefCounted
## Garden Queens design system — Deep Emerald #003B2F + Soft Mint
## White #C8F2E4 + Vibrant Crimson #F21D24 (user palette, Dec 2026).
## Premium tokens + helpers: labels, buttons (real pressed states +
## scale bounce), panels with soft shadow, HUD chips, crown geometry.

# --- Palette tokens -------------------------------------------------
# User palette (Dec 2026): Deep Emerald #003B2F primary, Soft Mint
# White #C8F2E4 surfaces, Vibrant Crimson #F21D24 sharp accent.
const BG := Color("#EAFBF3")          # mint-white (top of gradient)
const BG_BOT := Color("#B7E7D0")      # deeper mint (bottom of gradient)
const PANEL := Color("#F5FEF9")
const INK := Color("#003B2F")         # deep emerald — headings + body
const MUTED := Color("#3D5A4C")       # readable on mint
const ACCENT := Color("#003B2F")      # primary button fill = emerald
const ACCENT_DARK := Color("#003B2F") # board frame = emerald
const DEEP := Color("#003B2F")        # rich card emerald
const DEEP_SOFT := Color("#0B5741")
const CREAM_TEXT := Color("#E9FBF2")  # text on emerald
const SAGE_TEXT := Color("#A9DCC3")   # secondary text on emerald
const GOLD := Color("#F21D24")        # crimson (token name kept — stars/crowns/rings)
const GOLD_DEEP := Color("#B30F14")
const GOLD_SOFT := Color("#FF7A7E")
const CRIMSON := Color("#F21D24")
const CRIMSON_DARK := Color("#8F0E12")
const LINE := Color("#9CC9B2")
const DANGER := Color("#F21D24")
const MARK := Color("#5F7263")
const LOCKED_BG := Color("#D9EDE1")
const SHADOW := Color(0.0, 0.23, 0.16, 0.20)

const REGIONS: Array[Color] = [
	Color("#F5B8C6"), Color("#FADF94"), Color("#AEDC9C"), Color("#97D8C2"),
	Color("#9DC2EE"), Color("#CDB4EC"), Color("#FFBE96"), Color("#FFA294"),
	Color("#D5E48F"), Color("#EBA9D8"),
]

# --- Labels -----------------------------------------------------------

static func label(text: String, size: int, color: Color = INK, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if bold:
		l.add_theme_font_override("font", _bold_font())
	if Save.language == "ur":
		# Default font me Arabic glyphs nahi — device ke system fonts
		# (Android par Noto Naskh/Nastaliq) se Urdu render karo.
		l.add_theme_font_override("font", _urdu_font(bold))
	return l

static func _bold_font() -> Font:
	# System bold font — koi external font file nahi.
	var f := SystemFont.new()
	f.font_weight = 700
	return f

static var _ur_fonts: Dictionary = {}

static func _urdu_font(bold: bool) -> Font:
	var key := "b" if bold else "r"
	if _ur_fonts.has(key):
		return _ur_fonts[key]
	var f := SystemFont.new()
	f.font_names = PackedStringArray([
		"Noto Nastaliq Urdu", "Noto Naskh Arabic", "Droid Arabic Naskh",
		"Traditional Arabic", "Arial"])
	if bold:
		f.font_weight = 700
	_ur_fonts[key] = f
	return f

## Language badalne ke baad mojooda controls par font dobara lagao
## (labels/buttons dobara banaye baghair).
static func apply_lang_font(c: Control, bold: bool) -> void:
	if Save.language == "ur":
		c.add_theme_font_override("font", _urdu_font(bold))
	elif bold:
		c.add_theme_font_override("font", _bold_font())
	else:
		c.remove_theme_font_override("font")

# --- Buttons ----------------------------------------------------------

static func button(text: String, size: int = 26, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.custom_minimum_size = Vector2(0, 58)
	style_button(b, primary, false)
	# Asal pressed feel: halka sa shrink on press-down, spring back on release.
	b.button_down.connect(func() -> void:
		b.pivot_offset = b.size * 0.5
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2(0.95, 0.95), 0.06)
	)
	b.button_up.connect(func() -> void:
		b.pivot_offset = b.size * 0.5
		var tw := b.create_tween()
		tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(b, "scale", Vector2.ONE, 0.16)
	)
	# Har button par soft tap sound (Sounds setting se band hota hai).
	b.pressed.connect(func() -> void:
		if Save.sound:
			Sfx.tap(b)
	)
	return b

## Crimson CTA — Play jaisi sharp actions ke liye (bare area par nahi,
## sirf punch ke liye).
static func crimson_button(text: String, size: int = 26) -> Button:
	var b := button(text, size, false)
	var normal := StyleBoxFlat.new()
	normal.bg_color = CRIMSON
	normal.border_color = CRIMSON_DARK
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(16)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	normal.shadow_color = SHADOW
	normal.shadow_size = 4
	normal.shadow_offset = Vector2(0, 2)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = CRIMSON.lightened(0.10)
	hover.shadow_size = 5
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = GOLD_DEEP
	pressed.shadow_size = 1
	pressed.shadow_offset = Vector2(0, 1)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#E1EFE6")
	disabled.border_color = LINE
	disabled.shadow_size = 0
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color("#6E8577"))
	return b

static func style_button(b: Button, primary: bool, selected: bool) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = ACCENT if primary else PANEL
	normal.border_color = ACCENT_DARK if primary else LINE
	normal.set_border_width_all(2)
	if selected:
		normal.border_color = GOLD
		normal.set_border_width_all(3)
	normal.set_corner_radius_all(16)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	normal.shadow_color = SHADOW
	normal.shadow_size = 4
	normal.shadow_offset = Vector2(0, 2)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = (ACCENT.lightened(0.12) if primary else Color("#E2F7EA"))
	hover.shadow_size = 5
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = (Color("#002A21") if primary else Color("#CFEDDC"))
	pressed.shadow_size = 1
	pressed.shadow_offset = Vector2(0, 1)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#E1EFE6")
	disabled.border_color = LINE
	disabled.shadow_size = 0
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var fg := Color.WHITE if primary else INK
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_disabled_color", Color("#6E8577"))

# --- Panels / chips -----------------------------------------------------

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
	s.shadow_color = SHADOW
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	return s

## HUD chip: chhota caption + bari bold value. Value label meta "value" me.
static func chip(caption: String) -> PanelContainer:
	var p := PanelContainer.new()
	var s := panel_style(PANEL, 14, LINE)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 7
	s.content_margin_bottom = 7
	s.shadow_size = 3
	p.add_theme_stylebox_override("panel", s)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	p.add_child(v)
	var cap := label(caption, 15, GOLD_DEEP, true)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(cap)
	var val := label("—", 25, INK, true)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(val)
	p.set_meta("value", val)
	p.set_meta("caption", cap)
	return p

static func chip_value(p: PanelContainer) -> Label:
	return p.get_meta("value") as Label

## Crown geometry (board + icons share karte hain) --------------------

## Web CROWN_SVG path (24×19) ko rect ke centre me scale karke points.
static func crown_points(rect: Rect2, scale_factor: float = 1.0, y_off: float = 0.0) -> PackedVector2Array:
	var pad := rect.size.x * 0.16
	var w := (rect.size.x - pad * 2.0) * scale_factor
	var h := w * 19.0 / 24.0
	var cx := rect.position.x + rect.size.x * 0.5
	var cy := rect.position.y + rect.size.y * 0.5 + y_off
	var ox := cx - w * 0.5
	var oy := cy - h * 0.5
	var raw := [
		Vector2(2, 16.5), Vector2(0.8, 5.2), Vector2(6.4, 9), Vector2(12, 2.2),
		Vector2(17.6, 9), Vector2(23.2, 5.2), Vector2(22, 16.5),
		Vector2(22, 18.5), Vector2(2, 18.5),
	]
	var pts := PackedVector2Array()
	for p in raw:
		pts.append(Vector2(ox + p.x / 24.0 * w, oy + p.y / 19.0 * h))
	return pts
