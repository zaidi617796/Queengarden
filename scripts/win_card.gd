extends Control

signal next_pressed
signal home_pressed

var panel: PanelContainer
var title_lbl: Label
var sub_lbl: Label
var next_btn: Button
var home_btn: Button
var star_rects: Array[TextureRect] = []
var crown_tex: Texture2D
var gold_tex: Texture2D
var grey_tex: Texture2D

func _ready() -> void:
    visible = false
    crown_tex = load("res://assets/crown.png")
    gold_tex = load("res://assets/star_gold.png")
    grey_tex = load("res://assets/star_grey.png")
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
    pv.add_theme_constant_override("separation", 10)
    pm.add_child(pv)
    var crown := TextureRect.new()
    crown.texture = crown_tex
    crown.custom_minimum_size = Vector2(84, 62)
    crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    crown.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    pv.add_child(crown)
    title_lbl = GameState.make_label("", 24, Color.BLACK, true)
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pv.add_child(title_lbl)
    var sh := HBoxContainer.new()
    sh.alignment = BoxContainer.ALIGNMENT_CENTER
    sh.add_theme_constant_override("separation", 6)
    for i in 3:
        var st := TextureRect.new()
        st.texture = grey_tex
        st.custom_minimum_size = Vector2(52, 52)
        st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        sh.add_child(st)
        star_rects.append(st)
    pv.add_child(sh)
    sub_lbl = GameState.make_label("", 14, Color.BLACK)
    sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pv.add_child(sub_lbl)
    next_btn = Button.new()
    next_btn.custom_minimum_size = Vector2(0, 54)
    next_btn.pressed.connect(func() -> void: visible = false; emit_signal("next_pressed"))
    pv.add_child(next_btn)
    home_btn = Button.new()
    home_btn.custom_minimum_size = Vector2(0, 54)
    home_btn.pressed.connect(func() -> void: visible = false; emit_signal("home_pressed"))
    pv.add_child(home_btn)

func show_card(star_count: int, sub: String, has_next: bool, pal: Dictionary) -> void:
    panel.add_theme_stylebox_override("panel", GameState.flat(pal["surface"], 24))
    title_lbl.text = GameState.t("wintitle")
    title_lbl.add_theme_color_override("font_color", pal["ink"])
    sub_lbl.text = sub
    sub_lbl.add_theme_color_override("font_color", pal["sub"])
    next_btn.text = GameState.t("next")
    next_btn.visible = has_next
    GameState.style_button(next_btn, pal["start2"], pal["startink"], 17, 16)
    home_btn.text = GameState.t("home")
    GameState.style_button(home_btn, pal["surface"], pal["accdark"], 17, 16)
    for st in star_rects:
        st.texture = grey_tex
        st.scale = Vector2.ONE
    visible = true
    for i in star_count:
        get_tree().create_timer(0.3 + i * 0.22).timeout.connect(_pop_star.bind(i))

func _pop_star(i: int) -> void:
    if not visible:
        return
    var st := star_rects[i]
    st.texture = gold_tex
    st.pivot_offset = st.size / 2.0
    st.scale = Vector2(0.3, 0.3)
    var tw := create_tween()
    tw.tween_property(st, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    GameState.play("pop")
