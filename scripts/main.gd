extends Control
## App shell — splash → home menu → levels / game / how-to /
## settings ke darmiyan navigation.

const LevelSelect := preload("res://scripts/level_select.gd")
const GameScreen := preload("res://scripts/game_screen.gd")
const MenuScreen := preload("res://scripts/menu.gd")
const SettingsScreen := preload("res://scripts/settings_screen.gd")
const HowToScreen := preload("res://scripts/howto_screen.gd")

var screens: Dictionary = {}
var current: Control = null
var _splash: Control = null

class SplashCrown:
	extends Control
	var col: Color
	func _init(c: Color) -> void:
		col = c
		custom_minimum_size = Vector2(170, 128)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		draw_colored_polygon(UI.crown_points(Rect2(Vector2.ZERO, size), 1.15, 0.0), col)

func _ready() -> void:
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	# Soft vertical gradient — mint-white se deeper mint tak
	var grad := Gradient.new()
	grad.set_color(0, UI.BG)
	grad.set_color(1, UI.BG_BOT)
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	gtex.width = 64
	gtex.height = 512
	var bg := TextureRect.new()
	bg.texture = gtex
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_add_screen("menu", MenuScreen.new())
	_add_screen("levels", LevelSelect.new())
	_add_screen("game", GameScreen.new())
	_add_screen("howto", HowToScreen.new())
	_add_screen("settings", SettingsScreen.new())

	screens["menu"].play_requested.connect(func() -> void: show_screen("levels"))
	screens["menu"].daily_requested.connect(_on_daily)
	screens["menu"].howto_requested.connect(func() -> void: show_screen("howto"))
	screens["menu"].settings_requested.connect(func() -> void: show_screen("settings"))
	screens["levels"].level_selected.connect(_on_level_selected)
	screens["levels"].menu_requested.connect(func() -> void: show_screen("menu"))
	screens["game"].back_requested.connect(_on_game_back)
	screens["game"].next_requested.connect(func(idx: int) -> void: screens["game"].start_level(idx))
	screens["howto"].back_requested.connect(func() -> void: show_screen("menu"))
	screens["settings"].back_requested.connect(func() -> void: show_screen("menu"))

	show_screen("menu")
	_show_splash()

func _add_screen(id: String, s: Control) -> void:
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.visible = false
	add_child(s)
	screens[id] = s

func show_screen(id: String) -> void:
	if current != null:
		current.visible = false
	current = screens[id]
	current.visible = true
	if current.has_method("refresh"):
		current.call("refresh")
	# Halki si transition — fade + rise
	current.modulate.a = 0.0
	current.position.y = 18.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(current, "modulate:a", 1.0, 0.28)
	tw.tween_property(current, "position:y", 0.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_level_selected(idx: int) -> void:
	show_screen("game")
	screens["game"].start_level(idx)

func _on_daily() -> void:
	show_screen("game")
	screens["game"].start_daily(Daily.today())

func _on_game_back() -> void:
	if bool(screens["game"].daily_mode):
		show_screen("menu")
	else:
		show_screen("levels")

# --- Splash -------------------------------------------------------------
# Branded splash: cream page, golden crown, title + loading bar.
# ~1.5 s me fade out; tap par foran skip.

func _show_splash() -> void:
	_splash = Control.new()
	_splash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_splash.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_splash)
	# Cream gradient — nayi Vita look wala apna page (Godot boot image jaisa)
	var grad := Gradient.new()
	grad.set_color(0, Color("#FFF8EC"))
	grad.set_color(1, Color("#FFE7CB"))
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	gtex.width = 64
	gtex.height = 512
	var bg := TextureRect.new()
	bg.texture = gtex
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_splash.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_splash.add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	center.add_child(v)
	var crown_row := CenterContainer.new()
	var crown := SplashCrown.new(Color("#E8930C"))
	crown_row.add_child(crown)
	v.add_child(crown_row)
	var title := UI.label("Garden Queens", 56, Color("#0B4A38"), true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var rule := HSeparator.new()
	var rule_style := StyleBoxLine.new()
	rule_style.color = Color("#FF6E40")
	rule_style.thickness = 3
	rule.add_theme_stylebox_override("separator", rule_style)
	v.add_child(rule)
	var sub := UI.label("A calm logic garden", 24, Color("#8A7967"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(1, 30)
	v.add_child(spacer)
	# Loading bar — safed track, orange fill, 1.5s me bharti hai
	var track := Control.new()
	track.custom_minimum_size = Vector2(520, 26)
	track.clip_contents = true
	var track_box := StyleBoxFlat.new()
	track_box.bg_color = Color(1, 1, 1, 0.92)
	track_box.set_corner_radius_all(13)
	track_box.set_border_width_all(2)
	track_box.border_color = Color("#EFE3D2")
	var track_panel := Panel.new()
	track_panel.add_theme_stylebox_override("panel", track_box)
	track_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	track.add_child(track_panel)
	var fill_box := StyleBoxFlat.new()
	fill_box.bg_color = Color("#FF7A3D")
	fill_box.set_corner_radius_all(10)
	var fill := Panel.new()
	fill.add_theme_stylebox_override("panel", fill_box)
	fill.position = Vector2(3, 3)
	fill.size = Vector2(0, 20)
	track.add_child(fill)
	var track_row := CenterContainer.new()
	track_row.add_child(track)
	v.add_child(track_row)
	var load_label := UI.label("Loading", 22, Color("#8A7967"))
	load_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(load_label)
	_splash.gui_input.connect(func(event: InputEvent) -> void:
		if (event is InputEventScreenTouch and event.pressed) \
			or (event is InputEventMouseButton and event.pressed):
			_dismiss_splash()
	)
	# Crown ki halki si pulse + Loading ke dots + bar bharna
	await get_tree().process_frame
	if _splash == null or not is_instance_valid(_splash):
		return
	crown.pivot_offset = crown.size * 0.5
	var pulse := create_tween().bind_node(_splash).set_loops()
	pulse.tween_property(crown, "scale", Vector2(1.07, 1.07), 0.55).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(crown, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_SINE)
	var dots := [0]
	var dot_timer := Timer.new()
	dot_timer.wait_time = 0.32
	dot_timer.autostart = true
	dot_timer.timeout.connect(func() -> void:
		dots[0] = (int(dots[0]) + 1) % 4
		load_label.text = "Loading" + ".".repeat(int(dots[0]))
	)
	_splash.add_child(dot_timer)
	var load_tw := create_tween().bind_node(_splash)
	load_tw.tween_method(func(t: float) -> void: fill.size.x = 514.0 * t, 0.0, 1.0, 1.5)
	load_tw.tween_callback(func() -> void:
		dot_timer.stop()
		_dismiss_splash()
	)

func _dismiss_splash() -> void:
	if _splash == null or not is_instance_valid(_splash):
		return
	var s := _splash
	_splash = null
	var tw := create_tween()
	tw.tween_property(s, "modulate:a", 0.0, 0.35)
	tw.tween_callback(s.queue_free)
