extends SceneTree

var main_scene: Node
var game: Node
var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 200:
        stage = 1
        var ps = load("res://scenes/main.tscn")
        main_scene = ps.instantiate()
        root.add_child(main_scene)
        game = main_scene.get_node("Game")
        var gs = root.get_node_or_null("GameState")
        print("cross default: ", (gs.get("settings") as Dictionary)["cross"])
        print("bottom buttons: ", (game.get("bottom_btns") as Array).size())
        gs.call("go", "game", {"diff": "easy", "idx": 1})
    elif stage == 1 and e > 600:
        stage = 2
        var cur: Dictionary = game.get("cur")
        var sol: Array = cur["sol"]
        for r in 5:
            game.call("_on_cell", r, int(sol[r]))
        print("won flag: ", game.get("won"))
    elif stage == 2 and e > 1600:
        stage = 3
        var win: Control = main_scene.get_node("Win")
        print("win screen visible: ", win.visible, " game visible: ", (game as Control).visible)
        print("WIN TEST DONE")
        return true
    elif e > 8000:
        print("TIMEOUT stage=", stage)
        return true
    return false
