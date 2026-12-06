extends Control

signal again_pressed
signal home_pressed

var panel: PanelContainer
var title_lbl: Label
var line_lbl: Label
var again_btn: Button
var home_btn: Button

func _ready() -> void:
    visible = false
    var dim := ColorRect.new()
    dim.color = Color(0.08, 0.06, 0.04, 0.55)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(dim)
    var cc := CenterContainer.new()
    cc.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(cc)
    panel = PanelContainer.new()
    panel.custom_minimum_size = Vector2(320, 0)
    cc.add_child(panel)
    var pm := MarginContainer.new()
    pm.add_theme_constant_override("margin_left", 22)
    pm.add_theme_constant_override("margin_right", 22)
    pm.add_theme_constant_override("margin_top", 20)
    pm.add_theme_constant_override("margin_bottom", 20)
    panel.add_child(pm)
    var pv := VBoxContainer.new()
    pv.add_theme_constant_override("separation", 12)
    pm.add_child(pv)
    title_lbl = GameState.make_label("", 24, Color.BLACK, true)
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pv.add_child(title_lbl)
    var lh := HBoxContainer.new()
    lh.alignment = BoxContainer.ALIGNMENT_CENTER
    lh.add_theme_constant_override("separation", 8)
    line_lbl = GameState.make_label("", 16, Color.BLACK)
    lh.add_child(line_lbl)
    var face := TextureRect.new()
    face.texture = load("res://assets/face_sad.png")
    face.custom_minimum_size = Vector2(30, 30)
    face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    lh.add_child(face)
    pv.add_child(lh)
    again_btn = Button.new()
    again_btn.custom_minimum_size = Vector2(0, 54)
    again_btn.pressed.connect(func() -> void: visible = false; emit_signal("again_pressed"))
    pv.add_child(again_btn)
    home_btn = Button.new()
    home_btn.custom_minimum_size = Vector2(0, 54)
    home_btn.pressed.connect(func() -> void: visible = false; emit_signal("home_pressed"))
    pv.add_child(home_btn)

func show_card(pal: Dictionary) -> void:
    panel.add_theme_stylebox_override("panel", GameState.flat(pal["surface"], 24))
    title_lbl.text = GameState.t("gameover")
    title_lbl.add_theme_color_override("font_color", pal["ink"])
    line_lbl.text = GameState.t("gameoverline")
    line_lbl.add_theme_color_override("font_color", pal["sub"])
    again_btn.text = GameState.t("again")
    GameState.style_button(again_btn, pal["start2"], pal["startink"], 17, 16)
    home_btn.text = GameState.t("home")
    GameState.style_button(home_btn, pal["surface"], pal["accdark"], 17, 16)
    visible = true
