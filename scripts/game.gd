extends Control

class GridLines:
    extends Control
    var n := 5
    func _draw() -> void:
        if n < 2:
            return
        var cell: float = floor(size.x / float(n))
        var col := Color(0, 0, 0, 0.10)
        for i in range(1, n):
            var p: float = cell * float(i)
            draw_line(Vector2(p, 0), Vector2(p, cell * float(n)), col, 1.0)
            draw_line(Vector2(0, p), Vector2(cell * float(n), p), col, 1.0)


var bg: ColorRect
var title_lbl: Label
var back_btn: Button
var pause_btn: Button
var heart_rects: Array[TextureRect] = []
var stat_panels: Array[PanelContainer] = []
var stat_names: Array[Label] = []
var time_v: Label
var moves_v: Label
var queens_v: Label
var clash_v: Label
var frame: PanelContainer
var grid: GridContainer
var grid_lines: Control
var toast_wrap: CenterContainer
var toast_panel: PanelContainer
var toast_lbl: Label
var toast_tween: Tween
var bottom_btns: Array[Button] = []
var bottom_lbls: Array[Label] = []
var over_card: Control

var cur := {}
var crowns := {}
var history: Array = []
var moves := 0
var hints_used := 0
var seconds_f := 0.0
var last_sec := -1
var lives := 3
var won := false
var win_reward := 0
var over := false
var flash := false
var press_key := ""
var press_msec := 0
var longpress_key := ""
var longpress_msec := 0
var is_daily := false
var cur_level := 0
var cur_kind := "easy"
var cells := {}

var heart_red: Texture2D
var heart_grey: Texture2D
var crown_tex: Texture2D

func _ready() -> void:
    heart_red = load("res://assets/heart_red.png")
    heart_grey = load("res://assets/heart_grey.png")
    crown_tex = load("res://assets/crown.png")

    bg = ColorRect.new()
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var margin := MarginContainer.new()
    margin.set_anchors_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 16)
    margin.add_theme_constant_override("margin_right", 16)
    margin.add_theme_constant_override("margin_top", 12)
    margin.add_theme_constant_override("margin_bottom", 16)
    var safe := DisplayServer.get_display_safe_area()
    var phys := DisplayServer.window_get_size()
    if phys.y > 0 and safe.size.y > 0 and get_viewport_rect().size.y > 0.0:
        var scale_y := float(phys.y) / get_viewport_rect().size.y
        if scale_y > 0.0:
            var inset := int(round(float(phys.y - safe.position.y - safe.size.y) / scale_y))
            if inset > 16:
                margin.add_theme_constant_override("margin_bottom", inset + 6)
    add_child(margin)
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 10)
    margin.add_child(v)

    var top := HBoxContainer.new()
    top.add_theme_constant_override("separation", 8)
    v.add_child(top)
    back_btn = Button.new()
    back_btn.custom_minimum_size = Vector2(44, 44)
    back_btn.focus_mode = Control.FOCUS_NONE
    var bcc := CenterContainer.new()
    bcc.set_anchors_preset(Control.PRESET_FULL_RECT)
    bcc.mouse_filter = Control.MOUSE_FILTER_IGNORE
    back_btn.add_child(bcc)
    var bic := TextureRect.new()
    bic.texture = load("res://assets/back.png")
    bic.custom_minimum_size = Vector2(24, 24)
    bic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    bic.mouse_filter = Control.MOUSE_FILTER_IGNORE
    bcc.add_child(bic)
    back_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("levels"))
    top.add_child(back_btn)
    title_lbl = GameState.make_label("", 22, Color.BLACK, true)
    title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    top.add_child(title_lbl)
    pause_btn = Button.new()
    pause_btn.custom_minimum_size = Vector2(44, 44)
    pause_btn.focus_mode = Control.FOCUS_NONE
    var gcc := CenterContainer.new()
    gcc.set_anchors_preset(Control.PRESET_FULL_RECT)
    gcc.mouse_filter = Control.MOUSE_FILTER_IGNORE
    pause_btn.add_child(gcc)
    var gic := TextureRect.new()
    gic.texture = load("res://assets/gear.png")
    gic.custom_minimum_size = Vector2(24, 24)
    gic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    gic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    gic.mouse_filter = Control.MOUSE_FILTER_IGNORE
    gcc.add_child(gic)
    pause_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go("settings", {"from": "game"}))
    top.add_child(pause_btn)

    var lh := HBoxContainer.new()
    lh.alignment = BoxContainer.ALIGNMENT_CENTER
    lh.add_theme_constant_override("separation", 5)
    for i in 3:
        var h := TextureRect.new()
        h.texture = heart_red
        h.custom_minimum_size = Vector2(30, 30)
        h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        h.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        lh.add_child(h)
        heart_rects.append(h)
    v.add_child(lh)

    var stats := HBoxContainer.new()
    stats.add_theme_constant_override("separation", 8)
    v.add_child(stats)
    var mk_stat := func() -> Array:
        var p := PanelContainer.new()
        p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        var sv := VBoxContainer.new()
        sv.add_theme_constant_override("separation", 0)
        var nm := GameState.make_label("", 13, Color.BLACK, true)
        nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        var vl := GameState.make_label("", 20, Color.BLACK, true)
        vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        sv.add_child(nm)
        sv.add_child(vl)
        p.add_child(sv)
        stats.add_child(p)
        stat_panels.append(p)
        stat_names.append(nm)
        return [nm, vl]
    var s1: Array = mk_stat.call()
    var s2: Array = mk_stat.call()
    var s3: Array = mk_stat.call()
    var s4: Array = mk_stat.call()
    time_v = s1[1]
    moves_v = s2[1]
    queens_v = s3[1]
    clash_v = s4[1]
    stat_names[0].text = "TIME"
    stat_names[1].text = "MOVES"
    stat_names[2].text = "QUEENS"
    stat_names[3].text = "CLASHES"

    var arc := AspectRatioContainer.new()
    arc.ratio = 1.0
    arc.stretch_mode = AspectRatioContainer.STRETCH_FIT
    arc.alignment_horizontal = AspectRatioContainer.ALIGNMENT_CENTER
    arc.alignment_vertical = AspectRatioContainer.ALIGNMENT_CENTER
    arc.size_flags_vertical = Control.SIZE_EXPAND_FILL
    v.add_child(arc)
    frame = PanelContainer.new()
    frame.add_theme_stylebox_override("panel", GameState.flat(Color.html("0E5A41"), 20))
    var fm := MarginContainer.new()
    fm.add_theme_constant_override("margin_left", 12)
    fm.add_theme_constant_override("margin_right", 12)
    fm.add_theme_constant_override("margin_top", 12)
    fm.add_theme_constant_override("margin_bottom", 12)
    frame.add_child(fm)
    grid = GridContainer.new()
    grid.add_theme_constant_override("h_separation", 0)
    grid.add_theme_constant_override("v_separation", 0)
    fm.add_child(grid)
    grid_lines = GridLines.new()
    grid_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
    fm.add_child(grid_lines)
    arc.add_child(frame)

    var bottom := HBoxContainer.new()
    bottom.alignment = BoxContainer.ALIGNMENT_CENTER
    bottom.add_theme_constant_override("separation", 18)
    v.add_child(bottom)
    for spec in [["bulb", "hint"], ["undo", "undo"], ["trash", "clear"]]:
        var bb := Button.new()
        bb.custom_minimum_size = Vector2(48, 48)
        bb.focus_mode = Control.FOCUS_NONE
        var cc2 := CenterContainer.new()
        cc2.set_anchors_preset(Control.PRESET_FULL_RECT)
        cc2.mouse_filter = Control.MOUSE_FILTER_IGNORE
        bb.add_child(cc2)
        var ic := TextureRect.new()
        ic.texture = load("res://assets/" + str(spec[0]) + ".png")
        ic.custom_minimum_size = Vector2(24, 24)
        ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
        cc2.add_child(ic)
        bb.pressed.connect(_on_bottom_btn.bind(str(spec[1])))
        var vb := VBoxContainer.new()
        vb.add_theme_constant_override("separation", 2)
        bb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        vb.add_child(bb)
        var bl := GameState.make_label(GameState.t(str(spec[1])), 15, Color.BLACK, true)
        bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        bl.set_meta("key", str(spec[1]))
        vb.add_child(bl)
        bottom.add_child(vb)
        bottom_btns.append(bb)
        bottom_lbls.append(bl)

    _build_toast()
    over_card = (load("res://scenes/game_over_card.tscn") as PackedScene).instantiate()
    add_child(over_card)
    over_card.connect("again_pressed", func() -> void: do_restart())
    over_card.connect("home_pressed", func() -> void: GameState.go("home"))

func _build_toast() -> void:
    toast_wrap = CenterContainer.new()
    toast_wrap.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    toast_wrap.offset_top = -140
    toast_wrap.offset_bottom = -84
    toast_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(toast_wrap)
    toast_panel = PanelContainer.new()
    toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    toast_panel.visible = false
    var tm := MarginContainer.new()
    tm.add_theme_constant_override("margin_left", 16)
    tm.add_theme_constant_override("margin_right", 16)
    tm.add_theme_constant_override("margin_top", 9)
    tm.add_theme_constant_override("margin_bottom", 9)
    toast_lbl = GameState.make_label("", 15, Color.WHITE, true)
    toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tm.add_child(toast_lbl)
    toast_panel.add_child(tm)
    toast_wrap.add_child(toast_panel)

func show_toast(text: String) -> void:
    toast_lbl.text = text
    toast_panel.visible = true
    toast_panel.modulate.a = 1.0
    if toast_tween and toast_tween.is_valid():
        toast_tween.kill()
    toast_tween = create_tween()
    toast_tween.tween_interval(2.2)
    toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.4)
    toast_tween.tween_callback(func() -> void: toast_panel.visible = false)

func _on_bottom_btn(key: String) -> void:
    GameState.play("click")
    match key:
        "hint":
            do_hint()
        "undo":
            do_undo()
        "clear":
            do_clear()

func on_show(payload: Dictionary) -> void:
    if payload.has("daily"):
        open_daily()
    elif payload.has("level"):
        open_level(int(payload["level"]))
    elif cur.is_empty() or won or over:
        open_level(GameState.current_level())
    else:
        refresh_palette()

func palette_now() -> Dictionary:
    return GameState.palette(cur_kind)

func open_daily() -> void:
    is_daily = true
    cur_level = 0
    cur_kind = "med"
    var pool: Array = GameState.puzzles.get("daily", [])
    if pool.is_empty():
        return
    var rec: Dictionary = pool[GameState.daily_index()]
    _setup(rec, GameState.t("daily"))

func open_level(n: int) -> void:
    is_daily = false
    var info := GameState.level_info(n)
    if info.is_empty():
        return
    cur_level = n
    cur_kind = str(info.get("kind", "easy"))
    _setup(info, "%s %d · %s" % [GameState.t("level"), n, GameState.level_name(n)])

func _setup(rec: Dictionary, title: String) -> void:
    cur = PuzzleLogic.parse_puzzle(rec)
    crowns = {}
    history = []
    moves = 0
    hints_used = 0
    seconds_f = 0.0
    last_sec = -1
    lives = 3
    won = false
    over = false
    flash = false
    title_lbl.text = title
    refresh_palette()
    render_hearts()
    build_board()
    render()
    update_stats()

func refresh_palette() -> void:
    var pal := palette_now()
    bg.color = pal["bg"]
    title_lbl.add_theme_color_override("font_color", pal["ink"])
    GameState.style_button(back_btn, pal["surface"], pal["ink"], 24, 22)
    GameState.style_button(pause_btn, pal["surface"], pal["ink"], 16, 22)
    for i in stat_panels.size():
        stat_panels[i].add_theme_stylebox_override("panel", GameState.flat(pal["surface"], 14))
        stat_names[i].add_theme_color_override("font_color", pal["ink"])
    time_v.add_theme_color_override("font_color", pal["ink"])
    moves_v.add_theme_color_override("font_color", pal["ink"])
    queens_v.add_theme_color_override("font_color", pal["ink"])
    clash_v.add_theme_color_override("font_color", Color.html("E23B2E"))
    frame.add_theme_stylebox_override("panel", GameState.flat(pal["frame"], 20))
    toast_panel.add_theme_stylebox_override("panel", GameState.flat(pal["accdark"], 14))
    for bb in bottom_btns:
        GameState.style_button(bb, pal["surface"], pal["ink"], 16, 14)
    for bl in bottom_lbls:
        bl.text = GameState.t(str(bl.get_meta("key")))
        bl.add_theme_color_override("font_color", pal["ink"])

func region_color_map() -> Array:
    var order := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    var rng := RandomNumberGenerator.new()
    var seed_val := cur_level * 31 + 7
    if is_daily:
        seed_val = 500 + GameState.daily_index()
    rng.seed = seed_val
    for i in range(order.size() - 1, 0, -1):
        var j := rng.randi_range(0, i)
        var tmp = order[i]
        order[i] = order[j]
        order[j] = tmp
    return order

func cell_box(col: Color, r: int, c: int, dark := false) -> StyleBoxFlat:
    var reg: Array = cur["reg"]
    var n: int = cur["n"]
    var me: int = int(reg[r][c])
    var sb := StyleBoxFlat.new()
    sb.bg_color = col.darkened(0.07) if dark else col
    sb.border_color = Color(0, 0, 0, 0.20)
    sb.border_width_left = 1 if (c == 0 or int(reg[r][c - 1]) != me) else 0
    sb.border_width_right = 1 if (c == n - 1 or int(reg[r][c + 1]) != me) else 0
    sb.border_width_top = 1 if (r == 0 or int(reg[r - 1][c]) != me) else 0
    sb.border_width_bottom = 1 if (r == n - 1 or int(reg[r + 1][c]) != me) else 0
    sb.corner_radius_top_left = 0
    sb.corner_radius_top_right = 0
    sb.corner_radius_bottom_left = 0
    sb.corner_radius_bottom_right = 0
    sb.shadow_size = 0
    return sb

func build_board() -> void:
    for ch in grid.get_children():
        ch.queue_free()
    cells = {}
    var n: int = cur["n"]
    grid.columns = n
    if grid_lines:
        grid_lines.n = n
        grid_lines.queue_redraw()
    var vw := get_viewport_rect().size.x
    var content_w := vw - 32.0
    var cell: float = floor((content_w - 24.0) / float(n))
    var crown_sz: float = cell * 0.90
    var xfont: int = maxi(16, int(cell * 0.52))
    var cmap := region_color_map()
    cur["cmap"] = cmap
    var reg: Array = cur["reg"]
    for r in n:
        for c in n:
            var b := Button.new()
            b.text = ""
            b.custom_minimum_size = Vector2(cell, cell)
            b.focus_mode = Control.FOCUS_NONE
            var col := Color.html(GameState.REGION_COLORS[int(cmap[int(reg[r][c])])])
            b.add_theme_stylebox_override("normal", cell_box(col, r, c))
            b.add_theme_stylebox_override("hover", cell_box(col, r, c))
            b.add_theme_stylebox_override("pressed", cell_box(col, r, c, true))
            b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
            var cc := CenterContainer.new()
            cc.set_anchors_preset(Control.PRESET_FULL_RECT)
            cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
            b.add_child(cc)
            var ctr := TextureRect.new()
            ctr.texture = crown_tex
            ctr.custom_minimum_size = Vector2(crown_sz, crown_sz)
            ctr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            ctr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
            ctr.mouse_filter = Control.MOUSE_FILTER_IGNORE
            ctr.visible = false
            cc.add_child(ctr)
            var xl := GameState.make_label("×", xfont, Color(0, 0, 0, 0.55), true)
            xl.set_anchors_preset(Control.PRESET_FULL_RECT)
            xl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
            xl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
            xl.mouse_filter = Control.MOUSE_FILTER_IGNORE
            xl.visible = false
            b.add_child(xl)
            b.pressed.connect(_on_cell.bind(r, c))
            b.button_down.connect(_on_cell_down.bind(r, c))
            b.button_up.connect(_on_cell_up.bind(r, c))
            grid.add_child(b)
            cells[PuzzleLogic.key_of(r, c)] = {"btn": b, "crown": ctr, "x": xl, "col": col, "r": r, "c": c}

func cell_box_queen(col: Color, r: int, c: int) -> StyleBoxFlat:
    var sb := cell_box(col, r, c)
    sb.border_color = Color(1.0, 0.78, 0.30, 0.85)
    sb.border_width_left = 2
    sb.border_width_right = 2
    sb.border_width_top = 2
    sb.border_width_bottom = 2
    return sb

func render() -> void:
    if cur.is_empty():
        return
    var n: int = cur["n"]
    var reg: Array = cur["reg"]
    var clash_set := {}
    var keys := crowns.keys()
    for i in keys.size():
        for j in range(i + 1, keys.size()):
            var a := PuzzleLogic.parse_key(str(keys[i]))
            var b := PuzzleLogic.parse_key(str(keys[j]))
            if PuzzleLogic.is_touching(int(a[0]), int(a[1]), int(b[0]), int(b[1])) or int(reg[int(a[0])][int(a[1])]) == int(reg[int(b[0])][int(b[1])]):
                clash_set[str(keys[i])] = true
                clash_set[str(keys[j])] = true
    var attacked := {}
    if bool(GameState.settings["cross"]):
        for key in crowns.keys():
            var p := PuzzleLogic.parse_key(str(key))
            var r := int(p[0])
            var c := int(p[1])
            for rr in n:
                attacked[PuzzleLogic.key_of(rr, c)] = true
                attacked[PuzzleLogic.key_of(r, rr)] = true
            for dr in range(-1, 2):
                for dc in range(-1, 2):
                    var r2 := r + dr
                    var c2 := c + dc
                    if r2 >= 0 and r2 < n and c2 >= 0 and c2 < n:
                        attacked[PuzzleLogic.key_of(r2, c2)] = true
            for rr in n:
                for cc2 in n:
                    if int(reg[rr][cc2]) == int(reg[r][c]):
                        attacked[PuzzleLogic.key_of(rr, cc2)] = true
    for key in cells.keys():
        var cell: Dictionary = cells[key]
        var has := crowns.has(key)
        (cell["crown"] as TextureRect).visible = has
        var b := cell["btn"] as Button
        if clash_set.has(key):
            b.add_theme_stylebox_override("normal", cell_box(Color.html("FFD9D2"), int(cell["r"]), int(cell["c"])))
            b.add_theme_stylebox_override("hover", cell_box(Color.html("FFD9D2"), int(cell["r"]), int(cell["c"])))
        elif has:
            b.add_theme_stylebox_override("normal", cell_box_queen(cell["col"], int(cell["r"]), int(cell["c"])))
            b.add_theme_stylebox_override("hover", cell_box_queen(cell["col"], int(cell["r"]), int(cell["c"])))
        else:
            b.add_theme_stylebox_override("normal", cell_box(cell["col"], int(cell["r"]), int(cell["c"])))
            b.add_theme_stylebox_override("hover", cell_box(cell["col"], int(cell["r"]), int(cell["c"])))
        (cell["x"] as Label).visible = attacked.has(key) and not has

func render_hearts() -> void:
    for i in 3:
        heart_rects[i].texture = heart_red if i < lives else heart_grey

func fmt_time(s: int) -> String:
    return "%d:%02d" % [s / 60, s % 60]

func update_stats() -> void:
    time_v.text = fmt_time(int(seconds_f))
    moves_v.text = str(moves)
    queens_v.text = "%d/%d" % [crowns.size(), int(cur["n"])]
    clash_v.text = str(PuzzleLogic.clash_pairs(crowns, cur["reg"]))

func _process(delta: float) -> void:
    if cur.is_empty() or won or over or flash:
        return
    if press_key != "" and crowns.has(press_key) and Time.get_ticks_msec() - press_msec >= 450:
        history.append(crowns.duplicate())
        crowns.erase(press_key)
        moves += 1
        longpress_key = press_key
        longpress_msec = Time.get_ticks_msec()
        press_key = ""
        GameState.vibrate(30)
        render()
        update_stats()
    if not visible:
        return
    seconds_f += delta
    if int(seconds_f) != last_sec:
        last_sec = int(seconds_f)
        time_v.text = fmt_time(last_sec)

func _on_cell_down(r: int, c: int) -> void:
    press_key = PuzzleLogic.key_of(r, c)
    press_msec = Time.get_ticks_msec()

func _on_cell_up(_r: int, _c: int) -> void:
    press_key = ""

func _on_cell(r: int, c: int) -> void:
    if cur.is_empty() or won or over or flash:
        return
    var k := PuzzleLogic.key_of(r, c)
    if k == longpress_key and Time.get_ticks_msec() - longpress_msec < 400:
        return
    if crowns.has(k):
        return
    moves += 1
    if PuzzleLogic.would_clash(crowns, r, c, cur["reg"]):
        lives -= 1
        render_hearts()
        crowns[k] = 1
        flash = true
        render()
        update_stats()
        var cell: Dictionary = cells[k]
        (cell["btn"] as Button).add_theme_stylebox_override("normal", cell_box(Color.html("FF6B57"), r, c))
        (cell["crown"] as TextureRect).modulate = Color(1, 0.4, 0.35)
        GameState.play("error")
        GameState.vibrate(90)
        if not GameState.seen_clash:
            GameState.seen_clash = true
            GameState.save_game()
            get_tree().create_timer(0.55).timeout.connect(func() -> void: show_toast(GameState.t("coachclash")))
        get_tree().create_timer(0.8).timeout.connect(_end_flash.bind(k))
        return
    history.append(crowns.duplicate())
    crowns[k] = 1
    GameState.vibrate(15)
    GameState.play("pop")
    if not GameState.seen:
        GameState.seen = true
        GameState.save_game()
        show_toast(GameState.t("coach1"))
    render()
    update_stats()
    check_win()

func _end_flash(k: String) -> void:
    crowns.erase(k)
    flash = false
    if cells.has(k):
        (cells[k]["crown"] as TextureRect).modulate = Color.WHITE
    render()
    update_stats()
    if lives <= 0:
        over = true
        get_tree().create_timer(0.26).timeout.connect(func() -> void: over_card.show_card(palette_now()))

func check_win() -> void:
    if not PuzzleLogic.is_win(crowns, cur["reg"], int(cur["n"])):
        return
    won = true
    win_reward = 0
    var star_count := 3 if hints_used == 0 else (2 if hints_used == 1 else 1)
    GameState.play("win")
    GameState.vibrate(200)
    var sub := ""
    if is_daily:
        var today := GameState.today_str()
        if str(GameState.daily["done"]) != today:
            var yd := Time.get_date_dict_from_system()
            var y_unix := Time.get_unix_time_from_datetime_dict({"year": int(yd["year"]), "month": int(yd["month"]), "day": int(yd["day"]), "hour": 12, "minute": 0, "second": 0}) - 86400.0
            var ydd := Time.get_date_dict_from_unix_time(int(y_unix))
            var ystr := "%04d-%02d-%02d" % [int(ydd["year"]), int(ydd["month"]), int(ydd["day"])]
            GameState.daily["streak"] = (int(GameState.daily["streak"]) + 1) if str(GameState.daily["last"]) == ystr else 1
            GameState.daily["done"] = today
            GameState.daily["last"] = today
            GameState.save_game()
        sub = "%s\n%s %s · %s %d" % [GameState.t("daily"), GameState.t("timeLbl"), fmt_time(int(seconds_f)), GameState.t("movesLbl"), moves]
    else:
        var old := int(GameState.level_stars.get(cur_level, 0))
        if star_count > old:
            GameState.level_stars[cur_level] = star_count
        var reward := 0
        if old == 0:
            reward = 20 if cur_kind == "boss" else 10
            GameState.coins += reward
        GameState.save_game()
        GameState.emit_signal("progress_changed")
        sub = "%s %d · %s\n%s %s · %s %d" % [GameState.t("level"), cur_level, GameState.level_name(cur_level), GameState.t("timeLbl"), fmt_time(int(seconds_f)), GameState.t("movesLbl"), moves]
        win_reward = reward
    var has_next := (not is_daily) and cur_level < 90
    var payload := {"stars": star_count, "moves": moves, "time": fmt_time(int(seconds_f)), "has_next": has_next, "level": cur_level, "daily": is_daily, "boss": (not is_daily) and cur_kind == "boss", "reward": win_reward}
    get_tree().create_timer(0.4).timeout.connect(func() -> void: GameState.go("win", payload))

func do_hint() -> void:
    if cur.is_empty() or won or over or flash:
        return
    if GameState.coins < 20:
        show_toast(GameState.t("nocoins"))
        return
    var n: int = cur["n"]
    var reg: Array = cur["reg"]
    var sol: Array = cur["sol"]
    for r in n:
        var tc: int = sol[r]
        var tk := PuzzleLogic.key_of(r, tc)
        if crowns.has(tk):
            continue
        var rem: Array = []
        for key in crowns.keys():
            var p := PuzzleLogic.parse_key(str(key))
            var pr := int(p[0])
            var pc := int(p[1])
            if pr == r or pc == tc or maxi(abs(pr - r), abs(pc - tc)) < 2 or int(reg[pr][pc]) == int(reg[r][tc]):
                rem.append(key)
        history.append(crowns.duplicate())
        for key in rem:
            crowns.erase(key)
        crowns[tk] = 1
        hints_used += 1
        GameState.coins -= 20
        GameState.save_game()
        GameState.play("pop")
        render()
        update_stats()
        show_toast(GameState.t("hintok"))
        check_win()
        return
    for key in crowns.keys():
        var p := PuzzleLogic.parse_key(str(key))
        if int(sol[int(p[0])]) != int(p[1]):
            history.append(crowns.duplicate())
            crowns.erase(key)
            hints_used += 1
            GameState.coins -= 20
            GameState.save_game()
            render()
            update_stats()
            return

func do_undo() -> void:
    if history.is_empty() or won or over:
        return
    crowns = history.pop_back()
    moves += 1
    render()
    update_stats()

func do_clear() -> void:
    if crowns.is_empty() or won or over:
        return
    history.append(crowns.duplicate())
    crowns = {}
    render()
    update_stats()

func do_restart() -> void:
    if cur.is_empty():
        return
    crowns = {}
    history = []
    moves = 0
    hints_used = 0
    seconds_f = 0.0
    last_sec = -1
    lives = 3
    won = false
    over = false
    render_hearts()
    render()
    update_stats()
