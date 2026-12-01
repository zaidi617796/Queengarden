extends Control
## Home menu — splash ke baad pehli screen. Crown logo, title,
## Play (crimson CTA), Daily Challenge, How to Play, Settings.
## Stateless: refresh() poori UI dobara banata hai (language
## badalne par fonts/text sab fresh).

signal play_requested
signal daily_requested
signal howto_requested
signal settings_requested

class CrownDraw:
	extends Control
	var col: Color
	func _init(c: Color = UI.GOLD) -> void:
		col = c
		custom_minimum_size = Vector2(120, 92)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		draw_colored_polygon(UI.crown_points(Rect2(Vector2.ZERO, size), 1.15, 0.0), col)

var _root: MarginContainer

func _ready() -> void:
	_root = MarginContainer.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_theme_constant_override("margin_left", 30)
	_root.add_theme_constant_override("margin_right", 30)
	_root.add_theme_constant_override("margin_top", 40)
	_root.add_theme_constant_override("margin_bottom", 30)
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

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 26)
	v.add_child(spacer)
	var crown_row := CenterContainer.new()
	crown_row.add_child(CrownDraw.new(UI.GOLD))
	v.add_child(crown_row)
	var title := UI.label("Garden Queens", 58, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var rule := HSeparator.new()
	var rule_style := StyleBoxLine.new()
	rule_style.color = UI.GOLD
	rule_style.thickness = 3
	rule.add_theme_stylebox_override("separator", rule_style)
	v.add_child(rule)
	var tag := UI.label(L.t("tagline"), 22, UI.MUTED)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(tag)

	var status := UI.label(_status_text(), 21, UI.ACCENT_DARK, true)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(status)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 10)
	v.add_child(gap)

	var play := UI.crimson_button(L.t("play"), 30)
	play.pressed.connect(func() -> void: play_requested.emit())
	v.add_child(play)
	var daily := UI.button(L.t("daily"), 27, true)
	daily.pressed.connect(func() -> void: daily_requested.emit())
	v.add_child(daily)
	var howto := UI.button(L.t("howto"), 27)
	howto.pressed.connect(func() -> void: howto_requested.emit())
	v.add_child(howto)
	var settings := UI.button(L.t("settings"), 27)
	settings.pressed.connect(func() -> void: settings_requested.emit())
	v.add_child(settings)

func _status_text() -> String:
	var today := Daily.today()
	var done := Daily.done_on(Save.daily, today)
	var streak := Daily.live_streak(Save.daily, today)
	var parts: Array = []
	parts.append(L.t("daily_done") if done else L.t("daily_today"))
	if streak > 0:
		parts.append(L.t("streak_fmt") % streak)
	return " · ".join(parts)
