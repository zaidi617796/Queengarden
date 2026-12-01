extends Node
## Autoload "Save" — har level ke best stars, auto-cross aur sound
## setting, ConfigFile me persist (web version session-only thi,
## app me progress hamesha save rehta hai).
## v1.2 additions (NAYE keys — purane keys bilkul nahi badle):
## music, vibration, language, resume (adhoora level), daily (streak).

const SAVE_PATH := "user://garden_queens.cfg"

var stars: Dictionary = {} # level idx (String) -> best stars (int)
var auto_cross: bool = true
var sound: bool = true
var music: bool = true
var vibration: bool = true
var language: String = "en" # "en" | "ur"
var resume: Dictionary = {} # level idx (String) -> in-progress state
var daily: Dictionary = {"streak": 0, "last_done": "", "history": {}}

func _ready() -> void:
	load_data()

func load_data() -> void:
	stars = {}
	auto_cross = true
	sound = true
	music = true
	vibration = true
	language = "en"
	resume = {}
	daily = {"streak": 0, "last_done": "", "history": {}}
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		var stored = cfg.get_value("gq", "stars", {})
		if stored is Dictionary:
			stars = stored
		auto_cross = bool(cfg.get_value("gq", "auto_cross", true))
		sound = bool(cfg.get_value("gq", "sound", true))
		music = bool(cfg.get_value("gq", "music", true))
		vibration = bool(cfg.get_value("gq", "vibration", true))
		language = String(cfg.get_value("gq", "language", "en"))
		if language != "ur":
			language = "en"
		var res = cfg.get_value("gq", "resume", {})
		if res is Dictionary:
			resume = res
		var dy = cfg.get_value("gq", "daily", {})
		if dy is Dictionary and (dy as Dictionary).has("history"):
			daily = dy

func persist() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("gq", "stars", stars)
	cfg.set_value("gq", "auto_cross", auto_cross)
	cfg.set_value("gq", "sound", sound)
	cfg.set_value("gq", "music", music)
	cfg.set_value("gq", "vibration", vibration)
	cfg.set_value("gq", "language", language)
	cfg.set_value("gq", "resume", resume)
	cfg.set_value("gq", "daily", daily)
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

func set_music(v: bool) -> void:
	music = v
	persist()

func set_vibration(v: bool) -> void:
	vibration = v
	persist()

func set_language(v: String) -> void:
	language = "ur" if v == "ur" else "en"
	persist()

# --- Resume (adhoora level) -----------------------------------------

func set_resume(idx: int, state: Dictionary) -> void:
	resume[str(idx)] = state
	persist()

func get_resume(idx: int) -> Dictionary:
	var v = resume.get(str(idx), null)
	if v is Dictionary:
		return (v as Dictionary).duplicate(true)
	return {}

func clear_resume(idx: int) -> void:
	if resume.has(str(idx)):
		resume.erase(str(idx))
		persist()

# --- Daily challenge --------------------------------------------------

func set_daily(d: Dictionary) -> void:
	daily = d
	persist()
