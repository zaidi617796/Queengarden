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
        gs.call("go", "game", {"diff": "easy", "idx": 1})
    elif stage == 1 and e > 600:
        stage = 2
        game.call("_on_cell", 1, 0)
        game.call("_on_cell", 1, 2)
        print("tapped wrong: lives=", game.get("lives"), " crowns=", (game.get("crowns") as Dictionary).size())
    elif stage == 2 and e > 2600:
        stage = 3
        print("after 2s: crowns=", (game.get("crowns") as Dictionary).size(), " lives=", game.get("lives"), " flash=", game.get("flash"))
        print("FLASH TEST DONE")
        return true
    elif e > 8000:
        print("TIMEOUT stage=", stage)
        return true
    return false
