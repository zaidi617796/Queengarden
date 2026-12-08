extends Control

var bg: ColorRect
var title_lbl: Label
var tagline_lbl: Label
var next_lbl: Label
var prog_title: Label
var prog_stars: Label
var prog_bar: ProgressBar
var coin_lbl: Label
var play_btn: Button
var daily_btn: Button
var daily_btn_lbl: Label
var daily_flame: TextureRect
var daily_streak_lbl: Label
var settings_btn: Button
var prog_panel: PanelContainer
var chip_panel: PanelContainer

func make_icon_button(icon_path: String, min_h: float) -> Dictionary:
    var b := Button.new()
    b.custom_minimum_size = Vector2(250, min_h)
    b.focus_mode = Control.FOCUS_NONE
    var hb := HBoxContainer.new()
    hb.set_anchors_preset(Control.PRESET_FULL_RECT)
    hb.alignment = BoxContainer.ALIGNMENT_CENTER
    hb.add_theme_constant_override("separation", 10)
    hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
    b.add_child(hb)
    var ic: TextureRect = null
    if icon_path != "":
        ic = TextureRect.new()
        ic.texture = load(icon_path)
        ic.custom_minimum_size = Vector2(26, 26)
        ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
        hb.add_child(ic)
    var lbl := GameState.make_label("", 19, Color.WHITE, true)
    lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hb.add_child(lbl)
    return {"btn": b, "lbl": lbl, "icon": ic, "box": hb}

func _ready() -> void:
    bg = ColorRect.new()
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var margin := MarginContainer.new()
    margin.set_anchors_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 16)
    margin.add_theme_constant_override("margin_right", 22)
    margin.add_theme_constant_override("margin_top", 30)
    margin.add_theme_constant_override("margin_bottom", 16)
    add_child(margin)

    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 12)
    margin.add_child(v)

    var top := HBoxContainer.new()
    v.add_child(top)
    var tsp := Control.new()
    tsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top.add_child(tsp)
    chip_panel = PanelContainer.new()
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
    chip_panel.add_child(ch)
    chip_panel.custom_minimum_size = Vector2(0, 40)
    top.add_child(chip_panel)

    var art := TextureRect.new()
    art.texture = load("res://icons/icon_main_192.png")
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

    next_lbl = GameState.make_label("", 14, Color.BLACK, true)
    next_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    v.add_child(next_lbl)

    var bc := CenterContainer.new()
    var bv := VBoxContainer.new()
    bv.add_theme_constant_override("separation", 10)
    bc.add_child(bv)
    v.add_child(bc)

    var pd := make_icon_button("", 64)
    play_btn = pd["btn"]
    play_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("levels"))
    bv.add_child(play_btn)

    var dd := make_icon_button("res://assets/calendar.png", 56)
    daily_btn = dd["btn"]
    daily_btn_lbl = dd["lbl"]
    var dbox: HBoxContainer = dd["box"]
    daily_flame = TextureRect.new()
    daily_flame.texture = load("res://assets/flame.png")
    daily_flame.custom_minimum_size = Vector2(13, 17)
    daily_flame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    daily_flame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    daily_flame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    daily_flame.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dbox.add_child(daily_flame)
    daily_streak_lbl = GameState.make_label("", 15, Color.html("FF5A3C"), true)
    daily_streak_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    daily_streak_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    daily_streak_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dbox.add_child(daily_streak_lbl)
    daily_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("game", {"daily": true}))
    bv.add_child(daily_btn)

    var sd := make_icon_button("res://assets/gear.png", 56)
    settings_btn = sd["btn"]
    settings_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("settings"))
    bv.add_child(settings_btn)
    settings_btn.set_meta("lbl", sd["lbl"])
    play_btn.set_meta("lbl", pd["lbl"])

    var vsp := Control.new()
    vsp.size_flags_vertical = Control.SIZE_EXPAND_FILL
    v.add_child(vsp)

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
    chip_panel.add_theme_stylebox_override("panel", GameState.flat(pal["surface"], 20))
    var cur := GameState.current_level()
    var all_done := GameState.completed_count() >= 90
    if all_done:
        next_lbl.text = GameState.t("alldone")
    else:
        var info := GameState.level_info(cur)
        next_lbl.text = "%s %d · %s · %d × %d %s" % [GameState.t("level"), cur, GameState.level_name(cur), int(info.get("n", 5)), int(info.get("n", 5)), GameState.t("garden")]
    var pl: Label = play_btn.get_meta("lbl")
    pl.text = GameState.t("play")
    pl.add_theme_color_override("font_color", pal["startink"])
    GameState.style_button(play_btn, pal["start2"], pal["startink"], 19, 32)
    daily_btn_lbl.text = GameState.t("dailyBtn")
    daily_btn_lbl.add_theme_color_override("font_color", pal["ink"])
    GameState.style_button(daily_btn, pal["surface"], pal["ink"], 17, 28)
    var streak := int(GameState.daily["streak"])
    daily_flame.visible = streak > 0
    daily_streak_lbl.visible = streak > 0
    daily_streak_lbl.text = str(streak)
    var sl: Label = settings_btn.get_meta("lbl")
    sl.text = GameState.t("settings")
    sl.add_theme_color_override("font_color", pal["ink"])
    for hl in [title_lbl, tagline_lbl, next_lbl, coin_lbl, pl, daily_btn_lbl, daily_streak_lbl, sl]:
        hl.add_theme_font_override("font", GameState.font_xbold)
    GameState.style_button(settings_btn, pal["surface"], pal["ink"], 17, 28)
