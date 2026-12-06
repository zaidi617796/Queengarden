extends Control

var bar: ProgressBar
var started := false

func _ready() -> void:
    var bg := ColorRect.new()
    bg.color = Color(1.0, 0.973, 0.906)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var cc := CenterContainer.new()
    cc.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(cc)
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 16)
    cc.add_child(v)
    var art := TextureRect.new()
    art.texture = load("res://assets/home_art.png")
    art.custom_minimum_size = Vector2(230, 270)
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    v.add_child(art)
    var title := GameState.make_label("Garden Queens", 34, Color.html("17352A"), true)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    v.add_child(title)
    bar = ProgressBar.new()
    bar.min_value = 0
    bar.max_value = 100
    bar.value = 0
    bar.show_percentage = false
    bar.custom_minimum_size = Vector2(200, 10)
    bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    bar.add_theme_stylebox_override("background", GameState.flat(Color(0, 0, 0, 0.08), 5))
    bar.add_theme_stylebox_override("fill", GameState.flat(Color.html("1E9E57"), 5))
    v.add_child(bar)

func on_show(_payload: Dictionary) -> void:
    if started:
        return
    started = true
    bar.value = 0
    var tw := create_tween()
    tw.tween_property(bar, "value", 100.0, 1.4)
    tw.tween_callback(func() -> void: GameState.go("home"))
