class_name MapControl
extends Control

signal node_chosen(idx)
signal node_locked

const TOP := 40.0
const STEP := 96.0
const NODE := 64.0
const TOTAL := 90

var points: Array[Vector2] = []
var gold_tex: Texture2D
var grey_tex: Texture2D
var lock_tex: Texture2D
var flower_tex: Texture2D
var crown_tex: Texture2D
var pulse: Tween

func _init() -> void:
    gold_tex = load("res://assets/star_gold.png")
    grey_tex = load("res://assets/star_grey.png")
    lock_tex = load("res://assets/lock.png")
    flower_tex = load("res://assets/flower_icon.png")
    crown_tex = load("res://assets/crown.png")

func node_center_y(idx: int) -> float:
    return TOP + float(idx - 1) * STEP + NODE / 2.0

func rebuild(w: float) -> void:
    for ch in get_children():
        remove_child(ch)
        ch.free()
    if pulse and pulse.is_valid():
        pulse.kill()
    points = []
    for i in TOTAL:
        var x := w * (0.5 + 0.30 * sin(float(i) * 0.95))
        points.append(Vector2(x, node_center_y(i + 1)))
    custom_minimum_size = Vector2(w, TOP + float(TOTAL - 1) * STEP + 150.0)
    size.x = w
    var pal := GameState.palette()
    var cur := GameState.current_level()
    for i in TOTAL:
        var n := i + 1
        var st := int(GameState.level_stars.get(n, 0))
        var is_cur := n == cur and st == 0
        var locked := st == 0 and not is_cur
        var is_boss := n % 10 == 0
        var b := Button.new()
        b.text = ""
        b.custom_minimum_size = Vector2(NODE, NODE)
        b.size = Vector2(NODE, NODE)
        b.position = points[i] - Vector2(NODE, NODE) / 2.0
        b.focus_mode = Control.FOCUS_NONE
        var bgc: Color
        if st > 0:
            bgc = Color.html("58C96B")
        elif is_cur:
            bgc = Color.html("E8A90C") if is_boss else Color.html("FFC53D")
        else:
            bgc = Color.html("D9CFBC")
        GameState.style_button(b, bgc, Color.WHITE, 20, 32)
        if st > 0:
            var ic := TextureRect.new()
            ic.texture = crown_tex if is_boss else flower_tex
            ic.custom_minimum_size = Vector2(36, 36)
            ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
            ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
            ic.set_anchors_preset(Control.PRESET_CENTER)
            b.add_child(ic)
            ic.position = Vector2(14, 8)
            ic.size = Vector2(36, 36)
            var sh := HBoxContainer.new()
            sh.alignment = BoxContainer.ALIGNMENT_CENTER
            sh.add_theme_constant_override("separation", 1)
            sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
            sh.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
            sh.position = Vector2(10, 44)
            sh.size = Vector2(44, 12)
            for sm in 3:
                var sr := TextureRect.new()
                sr.texture = gold_tex if sm < st else grey_tex
                sr.custom_minimum_size = Vector2(11, 11)
                sr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
                sr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
                sr.mouse_filter = Control.MOUSE_FILTER_IGNORE
                sh.add_child(sr)
            b.add_child(sh)
        elif is_cur:
            var num := GameState.make_label(str(n), 20, Color.WHITE, true)
            num.set_anchors_preset(Control.PRESET_FULL_RECT)
            num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
            num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
            num.mouse_filter = Control.MOUSE_FILTER_IGNORE
            b.add_child(num)
        else:
            var lk := TextureRect.new()
            lk.texture = lock_tex
            lk.custom_minimum_size = Vector2(26, 26)
            lk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            lk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
            lk.mouse_filter = Control.MOUSE_FILTER_IGNORE
            lk.set_anchors_preset(Control.PRESET_CENTER)
            b.add_child(lk)
            lk.position = Vector2(19, 19)
            lk.size = Vector2(26, 26)
        b.pressed.connect(_on_node.bind(n, locked))
        add_child(b)
        if is_cur:
            b.pivot_offset = Vector2(NODE, NODE) / 2.0
            pulse = create_tween().set_loops()
            pulse.tween_property(b, "scale", Vector2(1.07, 1.07), 0.75)
            pulse.tween_property(b, "scale", Vector2.ONE, 0.75)
    queue_redraw()

func _on_node(n: int, locked: bool) -> void:
    if locked:
        emit_signal("node_locked")
    else:
        GameState.play("click")
        emit_signal("node_chosen", n)

func _draw() -> void:
    if points.size() < 2:
        return
    var sand := Color.html("EAD9AE")
    var dot := Color.html("D9BE8C")
    for i in range(points.size() - 1):
        draw_line(points[i], points[i + 1], sand, 36.0, true)
        draw_circle(points[i], 18.0, sand)
        var seg := points[i + 1] - points[i]
        var steps := int(seg.length() / 24.0)
        for sm in range(1, steps + 1):
            draw_circle(points[i] + seg * (float(sm) / float(steps + 1)), 3.5, dot)
    draw_circle(points[points.size() - 1], 18.0, sand)
