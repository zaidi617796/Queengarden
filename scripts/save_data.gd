extends Node
## Autoload "Save" — har level ke best stars, auto-cross aur sound
## setting, ConfigFile me persist (web version session-only thi,
## app me progress hamesha save rehta hai).

const SAVE_PATH := "user://garden_queens.cfg"

var stars: Dictionary = {} # level idx (String) -> best stars (int)
var auto_cross: bool = true
var sound: bool = true

func _ready() -> void:
	load_data()

func load_data() -> void:
	stars = {}
	auto_cross = true
	sound = true
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		var stored = cfg.get_value("gq", "stars", null)
		if stored is Dictionary:
			stars = stored
		auto_cross = bool(cfg.get_value("gq", "auto_cross", true))
		sound = bool(cfg.get_value("gq", "sound", true))

func persist() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("gq", "stars", stars)
	cfg.set_value("gq", "auto_cross", auto_cross)
	cfg.set_value("gq", "sound", sound)
	cfg.save(SAVE_PATH)

func best_stars(idx: int) -> int:
	return int(stars.get(str(idx), 0))

func record_result(idx: int, star_count: int) -> void:
	if star_count > best_stars(idx):
		stars[str(idx)] = star_count
		persist()

func is_unlocked(idx: int) -> bool:
	if idx <= 0:
		return true
	return best_stars(idx - 1) > 0

func finished_count() -> int:
	var n := 0
	for k in stars.keys():
		if int(stars[k]) > 0:
			n += 1
	return n

func set_auto_cross(v: bool) -> void:
	auto_cross = v
	persist()

func set_sound(v: bool) -> void:
	sound = v
	persist()
