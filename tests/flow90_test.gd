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
        main_scene = load("res://scenes/main.tscn").instantiate()
        root.add_child(main_scene)
        game = main_scene.get_node("Game")
        var gs = root.get_node_or_null("GameState")
        print("levels90: ", (gs.get("levels90") as Array).size(), " current: ", gs.call("current_level"))
        gs.set("coins", 250)
    elif stage == 1 and e > 2600:
        stage = 2
        var gs = root.get_node_or_null("GameState")
        gs.call("go", "levels")
    elif stage == 2 and e > 3100:
        stage = 3
        var levels_node: Control = main_scene.get_node("Levels")
        var map_node = levels_node.get("map")
        print("map nodes: ", (map_node.get("points") as Array).size(), " levels visible: ", levels_node.visible)
        var gs = root.get_node_or_null("GameState")
        gs.call("go", "game", {"level": 10})
    elif stage == 3 and e > 3600:
        stage = 4
        var cur: Dictionary = game.get("cur")
        print("boss board n: ", cur["n"], " kind: ", game.get("cur_kind"))
        var sol: Array = cur["sol"]
        for r in int(cur["n"]):
            game.call("_on_cell", r, int(sol[r]))
    elif stage == 4 and e > 4600:
        stage = 5
        var gs = root.get_node_or_null("GameState")
        var win: Control = main_scene.get_node("Win")
        print("boss win visible: ", win.visible, " coins(250+20): ", gs.get("coins"), " L10 stars: ", int((gs.get("level_stars") as Dictionary).get(10, 0)))
        gs.call("go", "game", {"level": 1})
    elif stage == 5 and e > 5100:
        stage = 6
        var cur: Dictionary = game.get("cur")
        var sol: Array = cur["sol"]
        for r in int(cur["n"]):
            game.call("_on_cell", r, int(sol[r]))
    elif stage == 6 and e > 6100:
        stage = 7
        var gs = root.get_node_or_null("GameState")
        print("after L1 coins(270+10): ", gs.get("coins"), " current now: ", gs.call("current_level"), " completed: ", gs.call("completed_count"))
        print("FLOW90 DONE")
        return true
    elif e > 12000:
        print("TIMEOUT stage=", stage)
        return true
    return false
