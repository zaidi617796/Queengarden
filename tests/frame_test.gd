extends SceneTree

var t0 := 0
var done := false

func _init() -> void:
    t0 = Time.get_ticks_msec()

func _process(_delta: float) -> bool:
    var e := Time.get_ticks_msec() - t0
    if not done and e > 400:
        done = true
        var tr := root.get_final_transform()
        var win := root.size
        print("window: ", win, " scale: ", tr.get_scale(), " origin: ", tr.origin)
        print("content width on screen: ", 360.0 * tr.get_scale().x)
        return true
    if e > 5000:
        return true
    return false
