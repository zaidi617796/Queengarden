extends SceneTree

var main_scene: Node
var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 200:
        stage = 1
        main_scene = load("res://scenes/main.tscn").instantiate()
        root.add_child(main_scene)
    elif stage == 1 and e > 3200:
        stage = 2
        var img := root.get_texture().get_image()
        img.save_png("/tmp/gq_home_landscape.png")
        print("shot size: ", img.get_size())
        var gs = root.get_node_or_null("GameState")
        gs.call("go", "game", {"level": 1})
    elif stage == 2 and e > 4200:
        stage = 3
        var img2 := root.get_texture().get_image()
        img2.save_png("/tmp/gq_game_landscape.png")
        print("FLOW SHOT DONE")
        return true
    elif e > 10000:
        print("TIMEOUT")
        return true
    return false
