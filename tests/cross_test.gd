extends SceneTree

var t0 := 0
var stage := 0

func _init() -> void:
    t0 = Time.get_ticks_msec()

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if stage == 0 and e > 300:
        stage = 1
        var ps = load("res://scenes/main.tscn")
        root.add_child(ps.instantiate())
        var gs = root.get_node_or_null("GameState")
        print("cross after load: ", (gs.get("settings") as Dictionary)["cross"])
        if OS.has_feature("editor"):
            pass
        if "--set-on" in OS.get_cmdline_user_args() or "--set-on" in OS.get_cmdline_args():
            gs.set("settings", {"sound": true, "vibration": true, "cross": false, "lang": "en"})
            gs.call("save_game")
            print("cross set ON + saved by test")
    elif stage == 1 and e > 900:
        print("CROSS TEST DONE")
        return true
    return false
