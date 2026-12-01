class_name L
extends RefCounted
## Garden Queens strings — English (default) + Urdu (Urdu script).
## Settings me language toggle; Save.language persist hota hai.
## Level ke naam proper names hain — dono languages me English hi
## rehte hain. Coach/teacher strings jaan boojh kar NAHI hain
## (user ka faisla, Dec 2026: coach/teacher khatam).

const STR: Dictionary = {
	"en": {
		"tagline": "One queen in every row, column and colour bed — and no two queens may touch.",
		"play": "Play",
		"daily": "Daily Challenge",
		"howto": "How to Play",
		"settings": "Settings",
		"streak_fmt": "Streak: %d day(s)",
		"daily_done": "Today's challenge is done",
		"daily_today": "Today's garden is waiting",
		"music": "Music",
		"sounds": "Sounds",
		"vibration": "Vibration",
		"language": "Language",
		"on": "On",
		"off": "Off",
		"back": "Back",
		"howto_title": "How to Play",
		"rule_row": "Only one queen in every row.",
		"rule_col": "Only one queen in every column.",
		"rule_bed": "Only one queen in every colour bed.",
		"rule_touch": "No two queens may touch — not side by side, not even at the corners.",
		"howto_note": "Cross out the squares each queen blocks, then look for the row, column or bed with only one square left.",
		"levels_back": "‹ Menu",
		"how_line": "New to it? Open “How to Play” in the menu — three rules, ten seconds.",
		"garden_fmt": "%d × %d garden",
		"locked": "Locked — finish the one before.",
		"tap_play": "Tap to play ›",
		"open_unfinished": "Open — not finished yet",
		"foot_all": "All 10 gardens finished — the whole path is in bloom. Replay any level for a fresh garden.",
		"foot_some": "%d of 10 gardens in bloom.",
		"foot_legend": "★★★ no hints · ★★ one hint · ★ two or more hints",
		"back_levels": "‹ Levels",
		"back_menu": "‹ Menu",
		"level_fmt": "Level %d · %s",
		"tag_fmt": "%d × %d GARDEN",
		"sound_fmt": "Sound: %s",
		"autocross_fmt": "Auto-cross: %s",
		"queen": "Queen",
		"cross_out": "Cross out",
		"hint": "Hint",
		"undo": "Undo",
		"clear": "Clear",
		"new_garden": "New garden",
		"cap_time": "TIME",
		"cap_moves": "MOVES",
		"cap_queens": "QUEENS",
		"cap_clashes": "CLASHES",
		"next_garden": "Next garden ›",
		"replay": "Replay",
		"levels_btn": "Levels",
		"win_title": "The garden blooms!",
		"win_title_all": "The whole garden path blooms!",
		"win_level_fmt": "Level %d solved in %s with %d moves",
		"win_clash_one": " and %d clash",
		"win_clash_many": " and %d clashes",
		"win_no_clash": ", no clashes",
		"win_stars3": "All three stars — solved with no hints at all.",
		"win_stars2": "Two stars — one hint helped.",
		"win_stars1": "One star — hints helped this time. Replay hint-free for three.",
		"win_last": " That was the last garden on the path — replay any level for a fresh one.",
		"win_unlocked": " Level %d is open now.",
		"resumed": "Your saved garden is back where you left it.",
		"daily_title": "Daily Challenge",
		"daily_intro": "Today's garden — the same fresh puzzle for everyone, all day.",
		"daily_win": "Daily challenge complete! Streak: %d day(s). Come back tomorrow for a new garden.",
	},
	"ur": {
		"tagline": "ہر قطار، کالم اور رنگین بستر میں ایک ملکہ — اور کوئی دو ملکہ ایک دوسرے کو چھو نہیں سکتیں۔",
		"play": "کھیلیں",
		"daily": "روزانہ چیلنج",
		"howto": "کھیلنے کا طریقہ",
		"settings": "ترتیبات",
		"streak_fmt": "سلسلہ: %d دن",
		"daily_done": "آج کا چیلنج مکمل ہو گیا",
		"daily_today": "آج کا باغ آپ کا منتظر ہے",
		"music": "موسیقی",
		"sounds": "آوازیں",
		"vibration": "تھرتھراہٹ",
		"language": "زبان",
		"on": "چالو",
		"off": "بند",
		"back": "واپس",
		"howto_title": "کھیلنے کا طریقہ",
		"rule_row": "ہر قطار میں صرف ایک ملکہ۔",
		"rule_col": "ہر کالم میں صرف ایک ملکہ۔",
		"rule_bed": "ہر رنگین بستر میں صرف ایک ملکہ۔",
		"rule_touch": "کوئی دو ملکہ ایک دوسرے کو چھو نہیں سکتیں — ساتھ ساتھ بھی نہیں، کونوں سے بھی نہیں۔",
		"howto_note": "جو خانے ہر ملکہ بند کرتی ہے وہ کراس کر دیں، پھر وہ قطار، کالم یا بستر ڈھونڈیں جس میں صرف ایک خانہ بچا ہو۔",
		"levels_back": "‹ مینیو",
		"how_line": "نئے ہیں؟ مینیو میں «کھیلنے کا طریقہ» کھولیں — تین اصول، دس سیکنڈ۔",
		"garden_fmt": "%d × %d باغ",
		"locked": "بند ہے — پہلے والا مکمل کریں۔",
		"tap_play": "کھیلنے کے لیے چھوئیں ›",
		"open_unfinished": "کھلا ہے — ابھی مکمل نہیں",
		"foot_all": "دس کے دس باغ مکمل — پورا راستہ کھل چکا۔ تازہ باغ کے لیے کوئی بھی لیول دوبارہ کھیلیں۔",
		"foot_some": "10 میں سے %d باغ کھل چکے۔",
		"foot_legend": "★★★ بغیر اشارے کے · ★★ ایک اشارے کے ساتھ · ★ دو یا زیادہ اشاروں کے ساتھ",
		"back_levels": "‹ مراحل",
		"back_menu": "‹ مینیو",
		"level_fmt": "لیول %d · %s",
		"tag_fmt": "%d × %d باغ",
		"sound_fmt": "آواز: %s",
		"autocross_fmt": "خودکار کراس: %s",
		"queen": "ملکہ",
		"cross_out": "کراس کریں",
		"hint": "اشارہ",
		"undo": "واپس لیں",
		"clear": "صاف کریں",
		"new_garden": "نیا باغ",
		"cap_time": "وقت",
		"cap_moves": "چالیں",
		"cap_queens": "ملکائیں",
		"cap_clashes": "ٹکراؤ",
		"next_garden": "اگلا باغ ›",
		"replay": "دوبارہ کھیلیں",
		"levels_btn": "مراحل",
		"win_title": "باغ کھل اٹھا!",
		"win_title_all": "پورا باغی راستہ کھل اٹھا!",
		"win_level_fmt": "لیول %d، %s میں، %d چالوں کے ساتھ حل ہوا",
		"win_clash_one": " اور %d ٹکراؤ کے ساتھ",
		"win_clash_many": " اور %d ٹکراؤ کے ساتھ",
		"win_no_clash": "، بغیر کسی ٹکراؤ کے",
		"win_stars3": "تینوں ستارے — مکمل طور پر بغیر اشارے کے حل کیا۔",
		"win_stars2": "دو ستارے — ایک اشارے نے مدد کی۔",
		"win_stars1": "ایک ستارہ — اشاروں نے مدد کی۔ تین ستاروں کے لیے بغیر اشارے کے دوبارہ کھیلیں۔",
		"win_last": " یہ راستے کا آخری باغ تھا — تازہ باغ کے لیے کوئی بھی لیول دوبارہ کھیلیں۔",
		"win_unlocked": " لیول %d اب کھل گیا ہے۔",
		"resumed": "آپ کا محفوظ شدہ باغ واپس آ گیا ہے۔",
		"daily_title": "روزانہ چیلنج",
		"daily_intro": "آج کا باغ — سارا دن سب کے لیے یہی ایک تازہ پہیلی۔",
		"daily_win": "آج کا چیلنج مکمل! سلسلہ: %d دن۔ کل ایک نئے باغ کے لیے واپس آئیں۔",
	},
}

static var _save: Node = null

static func cur() -> String:
	# Autoload "Save" ko identifier se nahi, scene tree se lo —
	# -s wale headless scripts me autoload identifiers compile
	# nahi hote (strings.gd wahan bhi load hota hai).
	if _save == null or not is_instance_valid(_save):
		var tree := Engine.get_main_loop() as SceneTree
		if tree != null and tree.root != null and tree.root.has_node("Save"):
			_save = tree.root.get_node("Save")
	if _save != null:
		return String(_save.get("language"))
	return "en"

static func lookup(lang: String, key: String) -> String:
	var d: Dictionary = STR.get(lang, STR["en"])
	if d.has(key):
		return String(d[key])
	var en: Dictionary = STR["en"]
	if en.has(key):
		return String(en[key])
	return key

static func t(key: String) -> String:
	return lookup(cur(), key)
