extends SceneTree

var main_scene: Node
var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func capture() -> void:
    await RenderingServer.frame_post_draw
    var img := root.get_texture().get_image()
    img.save_png("/home/hatch/workspace/gq_v36_home.png")
    print("SAVED home")

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 300:
        stage = 1
        main_scene = load("res://scenes/main.tscn").instantiate()
        root.add_child(main_scene)
    elif stage == 1 and e > 3000:
        stage = 2
        capture()
    elif stage == 2 and e > 4200:
        print("HOME SHOT DONE")
        return true
    elif e > 12000:
        print("TIMEOUT")
        return true
    return false
