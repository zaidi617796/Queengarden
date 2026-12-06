extends Control

var bg: ColorRect
var title_lbl: Label
var tagline_lbl: Label
var start_btn: Button
var next_lbl: Label
var pill_btns := {}
var prog_title: Label
var prog_stars: Label
var prog_bar: ProgressBar
var coin_lbl: Label
var badge: PanelContainer
var badge_lbl: Label
var how_overlay: Control
var how_title: Label
var how_body: Label
var how_btn: Button

func round_icon_btn(tex_path: String) -> Button:
    var b := Button.new()
    b.text = ""
    b.custom_minimum_size = Vector2(46, 46)
    var tr := TextureRect.new()
    if tex_path != "":
        tr.texture = load(tex_path)
    tr.set_anchors_preset(Control.PRESET_CENTER)
    tr.custom_minimum_size = Vector2(26, 26)
    tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
    b.add_child(tr)
    tr.position = Vector2(10, 10)
    tr.size = Vector2(26, 26)
    return b

func _ready() -> void:
    bg = ColorRect.new()
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var margin := MarginContainer.new()
    margin.set_anchors_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 16)
    margin.add_theme_constant_override("margin_right", 16)
    margin.add_theme_constant_override("margin_top", 14)
    margin.add_theme_constant_override("margin_bottom", 16)
    add_child(margin)

    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 10)
    margin.add_child(v)

    var top := HBoxContainer.new()
    top.add_theme_constant_override("separation", 8)
    v.add_child(top)

    var daily_btn := round_icon_btn("res://assets/calendar.png")
    daily_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("game", {"daily": true}))
    var dw := Control.new()
    dw.custom_minimum_size = Vector2(46, 46)
    dw.add_child(daily_btn)
    badge = PanelContainer.new()
    var bl := HBoxContainer.new()
    bl.add_theme_constant_override("separation", 2)
    var flame := TextureRect.new()
    flame.texture = load("res://assets/flame.png")
    flame.custom_minimum_size = Vector2(11, 14)
    flame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    flame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    bl.add_child(flame)
    badge_lbl = GameState.make_label("0", 11, Color.WHITE, true)
    bl.add_child(badge_lbl)
    badge.add_child(bl)
    badge.position = Vector2(28, -6)
    dw.add_child(badge)
    top.add_child(dw)

    var how_btn := round_icon_btn("")
    how_btn.text = "?"
    how_btn.pressed.connect(func() -> void: GameState.play("click"); how_overlay.visible = true)
    top.add_child(how_btn)
    how_btn.name = "HowBtn"

    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top.add_child(spacer)

    var chip := PanelContainer.new()
    var ch := HBoxContainer.new()
    ch.add_theme_constant_override("separation", 6)
    var coin_ic := TextureRect.new()
    coin_ic.texture = load("res://assets/coin.png")
    coin_ic.custom_minimum_size = Vector2(20, 20)
    coin_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    coin_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    ch.add_child(coin_ic)
    coin_lbl = GameState.make_label("250", 15, Color.BLACK, true)
    ch.add_child(coin_lbl)
    chip.add_child(ch)
    chip.custom_minimum_size = Vector2(0, 46)
    top.add_child(chip)
    chip.name = "CoinChip"

    var gear_btn := round_icon_btn("res://assets/gear.png")
    gear_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("settings"))
    top.add_child(gear_btn)
    gear_btn.name = "GearBtn"

    var art := TextureRect.new()
    art.texture = load("res://assets/home_art.png")
    art.custom_minimum_size = Vector2(215, 252)
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    v.add_child(art)

    title_lbl = GameState.make_label("Garden Queens", 40, Color.BLACK, true)
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    v.add_child(title_lbl)

    tagline_lbl = GameState.make_label("", 14, Color.BLACK)
    tagline_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tagline_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_child(tagline_lbl)

    var sc := CenterContainer.new()
    start_btn = Button.new()
    start_btn.custom_minimum_size = Vector2(230, 64)
    start_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("levels"))
    sc.add_child(start_btn)
    v.add_child(sc)

    next_lbl = GameState.make_label("", 14, Color.BLACK, true)
    next_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    v.add_child(next_lbl)

    var pills := HBoxContainer.new()
    pills.add_theme_constant_override("separation", 8)
    for d in ["easy", "med", "hard"]:
        var pb := Button.new()
        pb.custom_minimum_size = Vector2(0, 50)
        pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        pb.pressed.connect(_on_pill.bind(d))
        pills.add_child(pb)
        pill_btns[d] = pb
    v.add_child(pills)

    var vsp := Control.new()
    vsp.size_flags_vertical = Control.SIZE_EXPAND_FILL
    v.add_child(vsp)

    var prog := PanelContainer.new()
    var pm := MarginContainer.new()
    pm.add_theme_constant_override("margin_left", 14)
    pm.add_theme_constant_override("margin_right", 14)
    pm.add_theme_constant_override("margin_top", 12)
    pm.add_theme_constant_override("margin_bottom", 12)
    var pv := VBoxContainer.new()
    pv.add_theme_constant_override("separation", 8)
    var ph := HBoxContainer.new()
    prog_title = GameState.make_label("", 14, Color.BLACK, true)
    prog_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ph.add_child(prog_title)
    var star_ic := TextureRect.new()
    star_ic.texture = load("res://assets/star_gold.png")
    star_ic.custom_minimum_size = Vector2(16, 16)
    star_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    star_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    ph.add_child(star_ic)
    prog_stars = GameState.make_label("0 / 180", 14, Color.BLACK, true)
    ph.add_child(prog_stars)
    pv.add_child(ph)
    prog_bar = ProgressBar.new()
    prog_bar.min_value = 0
    prog_bar.max_value = 60
    prog_bar.show_percentage = false
    prog_bar.custom_minimum_size = Vector2(0, 12)
    pv.add_child(prog_bar)
    pm.add_child(pv)
    prog.add_child(pm)
    v.add_child(prog)
    prog.name = "ProgPanel"

    _build_how_overlay()
    refresh()

func _build_how_overlay() -> void:
    how_overlay = Control.new()
    how_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
    how_overlay.visible = false
    add_child(how_overlay)
    var dim := ColorRect.new()
    dim.color = Color(0.08, 0.06, 0.04, 0.55)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    how_overlay.add_child(dim)
    var cc := CenterContainer.new()
    cc.set_anchors_preset(Control.PRESET_FULL_RECT)
    how_overlay.add_child(cc)
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(320, 0)
    cc.add_child(panel)
    panel.name = "HowPanel"
    var pm := MarginContainer.new()
    pm.add_theme_constant_override("margin_left", 22)
    pm.add_theme_constant_override("margin_right", 22)
    pm.add_theme_constant_override("margin_top", 20)
    pm.add_theme_constant_override("margin_bottom", 20)
    panel.add_child(pm)
    var pv := VBoxContainer.new()
    pv.add_theme_constant_override("separation", 12)
    pm.add_child(pv)
    how_title = GameState.make_label("", 22, Color.BLACK, true)
    how_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pv.add_child(how_title)
    how_body = GameState.make_label("", 15, Color.BLACK)
    how_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pv.add_child(how_body)
    how_btn = Button.new()
    how_btn.custom_minimum_size = Vector2(0, 52)
    how_btn.pressed.connect(func() -> void: how_overlay.visible = false)
    pv.add_child(how_btn)

func _on_pill(d: String) -> void:
    GameState.diff = d
    GameState.save_game()
    GameState.play("click")
    refresh()

func on_show(_payload: Dictionary) -> void:
    refresh()

func refresh() -> void:
    var pal := GameState.palette()
    bg.color = pal["bg"]
    title_lbl.add_theme_color_override("font_color", pal["ink"])
    tagline_lbl.add_theme_color_override("font_color", pal["sub"])
    tagline_lbl.text = GameState.t("tagline")
    next_lbl.add_theme_color_override("font_color", pal["sub"])
    coin_lbl.add_theme_color_override("font_color", pal["ink"])
    coin_lbl.text = str(GameState.coins)
    badge.add_theme_stylebox_override("panel", GameState.flat(Color.html("FF5A3C"), 9))
    var chip := find_child("CoinChip", true, false) as PanelContainer
    chip.add_theme_stylebox_override("panel", GameState.flat(pal["surface"], 23))
    for n in ["HowBtn", "GearBtn"]:
        var b := find_child(n, true, false) as Button
        GameState.style_button(b, pal["surface"], pal["ink"], 22, 23)
    var d := GameState.diff
    var cur := GameState.current_level(d)
    var done_all: bool = int(GameState.stars[d].get(20, 0)) > 0
    if done_all:
        next_lbl.text = GameState.t("alldone")
    else:
        next_lbl.text = "%s %d · %s · %s %s" % [GameState.t("level"), cur, GameState.lvl_name(d, cur - 1), I18n.SIZES[d], GameState.t("garden")]
    start_btn.text = GameState.t("start")
    GameState.style_button(start_btn, pal["start2"], pal["startink"], 25, 32)
    for k in pill_btns.keys():
        var pb: Button = pill_btns[k]
        var ppal := GameState.palette(k)
        pb.text = "● " + GameState.t("diff_" + k)
        if k == d:
            GameState.style_button(pb, ppal["start2"], ppal["startink"], 16, 25)
        else:
            GameState.style_button(pb, pal["surface"], pal["ink"], 16, 25)
    var prog := find_child("ProgPanel", true, false) as PanelContainer
    prog.add_theme_stylebox_override("panel", GameState.flat(pal["surface"], 16))
    var comp := GameState.completed_count()
    prog_title.text = "%d / 60 · %s" % [comp, GameState.t("bloom")]
    prog_title.add_theme_color_override("font_color", pal["ink"])
    prog_stars.text = "%d / 180" % GameState.total_stars()
    prog_stars.add_theme_color_override("font_color", pal["ink"])
    prog_bar.value = comp
    prog_bar.add_theme_stylebox_override("background", GameState.flat(Color(pal["ink"], 0.10), 6))
    prog_bar.add_theme_stylebox_override("fill", GameState.flat(pal["start2"], 6))
    var streak := int(GameState.daily["streak"])
    badge.visible = streak > 0
    badge_lbl.text = str(streak)
    var hp := find_child("HowPanel", true, false) as PanelContainer
    hp.add_theme_stylebox_override("panel", GameState.flat(pal["surface"], 24))
    how_title.text = GameState.t("howtitle")
    how_title.add_theme_color_override("font_color", pal["ink"])
    how_body.text = GameState.t("howbody")
    how_body.add_theme_color_override("font_color", pal["ink"])
    how_btn.text = GameState.t("gotit")
    GameState.style_button(how_btn, pal["accdark"], Color.WHITE, 16, 16)
