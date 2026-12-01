extends Control
## App shell — level select aur game screen ke darmiyan navigation.

const LevelSelect := preload("res://scripts/level_select.gd")
const GameScreen := preload("res://scripts/game_screen.gd")

var screens: Dictionary = {}
var current: Control = null

func _ready() -> void:
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	var bg := ColorRect.new()
	bg.color = UI.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_add_screen("levels", LevelSelect.new())
	_add_screen("game", GameScreen.new())

	screens["levels"].level_selected.connect(_on_level_selected)
	screens["game"].back_requested.connect(func() -> void: show_screen("levels"))
	screens["game"].next_requested.connect(func(idx: int) -> void: screens["game"].start_level(idx))

	show_screen("levels")

func _add_screen(id: String, s: Control) -> void:
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.visible = false
	add_child(s)
	screens[id] = s

func show_screen(id: String) -> void:
	if current != null:
		current.visible = false
	current = screens[id]
	current.visible = true
	if current.has_method("refresh"):
		current.call("refresh")

func _on_level_selected(idx: int) -> void:
	show_screen("game")
	screens["game"].start_level(idx)
