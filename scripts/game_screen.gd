extends Control
## Game screen — Garden Queens ka asal khel.
## 10 levels + Daily Challenge, stars (hints par mabni: 0 hint = 3★,
## 1 hint = 2★, 2+ hints = 1★), Auto-cross, Undo, clash counter,
## Hint, sound toggle, resume (adhoora level wapas), petal-burst
## celebration, haptics. Coach/teacher user ke faisle par HATA
## diya gaya (Dec 2026) — board ko us ki jagah mil gayi hai.

signal back_requested
signal next_requested(idx: int)

const BoardView := preload("res://scripts/board_view.gd")

var rng := RandomNumberGenerator.new()
var level_idx: int = 0
var n: int = 5
var regions: Array = []
var solution: Array = []
var cells: Array = []
var mode: String = "queen"
var moves: int = 0
var clashes: int = 0
var seconds: float = 0.0
var started: bool = false
var solved: bool = false
var hints_used: int = 0
var undo_stack: Array = []
var daily_mode: bool = false
var daily_date: String = ""

var _title: Label
var _tag: Label
var _note: Label
var _stat_time: Label
var _stat_moves: Label
var _stat_queens: Label
var _stat_clashes: Label
var _chips: Array = []
var _board: Control
var _back_btn: Button
var _queen_btn: Button
var _mark_btn: Button
var _hint_btn: Button
var _undo_btn: Button
var _ac_btn: Button
var _sound_btn: Button
var _clear_btn: Button
var _new_btn: Button
var _win: PanelContainer
var _win_title: Label
var _win_stars: Label
var _win_text: Label
var _next_btn: Button
var _replay_btn: Button
var _levels_btn: Button
var _petals: Petals
var _font_targets: Array = []
var _note_token: int = 0
var _win_token: int = 0

func _ready() -> void:
	rng.randomize()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	vbox.add_child(top)
	_back_btn = UI.button(L.t("back_levels"), 24)
	_back_btn.pressed.connect(func() -> void: back_requested.emit())
	top.add_child(_back_btn)
	_title = UI.label("Garden Queens", 32, UI.INK, true)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(_title)
	_sound_btn = UI.button("", 24)
	_sound_btn.pressed.connect(_on_sound)
	top.add_child(_sound_btn)

	_tag = UI.label("", 19, UI.GOLD_DEEP, true)
	_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_tag)
	_note = UI.label("", 19, UI.MUTED)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.modulate.a = 0.0
	vbox.add_child(_note)

	# HUD chips (caption + bold value)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	vbox.add_child(stats)
	var caps := ["cap_time", "cap_moves", "cap_queens", "cap_clashes"]
	for i in 4:
		var chip := UI.chip(L.t(caps[i]))
		stats.add_child(chip)
		_chips.append(chip)
		var l := UI.chip_value(chip)
		match i:
			0: _stat_time = l
			1: _stat_moves = l
			2: _stat_queens = l
			3: _stat_clashes = l

	var aspect := AspectRatioContainer.new()
	aspect.ratio = 1.0
	aspect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(aspect)
	# Board emerald frame ke andar — soft shadow ke saath
	var frame := PanelContainer.new()
	var fs := UI.panel_style(UI.ACCENT_DARK, 22, UI.ACCENT_DARK)
	fs.content_margin_left = 10
	fs.content_margin_right = 10
	fs.content_margin_top = 10
	fs.content_margin_bottom = 10
	fs.shadow_size = 10
	frame.add_theme_stylebox_override("panel", fs)
	aspect.add_child(frame)
	_board = BoardView.new()
	_board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board.cell_tapped.connect(_on_tap)
	frame.add_child(_board)

	var modes := HBoxContainer.new()
	modes.add_theme_constant_override("separation", 10)
	vbox.add_child(modes)
	_queen_btn = UI.button(L.t("queen"), 26, true)
	_queen_btn.toggle_mode = true
	_queen_btn.button_pressed = true
	_queen_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_queen_btn.pressed.connect(func() -> void: _set_mode("queen"))
	modes.add_child(_queen_btn)
	_mark_btn = UI.button(L.t("cross_out"), 26)
	_mark_btn.toggle_mode = true
	_mark_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mark_btn.pressed.connect(func() -> void: _set_mode("mark"))
	modes.add_child(_mark_btn)

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
	vbox.add_child(row2)
	_hint_btn = UI.button(L.t("hint"), 24, true)
	_hint_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_btn.pressed.connect(_on_hint)
	row2.add_child(_hint_btn)
	_undo_btn = UI.button(L.t("undo"), 24)
	_undo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_undo_btn.pressed.connect(_on_undo)
	row2.add_child(_undo_btn)

	var row3 := HBoxContainer.new()
	row3.add_theme_constant_override("separation", 10)
	vbox.add_child(row3)
	_ac_btn = UI.button("", 22)
	_ac_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ac_btn.pressed.connect(_on_autocross)
	row3.add_child(_ac_btn)
	_clear_btn = UI.button(L.t("clear"), 22)
	_clear_btn.pressed.connect(_on_clear)
	row3.add_child(_clear_btn)
	_new_btn = UI.button(L.t("new_garden"), 22)
	_new_btn.pressed.connect(func() -> void: start_level(level_idx, true))
	row3.add_child(_new_btn)

	_win = PanelContainer.new()
	_win.add_theme_stylebox_override("panel", UI.panel_style(UI.PANEL, 18, UI.GOLD))
	_win.visible = false
	vbox.add_child(_win)
	var wv := VBoxContainer.new()
	wv.add_theme_constant_override("separation", 8)
	_win.add_child(wv)
	_win_title = UI.label("", 32, UI.ACCENT_DARK, true)
	_win_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wv.add_child(_win_title)
	_win_stars = UI.label("", 44, UI.GOLD)
	_win_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wv.add_child(_win_stars)
	_win_text = UI.label("", 22, UI.INK)
	_win_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wv.add_child(_win_text)
	var wrow := HBoxContainer.new()
	wrow.add_theme_constant_override("separation", 10)
	wv.add_child(wrow)
	_next_btn = UI.button(L.t("next_garden"), 24, true)
	_next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_next_btn.pressed.connect(func() -> void: next_requested.emit(level_idx + 1))
	wrow.add_child(_next_btn)
	_replay_btn = UI.button(L.t("replay"), 24)
	_replay_btn.pressed.connect(func() -> void: start_level(level_idx, true))
	wrow.add_child(_replay_btn)
	_levels_btn = UI.button(L.t("levels_btn"), 24)
	_levels_btn.pressed.connect(func() -> void: back_requested.emit())
	wrow.add_child(_levels_btn)

	# Petal celebration — sab se upar wala overlay (mouse ignore)
	_petals = Petals.new()
	add_child(_petals)

	_font_targets = [
		[_title, true], [_tag, true], [_note, false],
		[_back_btn, false], [_sound_btn, false], [_queen_btn, false],
		[_mark_btn, false], [_hint_btn, false], [_undo_btn, false],
		[_ac_btn, false], [_clear_btn, false], [_new_btn, false],
		[_win_title, true], [_win_text, false], [_next_btn, false],
		[_replay_btn, false], [_levels_btn, false],
	]
	_refresh_toggles()

func _process(delta: float) -> void:
	if started and not solved and not regions.is_empty():
		var before := int(seconds)
		seconds += delta
		if int(seconds) != before and _stat_time != null:
			_stat_time.text = _fmt_time(int(seconds))

static func _fmt_time(s: int) -> String:
	return "%d:%02d" % [s / 60, s % 60]

## Language/settings badalne ke baad main dobara dikhane par bulata hai.
func refresh() -> void:
	if _title == null:
		return
	_refresh_toggles()
	_back_btn.text = L.t("back_menu") if daily_mode else L.t("back_levels")
	_queen_btn.text = L.t("queen")
	_mark_btn.text = L.t("cross_out")
	_hint_btn.text = L.t("hint")
	_undo_btn.text = L.t("undo")
	_clear_btn.text = L.t("clear")
	_new_btn.text = L.t("new_garden")
	_next_btn.text = L.t("next_garden")
	_replay_btn.text = L.t("replay")
	_levels_btn.text = L.t("back_menu") if daily_mode else L.t("levels_btn")
	var caps := ["cap_time", "cap_moves", "cap_queens", "cap_clashes"]
	for i in _chips.size():
		(_chips[i].get_meta("caption") as Label).text = L.t(caps[i])
	if daily_mode:
		_title.text = L.t("daily_title")
	elif not regions.is_empty():
		_title.text = L.t("level_fmt") % [level_idx + 1, GardenPuzzle.level_name(level_idx)]
		_tag.text = L.t("tag_fmt") % [n, n]
	for t in _font_targets:
		UI.apply_lang_font(t[0], bool(t[1]))
	for chip in _chips:
		UI.apply_lang_font(chip.get_meta("caption"), true)
		UI.apply_lang_font(chip.get_meta("value"), true)
	if _stat_clashes != null and not regions.is_empty():
		_render()

func _refresh_toggles() -> void:
	_sound_btn.text = L.t("sound_fmt") % (L.t("on") if Save.sound else L.t("off"))
	_ac_btn.text = L.t("autocross_fmt") % (L.t("on") if Save.auto_cross else L.t("off"))
	if _board != null:
		_board.auto_cross = Save.auto_cross

func _show_note(text: String) -> void:
	_note_token += 1
	var token := _note_token
	_note.text = text
	_note.modulate.a = 1.0
	await get_tree().create_timer(4.0).timeout
	if token != _note_token:
		return
	var tw := create_tween()
	tw.tween_property(_note, "modulate:a", 0.0, 0.8)

func _set_mode(m: String) -> void:
	mode = m
	_queen_btn.button_pressed = m == "queen"
	_mark_btn.button_pressed = m == "mark"
	# Segmented look: active mode = emerald fill + crimson border
	UI.style_button(_queen_btn, m == "queen", m == "queen")
	UI.style_button(_mark_btn, m == "mark", m == "mark")
	if m == "queen":
		_mark_btn.add_theme_color_override("font_color", UI.INK)
	if m == "mark":
		_queen_btn.add_theme_color_override("font_color", UI.INK)

func _empty_cells() -> Array:
	var out: Array = []
	for r in n:
		var row: Array = []
		row.resize(n)
		row.fill(0)
		out.append(row)
	return out

func _reset_state() -> void:
	moves = 0
	clashes = 0
	seconds = 0.0
	started = false
	solved = false
	hints_used = 0
	undo_stack.clear()
	_hint_btn.disabled = false
	_undo_btn.disabled = true
	_board.flash_cell = Vector2i(-1, -1)
	_win.visible = false

func start_level(idx: int, fresh: bool = false) -> void:
	daily_mode = false
	level_idx = idx
	n = GardenPuzzle.level_size(idx)
	_win_token += 1
	_title.text = L.t("level_fmt") % [idx + 1, GardenPuzzle.level_name(idx)]
	_tag.text = L.t("tag_fmt") % [n, n]
	_back_btn.text = L.t("back_levels")
	_levels_btn.text = L.t("levels_btn")
	_win.visible = false
	_note.modulate.a = 0.0
	if not fresh:
		var res := Save.get_resume(idx)
		if not res.is_empty() and res.has("regions") and res.has("cells"):
			regions = res["regions"]
			solution = res["solution"]
			cells = res["cells"]
			_reset_state()
			moves = int(res.get("moves", 0))
			clashes = int(res.get("clashes", 0))
			seconds = float(res.get("seconds", 0))
			hints_used = int(res.get("hints", 0))
			started = moves > 0
			_show_note(L.t("resumed"))
			_refresh_toggles()
			_render()
			return
	# Ek frame ruk kar heading paint hone do (bari boards par
	# generation kabhi kabhi waqt leti hai).
	await get_tree().process_frame
	var gen := GardenPuzzle.generate(n, rng)
	regions = gen["regions"]
	solution = gen["solution"]
	cells = _empty_cells()
	_reset_state()
	_refresh_toggles()
	_render()

func start_daily(ds: String) -> void:
	daily_mode = true
	daily_date = ds
	level_idx = -1
	_win_token += 1
	_title.text = L.t("daily_title")
	_tag.text = ds
	_back_btn.text = L.t("back_menu")
	_levels_btn.text = L.t("back_menu")
	_win.visible = false
	var gen := Daily.puzzle_for_date(ds)
	regions = gen["regions"]
	solution = gen["solution"]
	n = Daily.SIZE
	cells = _empty_cells()
	_reset_state()
	_show_note(L.t("daily_intro"))
	_refresh_toggles()
	_render()

func _stars_for() -> int:
	if hints_used <= 0:
		return 3
	if hints_used == 1:
		return 2
	return 1

func _star_str(s: int) -> String:
	var out := ""
	for i in 3:
		out += "★" if i < s else "☆"
	return out

func _push_undo() -> void:
	undo_stack.append(cells.duplicate(true))
	if undo_stack.size() > 60:
		undo_stack.pop_front()
	_undo_btn.disabled = false

func _save_resume() -> void:
	if daily_mode or solved or regions.is_empty():
		return
	Save.set_resume(level_idx, {
		"regions": regions.duplicate(true),
		"solution": solution.duplicate(),
		"cells": cells.duplicate(true),
		"moves": moves,
		"clashes": clashes,
		"seconds": int(seconds),
		"hints": hints_used,
	})

func _render(flash: Vector2i = Vector2i(-1, -1)) -> void:
	_board.n = n
	_board.regions = regions
	_board.cells = cells
	_board.auto_cross = Save.auto_cross
	_board.solved = solved
	_board.flash_cell = flash
	_board.queue_redraw()
	var queens := GardenPuzzle.queen_positions(cells, n).size()
	_stat_time.text = _fmt_time(int(seconds))
	_stat_moves.text = "%d" % moves
	_stat_queens.text = "%d/%d" % [queens, n]
	_stat_clashes.text = "%d" % clashes
	_stat_clashes.add_theme_color_override("font_color", UI.DANGER if clashes > 0 else UI.INK)

func _on_tap(r: int, c: int) -> void:
	if solved or regions.is_empty():
		return
	if not started:
		started = true
	var before: Dictionary = GardenPuzzle.conflict_info(cells, regions, n)["bad"]
	_push_undo()
	var v := int(cells[r][c])
	if mode == "queen":
		cells[r][c] = 0 if v == 2 else 2
		if int(cells[r][c]) == 2:
			_snd_place()
			Audio.buzz(30)
		else:
			_snd_mark()
	else:
		cells[r][c] = 0 if v == 1 else 1
		_snd_mark()
	moves += 1
	var after: Dictionary = GardenPuzzle.conflict_info(cells, regions, n)["bad"]
	var new_clash := false
	for k in after.keys():
		if not before.has(k):
			new_clash = true
	if new_clash and mode == "queen" and int(cells[r][c]) == 2:
		clashes += 1
		_snd_clash()
		Audio.buzz(70)
	_render()
	_save_resume()
	_check_win()

func _check_win() -> void:
	if not GardenPuzzle.is_win(cells, regions, n):
		return
	solved = true
	var stars := _stars_for()
	if Save.sound:
		Sfx.win(self)
	Audio.buzz(160)
	_petals.burst()
	if daily_mode:
		var nd := Daily.updated_daily(Save.daily, daily_date)
		Save.set_daily(nd)
		_win_title.text = L.t("win_title")
		_win_text.text = L.t("daily_win") % Daily.live_streak(nd, Daily.today())
		_next_btn.visible = false
	else:
		Save.clear_resume(level_idx)
		Save.record_result(level_idx, stars)
		var last := level_idx == GardenPuzzle.level_count() - 1
		var all_done := Save.finished_count() == GardenPuzzle.level_count()
		_win_title.text = L.t("win_title_all") if (all_done and last) else L.t("win_title")
		var txt := L.t("win_level_fmt") % [level_idx + 1, _fmt_time(int(seconds)), moves]
		if clashes == 1:
			txt += L.t("win_clash_one") % clashes
		elif clashes > 1:
			txt += L.t("win_clash_many") % clashes
		else:
			txt += L.t("win_no_clash")
		txt += ". "
		if stars == 3:
			txt += L.t("win_stars3")
		elif stars == 2:
			txt += L.t("win_stars2")
		else:
			txt += L.t("win_stars1")
		if last and not all_done:
			txt += L.t("win_last")
		elif not last:
			txt += L.t("win_unlocked") % (level_idx + 2)
		_win_text.text = txt
		_next_btn.visible = not last
	_win_stars.text = ""
	_win.visible = true
	_celebrate(stars)
	_render()

## Win celebration — panel pop + stars ek ek karke bounce-in, har
## star par ek chhoti tone. Replay/next par token se cancel.
func _celebrate(stars: int) -> void:
	_win_token += 1
	var token := _win_token
	await get_tree().process_frame
	if token != _win_token or not _win.visible:
		return
	_win.pivot_offset = _win.size * 0.5
	_win.scale = Vector2(0.92, 0.92)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_win, "scale", Vector2.ONE, 0.35)
	for i in stars:
		await get_tree().create_timer(0.24).timeout
		if token != _win_token or not _win.visible:
			return
		_win_stars.text = _star_str(i + 1)
		_win_stars.pivot_offset = _win_stars.size * 0.5
		_win_stars.scale = Vector2(1.4, 1.4)
		var tw2 := create_tween()
		tw2.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw2.tween_property(_win_stars, "scale", Vector2.ONE, 0.28)
		if Save.sound:
			Sfx.star(self)

# ------------------------------------------------------------------
# Controls
# ------------------------------------------------------------------

func _on_sound() -> void:
	Save.set_sound(not Save.sound)
	_refresh_toggles()
	if Save.sound:
		_snd_mark()

func _on_autocross() -> void:
	Save.set_auto_cross(not Save.auto_cross)
	_refresh_toggles()
	if not regions.is_empty():
		_render()

func _on_clear() -> void:
	if solved or regions.is_empty():
		return
	_push_undo()
	for r in n:
		(cells[r] as Array).fill(0)
	_render()
	_save_resume()

func _on_undo() -> void:
	if undo_stack.is_empty():
		return
	cells = undo_stack.pop_back()
	_undo_btn.disabled = undo_stack.is_empty()
	if solved:
		solved = false
		_win.visible = false
	if Save.sound:
		Sfx.undo(self)
	_render()
	_save_resume()

func _on_hint() -> void:
	if solved or regions.is_empty():
		return
	if not started:
		started = true
	_push_undo()
	hints_used += 1
	var options: Array = []
	for r in n:
		var c := int(solution[r])
		if int(cells[r][c]) != 2:
			options.append(Vector2i(r, c))
	if options.is_empty():
		return
	var pick: Vector2i = options[rng.randi_range(0, options.size() - 1)]
	for rr in n:
		for cc in n:
			if int(cells[rr][cc]) == 2 and (rr == pick.x or cc == pick.y or int(regions[rr][cc]) == int(regions[pick.x][pick.y])):
				cells[rr][cc] = 0
	cells[pick.x][pick.y] = 2
	moves += 1
	_snd_place()
	Audio.buzz(30)
	_render(pick)
	_save_resume()
	_check_win()

# ------------------------------------------------------------------
# Sound (Sfx pack — synthesized, koi file nahi)
# ------------------------------------------------------------------

func _snd_place() -> void:
	if Save.sound:
		Sfx.place(self)

func _snd_mark() -> void:
	if Save.sound:
		Sfx.cross(self)

func _snd_clash() -> void:
	if Save.sound:
		Sfx.clash(self)
