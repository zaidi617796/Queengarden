extends Control
## Level select — 10-level garden path. Rich cards: completed = deep
## green + gold, unlocked = cream + green, locked = muted lekin
## READABLE text + drawn lock. Upar crown + progress dots.

signal level_selected(idx: int)
signal menu_requested

var _grid: GridContainer
var _dots: HBoxContainer
var _foot: Label
var _sub: Label
var _how: Label
var _menu_btn: Button

class CrownIcon:
	extends Control
	var col: Color
	func _init(c: Color = UI.GOLD) -> void:
		col = c
		custom_minimum_size = Vector2(62, 46)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		draw_colored_polygon(UI.crown_points(Rect2(Vector2.ZERO, size), 1.2, 0.0), col)

class LockIcon:
	extends Control
	func _init() -> void:
		custom_minimum_size = Vector2(20, 26)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var col := Color("#5A6650")
		draw_arc(Vector2(size.x * 0.5, size.y * 0.40), size.x * 0.30, PI, TAU, 24, col, 3.0, true)
		var body := StyleBoxFlat.new()
		body.bg_color = col
		body.set_corner_radius_all(4)
		draw_style_box(body, Rect2(Vector2(size.x * 0.13, size.y * 0.38), Vector2(size.x * 0.74, size.y * 0.52)))

func _ready() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)
	_menu_btn = UI.button(L.t("levels_back"), 22)
	_menu_btn.pressed.connect(func() -> void: menu_requested.emit())
	top.add_child(_menu_btn)
	var crown_row := CenterContainer.new()
	crown_row.add_child(CrownIcon.new(UI.GOLD))
	vbox.add_child(crown_row)
	var title := UI.label("Garden Queens", 56, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var rule := HSeparator.new()
	var rule_style := StyleBoxLine.new()
	rule_style.color = UI.GOLD
	rule_style.thickness = 3
	rule.add_theme_stylebox_override("separator", rule_style)
	vbox.add_child(rule)
	_sub = UI.label(L.t("tagline"), 23, UI.MUTED)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_sub)
	_how = UI.label(L.t("how_line"), 21, UI.MUTED)
	_how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_how)

	_dots = HBoxContainer.new()
	_dots.alignment = BoxContainer.ALIGNMENT_CENTER
	_dots.add_theme_constant_override("separation", 7)
	vbox.add_child(_dots)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	_foot = UI.label("", 21, UI.MUTED)
	_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_foot)
	refresh()

func _star_str(s: int) -> String:
	var out := ""
	for i in 3:
		out += "★" if i < s else "☆"
	return out

func _badge(num: int, bg: Color, fg: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(20)
	s.content_margin_left = 4
	s.content_margin_right = 4
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", s)
	p.custom_minimum_size = Vector2(42, 42)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var l := UI.label(str(num), 23, fg, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p

func _card(i: int, stars: int, locked: bool, is_next: bool) -> PanelContainer:
	var card := PanelContainer.new()
	# Explicit width: autowrap labels ka min-width is build me 1 ata
	# hai, is liye card ki chaudai khud tay karni hai (2 col = 654 ≤ 660).
	card.custom_minimum_size = Vector2(320, 138)
	var name_col := UI.INK
	var meta_col := UI.MUTED
	var style: StyleBoxFlat
	if stars > 0:
		style = UI.panel_style(UI.DEEP, 18, UI.GOLD_DEEP)
		name_col = UI.CREAM_TEXT
		meta_col = UI.SAGE_TEXT
	elif locked:
		style = UI.panel_style(UI.LOCKED_BG, 18, UI.LINE)
		style.shadow_size = 2
	else:
		style = UI.panel_style(UI.PANEL, 18, UI.GOLD if is_next else UI.ACCENT)
		if is_next:
			style.set_border_width_all(3)
	style.content_margin_left = 15
	style.content_margin_right = 15
	style.content_margin_top = 13
	style.content_margin_bottom = 13
	card.add_theme_stylebox_override("panel", style)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	card.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)
	var badge_bg := UI.GOLD if stars > 0 else (UI.ACCENT if not locked else Color("#B4B89F"))
	var badge_fg := UI.DEEP if stars > 0 else Color.WHITE
	top.add_child(_badge(i + 1, badge_bg, badge_fg))
	var name_l := UI.label(GardenPuzzle.level_name(i), 23, name_col, true)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.add_child(name_l)
	var meta := UI.label(L.t("garden_fmt") % [GardenPuzzle.level_size(i), GardenPuzzle.level_size(i)], 18, meta_col)
	v.add_child(meta)
	if stars > 0:
		var st := UI.label(_star_str(stars), 26, UI.GOLD_SOFT)
		v.add_child(st)
	elif locked:
		var lrow := HBoxContainer.new()
		lrow.add_theme_constant_override("separation", 7)
		v.add_child(lrow)
		lrow.add_child(LockIcon.new())
		var lt := UI.label(L.t("locked"), 16, Color("#44604F"))
		lt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lrow.add_child(lt)
	elif is_next:
		var play := UI.label(L.t("tap_play"), 19, UI.ACCENT_DARK, true)
		v.add_child(play)
	else:
		var open_l := UI.label(L.t("open_unfinished"), 17, meta_col)
		v.add_child(open_l)

	# Poori card clickable — upar transparent button, press par halki tint
	var b := Button.new()
	b.text = ""
	b.disabled = locked
	var empty := StyleBoxEmpty.new()
	b.add_theme_stylebox_override("normal", empty)
	b.add_theme_stylebox_override("hover", empty)
	b.add_theme_stylebox_override("focus", empty)
	var press := StyleBoxFlat.new()
	press.bg_color = Color(1, 1, 1, 0.14) if stars > 0 else Color(0.10, 0.20, 0.10, 0.10)
	press.set_corner_radius_all(18)
	b.add_theme_stylebox_override("pressed", press)
	b.add_theme_stylebox_override("disabled", empty)
	var idx := i
	b.pressed.connect(func() -> void: level_selected.emit(idx))
	card.add_child(b)
	return card

func refresh() -> void:
	if _grid == null:
		return
	# Header texts/fonts — language toggle ke baad fresh
	if _menu_btn != null:
		_menu_btn.text = L.t("levels_back")
		UI.apply_lang_font(_menu_btn, false)
		_sub.text = L.t("tagline")
		UI.apply_lang_font(_sub, false)
		_how.text = L.t("how_line")
		UI.apply_lang_font(_how, false)
		UI.apply_lang_font(_foot, false)
	for ch in _grid.get_children():
		ch.queue_free()
	for ch in _dots.get_children():
		ch.queue_free()
	var next_idx := -1
	for i in GardenPuzzle.level_count():
		if Save.is_unlocked(i) and Save.best_stars(i) == 0:
			next_idx = i
			break
	for i in GardenPuzzle.level_count():
		var stars := Save.best_stars(i)
		var locked := not Save.is_unlocked(i)
		_grid.add_child(_card(i, stars, locked, i == next_idx))
		var dot := PanelContainer.new()
		var ds := StyleBoxFlat.new()
		ds.set_corner_radius_all(7)
		if stars > 0:
			ds.bg_color = UI.GOLD
		elif not locked:
			ds.bg_color = UI.ACCENT
		else:
			ds.bg_color = Color("#C9CCB2")
		dot.add_theme_stylebox_override("panel", ds)
		dot.custom_minimum_size = Vector2(15, 15)
		_dots.add_child(dot)
	var done := Save.finished_count()
	if done == GardenPuzzle.level_count():
		_foot.text = L.t("foot_all")
	elif done > 0:
		_foot.text = (L.t("foot_some") % done) + " " + L.t("foot_legend")
	else:
		_foot.text = L.t("foot_legend")
