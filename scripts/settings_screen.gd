extends Control
## Settings — Music / Sounds / Vibration toggles + Language
## (English / اردو). Stateless: refresh() UI dobara banata hai,
## is liye language toggle foran yahin nazar ata hai.

signal back_requested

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
	var title := UI.label(L.t("settings"), 34, UI.INK, true)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(title)
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(96, 0)
	top.add_child(pad)

	v.add_child(_row(L.t("music"), Save.music, func(on: bool) -> void:
		Save.set_music(on)
		Audio.set_music_enabled(on)
		refresh()
	))
	v.add_child(_row(L.t("sounds"), Save.sound, func(on: bool) -> void:
		Save.set_sound(on)
		refresh()
	))
	v.add_child(_row(L.t("vibration"), Save.vibration, func(on: bool) -> void:
		Save.set_vibration(on)
		if on:
			Audio.buzz(40)
		refresh()
	))

	# Language row — toggle button par doosri language ka naam
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 12)
	v.add_child(lrow)
	var ll := UI.label(L.t("language"), 26, UI.INK, true)
	ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ll.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lrow.add_child(ll)
	var lang_btn := UI.button("اردو" if Save.language == "en" else "English", 24, true)
	lang_btn.custom_minimum_size = Vector2(150, 58)
	lang_btn.pressed.connect(func() -> void:
		Save.set_language("ur" if Save.language == "en" else "en")
		refresh()
	)
	lrow.add_child(lang_btn)
	var cur := UI.label("English" if Save.language == "en" else "اردو", 22, UI.MUTED)
	cur.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(cur)

func _row(name: String, value: bool, on_toggle: Callable) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.panel_style(UI.PANEL, 16, UI.LINE))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	p.add_child(h)
	var l := UI.label(name, 26, UI.INK, true)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	var b := UI.button(L.t("on") if value else L.t("off"), 24, value)
	b.custom_minimum_size = Vector2(140, 58)
	b.pressed.connect(func() -> void: on_toggle.call(not value))
	h.add_child(b)
	return p
