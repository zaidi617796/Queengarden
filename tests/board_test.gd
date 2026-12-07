extends SceneTree

var main_scene: Node
var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func box_of(game: Node, r: int, c: int) -> StyleBoxFlat:
    var cells: Dictionary = game.get("cells")
    var cell: Dictionary = cells[("%d,%d" % [r, c])]
    return (cell["btn"] as Button).get_theme_stylebox("normal") as StyleBoxFlat

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 200:
        stage = 1
        main_scene = load("res://scenes/main.tscn").instantiate()
        root.add_child(main_scene)
        var gs = root.get_node_or_null("GameState")
        gs.call("go", "game", {"level": 1})
    elif stage == 1 and e > 1200:
        stage = 2
        var game: Node = main_scene.get_node("Game")
        var grid: GridContainer = game.get("grid")
        print("grid gap h/v: ", grid.get_theme_constant("h_separation"), "/", grid.get_theme_constant("v_separation"))
        var same_a := box_of(game, 0, 1)
        var same_b := box_of(game, 0, 2)
        print("same-region edge (must be 0/0): ", same_a.border_width_right, "/", same_b.border_width_left, " radius: ", same_a.corner_radius_top_left)
        var diff_a := box_of(game, 0, 0)
        print("diff-region edge (must be 1): ", diff_a.border_width_right)
        var cells: Dictionary = game.get("cells")
        var b00: Button = (cells["0,0"] as Dictionary)["btn"]
        var b01: Button = (cells["0,1"] as Dictionary)["btn"]
        print("cells touch (x+w == next x): ", b00.global_position.x + b00.size.x == b01.global_position.x)
        print("BOARD TEST DONE")
        return true
    elif e > 8000:
        print("TIMEOUT")
        return true
    return false
