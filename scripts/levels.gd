extends Control

var bg: ColorRect
var title_lbl: Label
var back_btn: Button
var tab_btns := {}
var prog_title: Label
var prog_stars: Label
var prog_bar: ProgressBar
var map: MapControl
var toast_panel: PanelContainer
var toast_lbl: Label
var toast_tween: Tween

func _ready() -> void:
    bg = ColorRect.new()
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 16)
    margin.add_theme_constant_override("margin_right", 16)
    margin.add_theme_constant_override("margin_top", 12)
    margin.add_theme_constant_override("margin_bottom", 0)
    add_child(margin)
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 10)
    margin.add_child(v)

    var top := HBoxContainer.new()
    top.add_theme_constant_override("separation", 8)
    v.add_child(top)
    back_btn = Button.new()
    back_btn.text = "‹"
    back_btn.custom_minimum_size = Vector2(44, 44)
    back_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("home"))
    top.add_child(back_btn)
    title_lbl = GameState.make_label("", 20, Color.BLACK, true)
    title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    top.add_child(title_lbl)
    var sp := Control.new()
    sp.custom_minimum_size = Vector2(44, 44)
    top.add_child(sp)

    var prog := PanelContainer.new()
    var pm := MarginContainer.new()
    pm.add_theme_constant_override("margin_left", 14)
    pm.add_theme_constant_override("margin_right", 14)
    pm.add_theme_constant_override("margin_top", 10)
    pm.add_theme_constant_override("margin_bottom", 10)
    var pv := VBoxContainer.new()
    pv.add_theme_constant_override("separation", 6)
    var ph := HBoxContainer.new()
    prog_title = GameState.make_label("", 13, Color.BLACK, true)
    prog_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ph.add_child(prog_title)
    var star_ic := TextureRect.new()
    star_ic.texture = load("res://assets/star_gold.png")
    star_ic.custom_minimum_size = Vector2(15, 15)
    star_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    star_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    ph.add_child(star_ic)
    prog_stars = GameState.make_label("0 / 180", 13, Color.BLACK, true)
    ph.add_child(prog_stars)
    pv.add_child(ph)
    prog_bar = ProgressBar.new()
    prog_bar.min_value = 0
    prog_bar.max_value = 60
    prog_bar.show_percentage = false
    prog_bar.custom_minimum_size = Vector2(0, 10)
    pv.add_child(prog_bar)
    pm.add_child(pv)
    prog.add_child(pm)
    v.add_child(prog)
    prog.name = "ProgPanel"

    var tabs := HBoxContainer.new()
    tabs.add_theme_constant_override("separation", 8)
    v.add_child(tabs)
    for d in ["easy", "med", "hard"]:
        var tb := Button.new()
        tb.custom_minimum_size = Vector2(0, 56)
        tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        tb.pressed.connect(_on_tab.bind(d))
        tabs.add_child(tb)
        tab_btns[d] = tb

    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    v.add_child(scroll)
    map = MapControl.new()
    map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(map)
    map.node_chosen.connect(func(idx: int) -> void: GameState.go("game", {"diff": GameState.diff, "idx": idx}))
    map.node_locked.connect(func() -> void: show_toast(GameState.t("locked")); GameState.vibrate(90))

    var tw := CenterContainer.new()
    tw.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    tw.offset_top = -140
    tw.offset_bottom = -84
    tw.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(tw)
    toast_panel = PanelContainer.new()
    toast_panel.visible = false
    toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var tm := MarginContainer.new()
    tm.add_theme_constant_override("margin_left", 16)
    tm.add_theme_constant_override("margin_right", 16)
    tm.add_theme_constant_override("margin_top", 9)
    tm.add_theme_constant_override("margin_bottom", 9)
    toast_lbl = GameState.make_label("", 15, Color.WHITE, true)
    tm.add_child(toast_lbl)
    toast_panel.add_child(tm)
    tw.add_child(toast_panel)

    refresh()

func show_toast(text: String) -> void:
    toast_lbl.text = text
    toast_panel.visible = true
    toast_panel.modulate.a = 1.0
    if toast_tween and toast_tween.is_valid():
        toast_tween.kill()
    toast_tween = create_tween()
    toast_tween.tween_interval(1.8)
    toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.4)
    toast_tween.tween_callback(func() -> void: toast_panel.visible = false)

func _on_tab(d: String) -> void:
    GameState.diff = d
    GameState.save_game()
    GameState.play("click")
    refresh()

func on_show(_payload: Dictionary) -> void:
    refresh()

func refresh() -> void:
    var pal := GameState.palette()
    bg.color = pal["bg"]
    title_lbl.text = GameState.t("choose")
    title_lbl.add_theme_color_override("font_color", pal["ink"])
    GameState.style_button(back_btn, pal["surface"], pal["ink"], 24, 22)
    var prog := find_child("ProgPanel", true, false) as PanelContainer
    prog.add_theme_stylebox_override("panel", GameState.flat(pal["surface"], 14))
    var comp := GameState.completed_count()
    prog_title.text = "%d / 60 · %s" % [comp, GameState.t("bloom")]
    prog_title.add_theme_color_override("font_color", pal["ink"])
    prog_stars.text = "%d / 180" % GameState.total_stars()
    prog_stars.add_theme_color_override("font_color", pal["ink"])
    prog_bar.value = comp
    prog_bar.add_theme_stylebox_override("background", GameState.flat(Color(pal["ink"], 0.10), 5))
    prog_bar.add_theme_stylebox_override("fill", GameState.flat(pal["start2"], 5))
    for k in tab_btns.keys():
        var tb: Button = tab_btns[k]
        tb.text = "%s\n20 %s · %s" % [GameState.t("diff_" + k), GameState.t("gardensWord"), I18n.SIZES[k]]
        if k == GameState.diff:
            GameState.style_button(tb, pal["accdark"], Color.WHITE, 15, 14)
        else:
            GameState.style_button(tb, pal["surface"], pal["ink"], 15, 14)
    toast_panel.add_theme_stylebox_override("panel", GameState.flat(pal["accdark"], 14))
    var w := size.x - 32.0
    if w < 200.0:
        w = get_viewport_rect().size.x - 32.0
    map.rebuild(GameState.diff, w)
