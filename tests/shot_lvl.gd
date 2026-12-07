extends SceneTree

var main_scene: Node
var game: Node
var t0 := 0
var stage := 0
var lvl := 2
var out := "/home/hatch/workspace/gq_level2.png"

func _init() -> void:
    t0 = Time.get_ticks_msec()
    var args := OS.get_cmdline_user_args()
    for i in args.size():
        if args[i] == "--level" and i + 1 < args.size():
            lvl = int(args[i + 1])
        if args[i] == "--out" and i + 1 < args.size():
            out = args[i + 1]

func capture() -> void:
    await RenderingServer.frame_post_draw
    var img := root.get_texture().get_image()
    img.save_png(out)
    print("SAVED ", out)

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 300:
        stage = 1
        main_scene = load("res://scenes/main.tscn").instantiate()
        root.add_child(main_scene)
        game = main_scene.get_node("Game")
    elif stage == 1 and e > 2400:
        stage = 2
        var gs = root.get_node_or_null("GameState")
        gs.call("go", "game", {"level": lvl})
    elif stage == 2 and e > 3300:
        stage = 3
        var cur: Dictionary = game.get("cur")
        var sol: Array = cur["sol"]
        game.call("_on_cell", 0, int(sol[0]))
    elif stage == 3 and e > 4100:
        stage = 4
        capture()
    elif stage == 4 and e > 5000:
        print("SHOT DONE")
        return true
    elif e > 12000:
        print("TIMEOUT")
        return true
    return false
