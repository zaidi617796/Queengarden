extends SceneTree

var main_scene: Node
var game: Node
var win: Node
var t0 := 0
var stage := 0
var phase_t := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func capture() -> void:
    await RenderingServer.frame_post_draw
    var img := root.get_texture().get_image()
    img.save_png("/home/hatch/workspace/gq_v34_win.png")
    print("SAVED win")

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 300:
        stage = 1
        main_scene = load("res://scenes/main.tscn").instantiate()
        root.add_child(main_scene)
        game = main_scene.get_node("Game")
        win = main_scene.get_node("Win")
    elif stage == 1 and e > 2600:
        stage = 2
        var gs = root.get_node_or_null("GameState")
        gs.call("go", "game", {"level": 1})
    elif stage == 2 and e > 3300:
        stage = 3
        var cur: Dictionary = game.get("cur")
        var sol: Array = cur["sol"]
        for r in int(cur["n"]):
            game.call("_on_cell", r, int(sol[r]))
    elif stage == 3:
        if (win as Control).visible:
            stage = 5
            phase_t = e
        elif e > 10000:
            print("WIN TIMEOUT")
            return true
    elif stage == 5 and e - phase_t > 1800:
        stage = 4
        capture()
    elif stage == 4 and e > 200:
        print("WIN SHOT DONE")
        return true
    return false
