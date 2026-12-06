extends Control

var screens := {}

func _ready() -> void:
    screens = {"splash": $Splash, "home": $Home, "game": $Game, "levels": $Levels, "settings": $Settings, "win": $Win}
    GameState.navigate.connect(_on_navigate)
    _show("splash", {})

func _on_navigate(screen_id: String, payload: Dictionary) -> void:
    _show(screen_id, payload)

func _show(screen_id: String, payload: Dictionary) -> void:
    for k in screens.keys():
        screens[k].visible = (k == screen_id)
    var s = screens[screen_id]
    if s.has_method("on_show"):
        s.on_show(payload)
