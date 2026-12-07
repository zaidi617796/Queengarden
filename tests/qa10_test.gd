extends SceneTree

var main_scene: Node
var game: Node
var win: Node
var gs: Node
var t0 := 0
var lvl := 0
var phase := 0
var phase_t := 0
var expected := [5, 5, 5, 5, 6, 6, 6, 6, 7, 9]
var results: Array[String] = []
var fails := 0

func now() -> int:
    return Time.get_ticks_msec() - t0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func report() -> void:
    for r in results:
        print(r)
    print("QA10 DONE fails=", fails)

func _process(_delta: float) -> bool:
    var e := now()
    if lvl == 0:
        if e > 300:
            main_scene = load("res://scenes/main.tscn").instantiate()
            root.add_child(main_scene)
            game = main_scene.get_node("Game")
            win = main_scene.get_node("Win")
            gs = root.get_node_or_null("GameState")
            lvl = 1
            gs.call("go", "game", {"level": 1})
            phase = 1
            phase_t = e
        return false
    if phase == 1 and e - phase_t > 500:
        var cur: Dictionary = game.get("cur")
        var n: int = int(cur["n"])
        var ok_size: bool = n == expected[lvl - 1] and int(game.get("cur_level")) == lvl
        var cells: Dictionary = game.get("cells")
        var ok_cells: bool = cells.size() == n * n
        var sol: Array = cur["sol"]
        for r in n:
            game.call("_on_cell", r, int(sol[r]))
        var ok_won: bool = game.get("won")
        results.append("L%d: size %s, cells %s, win %s" % [lvl, "OK" if ok_size else "WRONG(n=" + str(n) + ")", "OK" if ok_cells else "WRONG", "OK" if ok_won else "FAIL"])
        if not (ok_size and ok_cells and ok_won):
            fails += 1
        phase = 2
        phase_t = e
    elif phase == 2:
        if (win as Control).visible:
            if lvl >= 10:
                results.append("L10: boss win screen OK")
                report()
                return true
            win.call("_on_next")
            phase = 3
            phase_t = e
        elif e - phase_t > 6000:
            results.append("L%d: WIN SCREEN TIMEOUT" % lvl)
            fails += 1
            report()
            return true
    elif phase == 3 and e - phase_t > 500:
        var nl := lvl + 1
        var cur2: Dictionary = game.get("cur")
        var ok_next: bool = int(game.get("cur_level")) == nl and int(cur2["n"]) == expected[nl - 1]
        results.append("L%d -> Next -> L%d: %s (board %dx%d)" % [lvl, nl, "OK" if ok_next else "FAIL", int(cur2["n"]), int(cur2["n"])])
        if not ok_next:
            fails += 1
        lvl = nl
        phase = 1
        phase_t = e
    if e > 150000:
        results.append("GLOBAL TIMEOUT")
        fails += 1
        report()
        return true
    return false
