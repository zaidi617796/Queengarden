extends SceneTree

var main_scene: Node
var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func capture() -> void:
    await RenderingServer.frame_post_draw
    var img := root.get_texture().get_image()
    img.save_png("/home/hatch/workspace/gq_v34_map.png")
    print("SAVED map")

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 300:
        stage = 1
        main_scene = load("res://scenes/main.tscn").instantiate()
        root.add_child(main_scene)
    elif stage == 1 and e > 2600:
        stage = 2
        var gs = root.get_node_or_null("GameState")
        gs.call("go", "levels")
    elif stage == 2 and e > 3600:
        stage = 3
        capture()
    elif stage == 3 and e > 4600:
        print("MAP SHOT DONE")
        return true
    elif e > 12000:
        print("TIMEOUT")
        return true
    return false
