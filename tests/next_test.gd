extends SceneTree

var main_scene: Node
var game: Node
var win: Node
var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 300:
        stage = 1
        main_scene = load("res://scenes/main.tscn").instantiate()
        root.add_child(main_scene)
        game = main_scene.get_node("Game")
        win = main_scene.get_node("Win")
        var gs = root.get_node_or_null("GameState")
        print("L2 info n: ", int(gs.call("level_info", 2)["n"]), " L3 info n: ", int(gs.call("level_info", 3)["n"]), " L5 info n: ", int(gs.call("level_info", 5)["n"]))
        gs.call("go", "game", {"level": 2})
    elif stage == 1 and e > 900:
        stage = 2
        var cur: Dictionary = game.get("cur")
        print("playing level: ", game.get("cur_level"), " board n: ", cur["n"])
        var sol: Array = cur["sol"]
        for r in int(cur["n"]):
            game.call("_on_cell", r, int(sol[r]))
    elif stage == 2 and e > 1900:
        stage = 3
        print("win screen visible: ", (win as Control).visible)
        win.call("_on_next")
    elif stage == 3 and e > 2500:
        stage = 4
        var cur2: Dictionary = game.get("cur")
        print("after Next -> level: ", game.get("cur_level"), " board n: ", cur2["n"])
        print("NEXT TEST DONE")
        return true
    elif e > 9000:
        print("TIMEOUT stage=", stage)
        return true
    return false
