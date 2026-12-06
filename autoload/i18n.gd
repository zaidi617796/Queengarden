class_name I18n
extends RefCounted

const STR := {
    "en": {
        "tagline": "One queen in every row, column & colour bed.",
        "start": "START", "diff_easy": "Easy", "diff_med": "Medium", "diff_hard": "Hard",
        "choose": "Choose Your Garden", "settings": "Settings",
        "sounds": "Sounds", "vibration": "Vibration", "cross": "Cross Marks",
        "crossnote": "Cross Marks Off = no X on the board. Turn it on and blocked squares show X.",
        "language": "Language",
        "time": "TIME", "moves": "MOVES", "queens": "QUEENS", "clashes": "CLASHES",
        "paused": "Paused", "resume": "Resume", "hint": "Hint", "undo": "Undo",
        "clear": "Clear", "restart": "Restart", "end": "End",
        "wintitle": "Garden Complete!", "next": "Next Garden", "home": "Home",
        "howtitle": "How to Play", "gotit": "Got it",
        "howbody": "Place one crown in every row.\nAnd one crown in every colour bed.\nCrowns may not touch - not even diagonally.\nStuck? A Hint places a correct crown (20 coins).",
        "locked": "Complete previous garden", "nocoins": "Not enough coins!", "hintok": "Hint placed a crown",
        "coach1": "Tap a square to place a crown - one in every row, column & colour",
        "coachclash": "Crowns can't touch - not even diagonally!",
        "daily": "Daily Challenge", "level": "Level", "garden": "Garden", "bloom": "Gardens in Bloom",
        "alldone": "All Gardens Complete!", "timeLbl": "Time", "movesLbl": "Moves", "gardensWord": "Gardens",
        "gameover": "Game Over", "again": "Play Again", "gameoverline": "Sad! Lives are over",
        "blooms": "The garden blooms!", "replay": "Replay", "levels": "Levels",
        "play": "Play", "dailyBtn": "Daily Garden", "bosswin": "Boss Garden Cleared!", "map": "Garden Map"
    },
    "ur": {
        "tagline": "ہر قطار، کالم اور رنگ کے بستر میں ایک ملکہ۔",
        "start": "شروع", "diff_easy": "آسان", "diff_med": "درمیانہ", "diff_hard": "مشکل",
        "choose": "اپنا باغ چنیں", "settings": "ترتیبات",
        "sounds": "آوازیں", "vibration": "تھرتھراہٹ", "cross": "کراس نشان",
        "crossnote": "کراس نشان بند ہو تو بورڈ پر ✕ نظر نہیں آئے گا۔ آن کرنے سے بند خانوں پر ✕ دکھے گا۔",
        "language": "زبان",
        "time": "وقت", "moves": "چالیں", "queens": "ملیکائیں", "clashes": "ٹکراؤ",
        "paused": "رکا ہوا", "resume": "جاری رکھیں", "hint": "اشارہ", "undo": "واپس",
        "clear": "صاف کریں", "restart": "دوبارہ شروع", "end": "ختم",
        "wintitle": "باغ مکمل!", "next": "اگلا باغ", "home": "ہوم",
        "howtitle": "کھیلنے کا طریقہ", "gotit": "سمجھ گیا",
        "howbody": "ہر قطار میں ایک ملکہ رکھیں۔\nہر رنگ کے بستر میں بھی ایک ہی ملکہ۔\nملیکائیں آپس میں چھو نہیں سکتیں — ترچھی بھی نہیں۔\nپھنس گئے؟ اشارہ درست ملکہ رکھ دیتا ہے (20 سکے)۔",
        "locked": "پہلے والا باغ مکمل کریں", "nocoins": "سکے کم ہیں!", "hintok": "اشارے نے ایک ملکہ رکھ دی",
        "coach1": "کسی خانے پر ٹیپ کر کے ملکہ رکھیں — ہر قطار، کالم اور رنگ میں صرف ایک",
        "coachclash": "ملیکائیں چھو نہیں سکتیں — ترچھی بھی نہیں!",
        "daily": "روزانہ چیلنج", "level": "لیول", "garden": "باغ", "bloom": "کھلے ہوئے باغ",
        "alldone": "سارے باغ مکمل!", "timeLbl": "وقت", "movesLbl": "چالیں", "gardensWord": "باغ",
        "gameover": "کھیل ختم", "again": "دوبارہ کھیلیں", "gameoverline": "Sad! Lives are over",
        "blooms": "باغ کھل گیا!", "replay": "دوبارہ کھیلیں", "levels": "لیولز",
        "play": "کھیلیں", "dailyBtn": "روزانہ باغ", "bosswin": "باس باغ مکمل!", "map": "باغ کا نقشہ"
    }
}

const NAMES := {
    "easy": ["Seedling Bed","Sprout Row","Petal Path","Daisy Corner","Tulip Bed","Clover Patch","Sunny Nook","Fern Corner","Daisy Row","Rose Bed","Herb Garden","Poppy Patch","Lily Corner","Mint Walk","Violet Bed","Daisy Hill","Pea Patch","Bloom Corner","Sweet Pea Row","First Garden"],
    "med": ["Rose Corner","Tulip Terrace","Ivy Wall","Sunflower Field","Lavender Walk","Marigold Maze","Willow Bend","Orchid Row","Jasmine Wall","Poppy Field","Dahlia Corner","Foxglove Path","Hydrangea Hill","Magnolia Walk","Peony Terrace","Azalea Maze","Camellia Row","Gardenia Gate","Blossom Walk","Royal Rose Garden"],
    "hard": ["Orchard Maze","The Royal Garden","Thorn Maze","Night Garden","Velvet Lawn","Empress Walk","Crown Terrace","Regal Maze","Sovereign Row","Golden Court","Majestic Maze","Imperial Garden","Crown Jewel","Throne Garden","Palace Walk","Diamond Maze","Royal Court","Empress Maze","Grand Garden","The Queen's Garden"]
}

const NAMES_UR := {
    "easy": ["بیج بستر","انکر قطار","پنکھڑی راستہ","گل بہار کونا","ٹیولپ بستر","سہ پتی قطعہ","دھوپ کونا","فرن کونا","گل بہار قطار","گلاب بستر","جڑی بوٹی باغ","پوست قطعہ","کنول کونا","پودینہ واک","بنفشی بستر","گل بہار پہاڑی","مٹر قطعہ","کھلتا کونا","میٹھا مٹر قطار","پہلا باغ"],
    "med": ["گلاب کونا","ٹیولپ چھت","بیل دیوار","سورج مکھی کھیت","لیونڈر واک","گیندا بھول بھلیاں","بید موڑ","آرکڈ قطار","چمیلی دیوار","پوست کھیت","ڈیلیا کونا","فاکس گلو راستہ","ہائیڈرینجیا پہاڑی","میگنولیا واک","پیونی چھت","ازیلیا بھول بھلیاں","کیمیلیا قطار","گارڈینیا دروازہ","پھول واک","شاہی گلاب باغ"],
    "hard": ["باغ بھول بھلیاں","شاہی باغ","کانٹا بھول بھلیاں","رات کا باغ","مخمل لان","ملکہ واک","تاج چھت","شاہانہ بھول بھلیاں","حکمران قطار","سنہرا دربار","عظیم بھول بھلیاں","شاہنشاہی باغ","تاج کا نگینہ","تخت باغ","محل واک","ہیرا بھول بھلیاں","شاہی دربار","ملکہ بھول بھلیاں","عظیم باغ","ملکہ کا باغ"]
}

const SIZES := {"easy": "5x5", "med": "7x7", "hard": "9x9"}
const GRID_N := {"easy": 5, "med": 7, "hard": 9}

static func txt(lang: String, key: String) -> String:
    var table: Dictionary = STR.get(lang, STR["en"])
    return str(table.get(key, STR["en"].get(key, key)))

static func lvl_name(lang: String, diff: String, idx: int) -> String:
    var src: Dictionary = NAMES_UR if lang == "ur" else NAMES
    var arr: Array = src[diff]
    return str(arr[idx])
