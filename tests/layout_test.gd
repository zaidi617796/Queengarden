extends SceneTree

var main_scene: Node
var gs: Node
var game: Node
var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func el() -> int:
    return Time.get_ticks_msec() - t0

func _process(_delta: float) -> bool:
    var e := el()
    if stage == 0 and e > 200:
        stage = 1
        var ps = load("res://scenes/main.tscn")
        main_scene = ps.instantiate()
        root.add_child(main_scene)
        gs = root.get_node_or_null("GameState")
        print("GameState autoload: ", gs != null)
        game = main_scene.get_node("Game")
        gs.call("go", "game", {"diff": "easy", "idx": 1})
    elif stage == 1 and e > 600:
        stage = 2
        var cells: Dictionary = game.get("cells")
        print("game visible: ", game.get("visible"), " cells: ", cells.size())
        var first: Control = cells["0,0"]["btn"]
        print("cell size: ", first.size, " frame size: ", (game.get("frame") as Control).size)
        var cur: Dictionary = game.get("cur")
        var sol: Array = cur["sol"]
        game.call("_on_cell", 1, int(sol[1]))
        print("after correct tap: crowns=", (game.get("crowns") as Dictionary).size(), " lives=", game.get("lives"))
        var badc := (int(sol[1]) + 2) % 5
        game.call("_on_cell", 1, badc)
        print("during flash: lives=", game.get("lives"), " crowns=", (game.get("crowns") as Dictionary).size())
    elif stage == 2 and e > 1700:
        stage = 3
        print("after flash: crowns=", (game.get("crowns") as Dictionary).size(), " lives=", game.get("lives"))
        game.call("_on_cell", 0, 0)
        print("wrong2 tapped (same column): lives=", game.get("lives"))
    elif stage == 3 and e > 2800:
        stage = 4
        game.call("_on_cell", 2, 0)
        print("wrong3 tapped: lives=", game.get("lives"))
    elif stage == 4 and e > 3900:
        stage = 5
        var oc: Control = game.get("over_card")
        print("game over card visible: ", oc.visible, " lives=", game.get("lives"))
        gs.call("go", "game", {"diff": "hard", "idx": 1})
    elif e > 9000:
        print("TIMEOUT QUIT stage=", stage)
        return true
    elif stage == 5 and e > 4300:
        stage = 6
        var cells2: Dictionary = game.get("cells")
        var fcell: Control = cells2["0,0"]["btn"]
        print("hard cells: ", cells2.size(), " cell size: ", fcell.size, " frame: ", (game.get("frame") as Control).size)
        print("LAYOUT TEST DONE")
        return true
    return false
