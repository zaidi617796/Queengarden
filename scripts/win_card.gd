extends Control

var title_lbl: Label
var sub_lbl: Label
var next_btn: Button
var replay_btn: Button
var levels_btn: Button
var star_rects: Array[TextureRect] = []
var reward_row: HBoxContainer
var reward_lbl: Label
var gold_tex: Texture2D
var grey_tex: Texture2D
var data := {}

const CREAM := Color(1.0, 0.973, 0.906)
var INK := Color.html("17352A")
var SUB := Color.html("5F7A63")

func _ready() -> void:
    gold_tex = load("res://assets/star_gold.png")
    grey_tex = load("res://assets/star_grey.png")
    var bg := ColorRect.new()
    bg.color = CREAM
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 24)
    margin.add_theme_constant_override("margin_right", 24)
    margin.add_theme_constant_override("margin_top", 24)
    margin.add_theme_constant_override("margin_bottom", 24)
    add_child(margin)
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 14)
    margin.add_child(v)
    var sp1 := Control.new()
    sp1.size_flags_vertical = Control.SIZE_EXPAND_FILL
    v.add_child(sp1)
    var crown := TextureRect.new()
    crown.texture = load("res://assets/crown.png")
    crown.custom_minimum_size = Vector2(120, 90)
    crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    crown.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    v.add_child(crown)
    title_lbl = GameState.make_label("", 30, INK, true)
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    v.add_child(title_lbl)
    var sh := HBoxContainer.new()
    sh.alignment = BoxContainer.ALIGNMENT_CENTER
    sh.add_theme_constant_override("separation", 8)
    for i in 3:
        var st := TextureRect.new()
        st.texture = grey_tex
        st.custom_minimum_size = Vector2(58, 58)
        st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        sh.add_child(st)
        star_rects.append(st)
    v.add_child(sh)
    sub_lbl = GameState.make_label("", 17, SUB, true)
    sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    v.add_child(sub_lbl)
    reward_row = HBoxContainer.new()
    reward_row.alignment = BoxContainer.ALIGNMENT_CENTER
    reward_row.add_theme_constant_override("separation", 6)
    var coin_ic := TextureRect.new()
    coin_ic.texture = load("res://assets/coin.png")
    coin_ic.custom_minimum_size = Vector2(24, 24)
    coin_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    coin_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    reward_row.add_child(coin_ic)
    reward_lbl = GameState.make_label("", 19, Color.html("B8860B"), true)
    reward_row.add_child(reward_lbl)
    v.add_child(reward_row)
    var sp2 := Control.new()
    sp2.size_flags_vertical = Control.SIZE_EXPAND_FILL
    v.add_child(sp2)
    next_btn = Button.new()
    next_btn.custom_minimum_size = Vector2(0, 58)
    next_btn.pressed.connect(_on_next)
    v.add_child(next_btn)
    replay_btn = Button.new()
    replay_btn.custom_minimum_size = Vector2(0, 58)
    replay_btn.pressed.connect(_on_replay)
    v.add_child(replay_btn)
    levels_btn = Button.new()
    levels_btn.custom_minimum_size = Vector2(0, 58)
    levels_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("levels"))
    v.add_child(levels_btn)

func on_show(payload: Dictionary) -> void:
    data = payload
    title_lbl.text = GameState.t("bosswin") if bool(data.get("boss", false)) else GameState.t("blooms")
    var rw := int(data.get("reward", 0))
    reward_row.visible = rw > 0
    reward_lbl.text = "+%d" % rw
    sub_lbl.text = "%s %d · %s %s" % [GameState.t("movesLbl"), int(data.get("moves", 0)), GameState.t("timeLbl"), str(data.get("time", "0:00"))]
    next_btn.text = GameState.t("next")
    next_btn.visible = bool(data.get("has_next", false))
    GameState.style_button(next_btn, Color.html("1E9E57"), Color.WHITE, 18, 16)
    replay_btn.text = GameState.t("replay")
    GameState.style_button(replay_btn, Color.WHITE, INK, 18, 16)
    levels_btn.text = GameState.t("levels")
    GameState.style_button(levels_btn, Color.WHITE, INK, 18, 16)
    for st in star_rects:
        st.texture = grey_tex
        st.scale = Vector2.ONE
    var sc := int(data.get("stars", 0))
    for i in sc:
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

func _on_next() -> void:
    GameState.play("click")
    GameState.go("game", {"level": int(data.get("level", 1)) + 1})

func _on_replay() -> void:
    GameState.play("click")
    if bool(data.get("daily", false)):
        GameState.go("game", {"daily": true})
    else:
        GameState.go("game", {"level": int(data.get("level", 1))})
