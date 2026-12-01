extends Control
## How to Play — static visual rules screen (user ka faisla:
## koi coach/teacher nahi). Teen rules chhote drawn diagrams ke
## saath: row / column / colour bed me ek queen, aur queens ka
## aapas me na chhoona. Stateless: refresh() UI dobara banata hai.

signal back_requested

const REGIONS: Array = [
	[0, 0, 0, 1],
	[0, 3, 1, 1],
	[2, 3, 3, 1],
	[2, 3, 3, 3],
]
const SOLUTION: Array = [1, 3, 0, 2] # row -> queen column

class Diagram:
	extends Control
	var kind: String
	func _init(k: String) -> void:
		kind = k
		custom_minimum_size = Vector2(148, 148)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var n := 4
		var cs := size.x / float(n)
		for r in n:
			for c in n:
				var rect := Rect2(c * cs, r * cs, cs, cs)
				var col: Color = UI.REGIONS[int(REGIONS[r][c]) % UI.REGIONS.size()]
				draw_rect(rect, col)
				draw_rect(rect, Color(0.0, 0.23, 0.16, 0.18), false, 1.0)
		# Highlight — rule ke mutabiq unit
		match kind:
			"row":
				draw_rect(Rect2(0, cs, size.x, cs), Color(UI.DEEP, 0.20))
				draw_rect(Rect2(0, cs, size.x, cs), UI.DEEP, false, 3.0)
			"col":
				draw_rect(Rect2(3 * cs, 0, cs, size.y), Color(UI.DEEP, 0.20))
				draw_rect(Rect2(3 * cs, 0, cs, size.y), UI.DEEP, false, 3.0)
			"bed":
				for r in n:
					for c in n:
						if int(REGIONS[r][c]) == 1:
							var rect := Rect2(c * cs, r * cs, cs, cs)
							draw_rect(rect, Color(UI.DEEP, 0.22))
							draw_rect(rect, UI.DEEP, false, 3.0)
		if kind == "touch":
			_crown(Rect2(2 * cs, 2 * cs, cs, cs))
			_crown(Rect2(3 * cs, 3 * cs, cs, cs))
			# Laal ✕ — ye do saath nahi baith sakti
			var cen := Vector2(2.5 * cs, 2.5 * cs)
			var h := cs * 0.30
			draw_line(cen + Vector2(-h, -h), cen + Vector2(h, h), UI.CRIMSON, 6.0, true)
			draw_line(cen + Vector2(h, -h), cen + Vector2(-h, h), UI.CRIMSON, 6.0, true)
		else:
			_crown(Rect2(SOLUTION[1] * cs, cs, cs, cs))
	func _crown(rect: Rect2) -> void:
		draw_colored_polygon(UI.crown_points(rect, 1.0, rect.size.y * 0.05), Color(0.08, 0.12, 0.05, 0.25))
		draw_colored_polygon(UI.crown_points(rect, 1.0, 0.0), UI.CRIMSON)

var _root: MarginContainer

func _ready() -> void:
	_root = MarginContainer.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_theme_constant_override("margin_left", 26)
	_root.add_theme_constant_override("margin_right", 26)
	_root.add_theme_constant_override("margin_top", 24)
	_root.add_theme_constant_override("margin_bottom", 24)
	add_child(_root)
	refresh()

func refresh() -> void:
	if _root == null:
		return
	for ch in _root.get_children():
		_root.remove_child(ch)
		ch.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_root.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)
	var back := UI.button("‹ " + L.t("back"), 24)
	back.pressed.connect(func() -> void: back_requested.emit())
	top.add_child(back)
	var title := UI.label(L.t("howto_title"), 34, UI.INK, true)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(title)
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(96, 0)
	top.add_child(pad)

	var rules: Array = [
		["row", L.t("rule_row")],
		["col", L.t("rule_col")],
		["bed", L.t("rule_bed")],
		["touch", L.t("rule_touch")],
	]
	for item in rules:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		v.add_child(row)
		row.add_child(Diagram.new(String(item[0])))
		var t := UI.label(String(item[1]), 24, UI.INK, true)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(t)

	var note := PanelContainer.new()
	note.add_theme_stylebox_override("panel", UI.panel_style(UI.PANEL, 16, UI.LINE))
	v.add_child(note)
	var nl := UI.label(L.t("howto_note"), 22, UI.MUTED)
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_child(nl)
