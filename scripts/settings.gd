extends Control

var bg: ColorRect
var title_lbl: Label
var back_btn: Button
var row_labels := {}
var note_lbl: Label
var lang_label: Label
var lang_btns := {}
var toggles := {}
var return_to := "home"

func _set_ignore(c: Control) -> void:
    c.mouse_filter = Control.MOUSE_FILTER_IGNORE
    for ch in c.get_children():
        if ch is Control:
            _set_ignore(ch)

func _ready() -> void:
    bg = ColorRect.new()
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 16)
    margin.add_theme_constant_override("margin_right", 16)
    margin.add_theme_constant_override("margin_top", 12)
    margin.add_theme_constant_override("margin_bottom", 16)
    add_child(margin)
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 4)
    margin.add_child(v)

    var top := HBoxContainer.new()
    top.add_theme_constant_override("separation", 8)
    v.add_child(top)
    back_btn = Button.new()
    back_btn.text = "‹"
    back_btn.custom_minimum_size = Vector2(44, 44)
    back_btn.pressed.connect(func() -> void: GameState.play("click"); GameState.go(return_to))
    top.add_child(back_btn)
    title_lbl = GameState.make_label("", 20, Color.BLACK, true)
    title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    top.add_child(title_lbl)
    var sp := Control.new()
    sp.custom_minimum_size = Vector2(44, 44)
    top.add_child(sp)

    for key in ["sound", "vibration", "cross"]:
        var row_btn := Button.new()
        row_btn.custom_minimum_size = Vector2(0, 56)
        row_btn.add_theme_stylebox_override("normal", GameState.flat(Color(0, 0, 0, 0), 0))
        row_btn.add_theme_stylebox_override("hover", GameState.flat(Color(0, 0, 0, 0), 0))
        row_btn.add_theme_stylebox_override("pressed", GameState.flat(Color(0, 0, 0, 0.05), 0))
        row_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
        var hb := HBoxContainer.new()
        hb.set_anchors_preset(Control.PRESET_FULL_RECT)
        hb.add_theme_constant_override("separation", 8)
        row_btn.add_child(hb)
        var lbl := GameState.make_label("", 17, Color.BLACK, true)
        lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        hb.add_child(lbl)
        row_labels[key] = lbl
        var tog := Control.new()
        tog.custom_minimum_size = Vector2(60, 34)
        tog.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        var track := Panel.new()
        track.set_anchors_preset(Control.PRESET_FULL_RECT)
        tog.add_child(track)
        var knob := Panel.new()
        knob.custom_minimum_size = Vector2(28, 28)
        knob.size = Vector2(28, 28)
        knob.position = Vector2(3, 3)
        tog.add_child(knob)
        hb.add_child(tog)
        toggles[key] = {"track": track, "knob": knob}
        _set_ignore(hb)
        row_btn.pressed.connect(_flip.bind(key))
        v.add_child(row_btn)

    note_lbl = GameState.make_label("", 13, Color.BLACK)
    note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_child(note_lbl)

    var lang_row := HBoxContainer.new()
    lang_row.custom_minimum_size = Vector2(0, 56)
    lang_row.add_theme_constant_override("separation", 8)
    v.add_child(lang_row)
    lang_label = GameState.make_label("", 17, Color.BLACK, true)
    lang_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    lang_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    lang_row.add_child(lang_label)
    for l in ["en", "ur"]:
        var lb := Button.new()
        lb.custom_minimum_size = Vector2(86, 44)
        lb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        lb.pressed.connect(_set_lang.bind(l))
        lang_row.add_child(lb)
        lang_btns[l] = lb

    refresh()

func _flip(key: String) -> void:
    GameState.settings[key] = not bool(GameState.settings[key])
    GameState.save_game()
    GameState.emit_signal("settings_changed")
    if key == "sound" and bool(GameState.settings["sound"]):
        GameState.play("pop")
    elif key == "vibration" and bool(GameState.settings["vibration"]):
        GameState.vibrate(30)
    else:
        GameState.play("click")
    _refresh_toggles(true)

func _set_lang(l: String) -> void:
    if str(GameState.settings["lang"]) == l:
        return
    GameState.settings["lang"] = l
    GameState.save_game()
    GameState.emit_signal("settings_changed")
    GameState.play("click")
    refresh()

func on_show(payload: Dictionary) -> void:
    return_to = str(payload.get("from", "home"))
    refresh()

func _refresh_toggles(animate: bool) -> void:
    var pal := GameState.palette()
    for key in toggles.keys():
        var on := bool(GameState.settings[key])
        var track: Panel = toggles[key]["track"]
        var knob: Panel = toggles[key]["knob"]
        track.add_theme_stylebox_override("panel", GameState.flat(pal["start2"] if on else Color.html("D9CFBC"), 17))
        knob.add_theme_stylebox_override("panel", GameState.flat(Color.WHITE, 14))
        var target_x := 29.0 if on else 3.0
        if animate:
            var tw := create_tween()
            tw.tween_property(knob, "position:x", target_x, 0.16)
        else:
            knob.position.x = target_x

func refresh() -> void:
    var pal := GameState.palette()
    bg.color = pal["bg"]
    title_lbl.text = GameState.t("settings")
    title_lbl.add_theme_color_override("font_color", pal["ink"])
    GameState.style_button(back_btn, pal["surface"], pal["ink"], 24, 22)
    var names := {"sound": GameState.t("sounds"), "vibration": GameState.t("vibration"), "cross": GameState.t("cross")}
    for k in row_labels.keys():
        (row_labels[k] as Label).text = names[k]
        (row_labels[k] as Label).add_theme_color_override("font_color", pal["ink"])
    note_lbl.text = GameState.t("crossnote")
    note_lbl.add_theme_color_override("font_color", pal["sub"])
    lang_label.text = GameState.t("language")
    lang_label.add_theme_color_override("font_color", pal["ink"])
    var ur := str(GameState.settings["lang"]) == "ur"
    (lang_btns["en"] as Button).text = "انگریزی" if ur else "English"
    (lang_btns["ur"] as Button).text = "اردو" if ur else "Urdu"
    for l in lang_btns.keys():
        var b: Button = lang_btns[l]
        if str(GameState.settings["lang"]) == l:
            GameState.style_button(b, pal["accdark"], Color.WHITE, 15, 12)
        else:
            GameState.style_button(b, Color(0, 0, 0, 0), pal["ink"], 15, 12)
    _refresh_toggles(false)
