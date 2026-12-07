extends SceneTree

var main_scene: Node
var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func find_tex(c: Node) -> TextureRect:
    for ch in c.get_children():
        if ch is TextureRect:
            return ch
        var r := find_tex(ch)
        if r:
            return r
    return null

func check(btn: Control, label: String) -> void:
    var tex := find_tex(btn)
    if tex == null:
        print(label, ": NO TEXTURE")
        return
    var bc := btn.get_global_rect().get_center()
    var tc := tex.get_global_rect().get_center()
    var d := (bc - tc).length()
    print(label, ": offset=", snappedf(d, 0.1), "px btn=", btn.get_global_rect().size, " icon=", tex.get_global_rect().size)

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
        var game: Control = main_scene.get_node("Game")
        check(game.get("back_btn"), "back")
        check(game.get("pause_btn"), "gear")
        var btns: Array = game.get("bottom_btns")
        var names := ["hint", "undo", "clear"]
        for i in btns.size():
            check(btns[i], names[i])
        print("CENTER TEST DONE")
        return true
    elif e > 8000:
        print("TIMEOUT")
        return true
    return false
