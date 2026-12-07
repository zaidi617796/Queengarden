extends SceneTree

var main_scene: Node
var game: Node
var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func capture(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := root.get_texture().get_image()
    img.save_png(path)
    print("SAVED ", path, " size=", img.get_size())

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 300:
        stage = 1
        main_scene = load("res://scenes/main.tscn").instantiate()
        root.add_child(main_scene)
        game = main_scene.get_node("Game")
        var gs = root.get_node_or_null("GameState")
        
    elif stage == 1 and e > 2600:
        stage = 15
        var gs2 = root.get_node_or_null("GameState")
        gs2.call("go", "game", {"level": 1})
    elif stage == 15 and e > 3600:
        stage = 2
        game.call("_on_cell", 0, 3)
        game.call("_on_cell", 1, 0)
    elif stage == 2 and e > 2400:
        stage = 3
        capture("/home/hatch/workspace/gq_game_screen.png")
    elif stage == 3 and e > 3400:
        print("SHOT DONE")
        return true
    elif e > 12000:
        print("TIMEOUT stage=", stage)
        return true
    return false
