extends Node

signal settings_changed
signal progress_changed
signal navigate(screen_id, payload)

const SAVE_PATH := "user://garden_queens_v2_save.json"
const DIFFS := ["easy", "med", "hard"]

const PALETTES := {
    "easy": {"bg": "CDEBC0", "ink": "17352A", "sub": "5F7A63", "surface": "F8FCF4", "start1": "2FBF71", "start2": "1E9E57", "startink": "FFFFFF", "frame": "0E5A41", "accdark": "0B4A38", "edge": "146C43"},
    "med": {"bg": "FFE9A8", "ink": "4A3200", "sub": "8A6D1F", "surface": "FFFBEB", "start1": "FFC53D", "start2": "F59E0B", "startink": "4A3200", "frame": "8A5A12", "accdark": "8A5A12", "edge": "B25F0E"},
    "hard": {"bg": "F8C3BC", "ink": "4A0E0E", "sub": "8C4A42", "surface": "FFF6F3", "start1": "FF5A3C", "start2": "D92B1F", "startink": "FFFFFF", "frame": "7E2015", "accdark": "8C2418", "edge": "A11F14"},
    "boss": {"bg": "FFF6D8", "ink": "5A4300", "sub": "9A7B24", "surface": "FFFBEB", "start1": "FFC53D", "start2": "E8A90C", "startink": "4A3200", "frame": "C79A1B", "accdark": "8A6D1F", "edge": "B25F0E"}
}

const REGION_COLORS := ["F5C93F", "F78FB0", "93D95F", "5FCDBD", "82B4F5", "B388EB", "FFB26B", "F28B82", "D4E157", "C7A17A"]

var coins := 1000
var diff := "easy"
var stars := {"easy": {}, "med": {}, "hard": {}}
var settings := {"sound": true, "vibration": true, "cross": false, "lang": "en"}
var daily := {"done": "", "last": "", "streak": 0}
var seen := false
var seen_clash := false

var puzzles := {}
var levels90: Array = []
var level_stars := {}
var font_main: Font
var font_bold: Font
var font_xbold: Font
var players := {}

func _ready() -> void:
    _build_fonts()
    _build_audio()
    _load_puzzles()
    load_game()

func _build_fonts() -> void:
    var nunito := load("res://fonts/Nunito.ttf") as FontFile
    var nastaliq := load("res://fonts/Nastaliq.ttf") as FontFile
    if nunito and nastaliq:
        nunito.fallbacks = [nastaliq]
    var fv := FontVariation.new()
    fv.base_font = nunito
    fv.variation_opentype = {"wght": 700.0}
    font_main = fv
    var fvb := FontVariation.new()
    fvb.base_font = nunito
    fvb.variation_opentype = {"wght": 900.0}
    font_bold = fvb
    var fvx := FontVariation.new()
    fvx.base_font = nunito
    fvx.variation_opentype = {"wght": 900.0}
    fvx.variation_embolden = 0.9
    font_xbold = fvx

func _build_audio() -> void:
    for name in ["pop", "error", "win", "click"]:
        var p := AudioStreamPlayer.new()
        p.stream = load("res://sounds/" + name + ".wav")
        add_child(p)
        players[name] = p

func play(name: String) -> void:
    if not bool(settings["sound"]):
        return
    var p: AudioStreamPlayer = players.get(name)
    if p:
        p.play()

func vibrate(ms: int) -> void:
    if not bool(settings["vibration"]):
        return
    Input.vibrate_handheld(ms)

func _load_puzzles() -> void:
    var f := FileAccess.open("res://data/puzzles.json", FileAccess.READ)
    if f:
        var parsed = JSON.parse_string(f.get_as_text())
        if parsed is Dictionary:
            puzzles = parsed
    var f2 := FileAccess.open("res://data/levels90.json", FileAccess.READ)
    if f2:
        var p2 = JSON.parse_string(f2.get_as_text())
        if p2 is Array:
            levels90 = p2

func level_info(n: int) -> Dictionary:
    if n < 1 or n > levels90.size():
        return {}
    return levels90[n - 1]

func level_name(n: int) -> String:
    var info := level_info(n)
    if info.is_empty():
        return ""
    return str(info.get("name_ur" if str(settings["lang"]) == "ur" else "name", ""))

func t(key: String) -> String:
    return I18n.txt(str(settings["lang"]), key)

func lvl_name(d: String, idx: int) -> String:
    return I18n.lvl_name(str(settings["lang"]), d, idx)

func palette(d: String = "") -> Dictionary:
    var out := {}
    var key := d
    if key == "":
        var info := level_info(current_level())
        key = str(info.get("kind", "easy")) if not info.is_empty() else "easy"
    var src: Dictionary = PALETTES[key]
    for k in src.keys():
        out[k] = Color.html(str(src[k]))
    return out

func flat(color: Color, radius: int = 16) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = color
    s.set_corner_radius_all(radius)
    s.shadow_size = 0
    s.border_width_bottom = 0
    s.border_width_top = 0
    s.border_width_left = 0
    s.border_width_right = 0
    return s

func make_label(text: String, size: int, color: Color, bold: bool = false) -> Label:
    var l := Label.new()
    l.text = text
    l.add_theme_font_override("font", font_bold if bold else font_main)
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    return l

func style_button(b: Button, bg: Color, fg: Color, size: int, radius: int, bold: bool = true) -> void:
    b.add_theme_stylebox_override("normal", flat(bg, radius))
    b.add_theme_stylebox_override("hover", flat(bg, radius))
    b.add_theme_stylebox_override("pressed", flat(bg.darkened(0.08), radius))
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    b.add_theme_font_override("font", font_bold if bold else font_main)
    b.add_theme_font_size_override("font_size", size)
    b.add_theme_color_override("font_color", fg)
    b.add_theme_color_override("font_hover_color", fg)
    b.add_theme_color_override("font_pressed_color", fg)

func go(screen_id: String, payload: Dictionary = {}) -> void:
    emit_signal("navigate", screen_id, payload)

func current_level() -> int:
    for i in range(1, 91):
        if int(level_stars.get(i, 0)) == 0:
            return i
    return 90

func completed_count() -> int:
    var c := 0
    for k in level_stars.keys():
        if int(level_stars[k]) > 0:
            c += 1
    return c

func total_stars() -> int:
    var c := 0
    for k in level_stars.keys():
        c += int(level_stars[k])
    return c

func today_str() -> String:
    var d := Time.get_date_dict_from_system()
    return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]

func daily_index() -> int:
    var now := Time.get_date_dict_from_system()
    var jan1 := Time.get_unix_time_from_datetime_dict({"year": int(now["year"]), "month": 1, "day": 1, "hour": 12, "minute": 0, "second": 0})
    var today_unix := Time.get_unix_time_from_datetime_dict({"year": int(now["year"]), "month": int(now["month"]), "day": int(now["day"]), "hour": 12, "minute": 0, "second": 0})
    var doy := int((today_unix - jan1) / 86400.0)
    var pool: Array = puzzles.get("daily", [])
    if pool.is_empty():
        return 0
    return doy % pool.size()

func save_game() -> void:
    var data := {
        "coins": coins, "levels": level_stars, "settings": settings, "cross_v3": true, "sys90": true, "coins1000_v1": true,
        "daily": daily, "seen": seen, "seen_clash": seen_clash
    }
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(data))

func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if not f:
        return
    var parsed = JSON.parse_string(f.get_as_text())
    if not (parsed is Dictionary):
        return
    coins = int(parsed.get("coins", 1000))
    if not bool(parsed.get("coins1000_v1", false)) and coins == 250:
        coins = 1000
    diff = str(parsed.get("diff", "easy"))
    var st: Dictionary = parsed.get("stars", {})
    for d in DIFFS:
        var sd: Dictionary = st.get(d, {})
        var conv := {}
        for k in sd.keys():
            conv[int(k)] = int(sd[k])
        stars[d] = conv
    var se: Dictionary = parsed.get("settings", {})
    for k in settings.keys():
        if se.has(k):
            settings[k] = se[k]
    settings.erase("music")
    var cross_reset := not bool(parsed.get("cross_v3", false))
    if cross_reset:
        settings["cross"] = false
    var lv: Dictionary = parsed.get("levels", {})
    var conv2 := {}
    for k in lv.keys():
        conv2[int(k)] = int(lv[k])
    level_stars = conv2
    var da: Dictionary = parsed.get("daily", {})
    for k in daily.keys():
        if da.has(k):
            daily[k] = da[k]
    seen = bool(parsed.get("seen", false))
    seen_clash = bool(parsed.get("seen_clash", false))
    if cross_reset:
        save_game()
