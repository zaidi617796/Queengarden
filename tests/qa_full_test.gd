extends SceneTree

var main_scene: Node
var game: Node
var win: Node
var gs: Node
var t0 := 0
var lvl := 0
var from_lvl := 11
var to_lvl := 90
var phase := 0
var phase_t := 0
var expected := [5, 5, 5, 5, 6, 6, 6, 6, 7, 9]
var fails: Array[String] = []
var passed := 0

func now() -> int:
    return Time.get_ticks_msec() - t0

func _init() -> void:
    t0 = Time.get_ticks_msec()
    var args := OS.get_cmdline_user_args()
    for i in args.size():
        if args[i] == "--from" and i + 1 < args.size():
            from_lvl = int(args[i + 1])
        if args[i] == "--to" and i + 1 < args.size():
            to_lvl = int(args[i + 1])

func report() -> void:
    print("RANGE ", from_lvl, "-", to_lvl, " passed=", passed, " fails=", fails.size())
    for f in fails:
        print("FAIL: ", f)
    print("QA FULL DONE")

func _process(_delta: float) -> bool:
    var e := now()
    if lvl == 0:
        if e > 300:
            main_scene = load("res://scenes/main.tscn").instantiate()
            root.add_child(main_scene)
            game = main_scene.get_node("Game")
            win = main_scene.get_node("Win")
            gs = root.get_node_or_null("GameState")
            lvl = from_lvl
            gs.call("go", "game", {"level": lvl})
            phase = 1
            phase_t = e
        return false
    if phase == 1 and e - phase_t > 450:
        var cur: Dictionary = game.get("cur")
        var n: int = int(cur["n"])
        var exp_n: int = expected[(lvl - 1) % 10]
        if n != exp_n or int(game.get("cur_level")) != lvl:
            fails.append("L%d wrong size n=%d expected %d" % [lvl, n, exp_n])
        var cells: Dictionary = game.get("cells")
        if cells.size() != n * n:
            fails.append("L%d cells %d != %d" % [lvl, cells.size(), n * n])
        var sol: Array = cur["sol"]
        for r in n:
            game.call("_on_cell", r, int(sol[r]))
        if not bool(game.get("won")):
            fails.append("L%d solution did not win" % lvl)
        phase = 2
        phase_t = e
    elif phase == 2:
        if (win as Control).visible:
            var tl: Label = win.get("title_lbl")
            var is_boss := lvl % 10 == 0
            var boss_txt: String = gs.call("t", "bosswin")
            if is_boss and tl.text != boss_txt:
                fails.append("L%d boss title wrong: '%s'" % [lvl, tl.text])
            if not is_boss and tl.text == boss_txt:
                fails.append("L%d normal level shows boss title" % lvl)
            if lvl >= to_lvl:
                var nb: Button = win.get("next_btn")
                if lvl == 90 and nb != null and nb.visible:
                    fails.append("L90 Next button should be hidden")
                passed += 1
                report()
                return true
            win.call("_on_next")
            phase = 3
            phase_t = e
        elif e - phase_t > 6000:
            fails.append("L%d win screen timeout" % lvl)
            report()
            return true
    elif phase == 3 and e - phase_t > 450:
        var nl := lvl + 1
        var cur2: Dictionary = game.get("cur")
        if int(game.get("cur_level")) != nl or int(cur2["n"]) != expected[(nl - 1) % 10]:
            fails.append("L%d -> Next -> L%d broken (cur=%d n=%d)" % [lvl, nl, int(game.get("cur_level")), int(cur2["n"])])
        passed += 1
        lvl = nl
        phase = 1
        phase_t = e
    if e > 400000:
        fails.append("global timeout at L%d" % lvl)
        report()
        return true
    return false
