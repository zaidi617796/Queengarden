extends Control
## Game screen — Garden Queens ka asal khel.
## Web version ke saare features: 10 levels, stars, Auto-cross,
## Undo, clash counter + plain-words reasons, Teach-me-a-move
## (step-by-step deduction), Hint, sound toggle, gold crowns.

signal back_requested
signal next_requested(idx: int)

const BoardView := preload("res://scripts/board_view.gd")
const Tone := preload("res://scripts/tone.gd")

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
var teaching: bool = false
var used_hint: bool = false
var used_teach: bool = false
var undo_stack: Array = []
var _teach_token: int = 0

var _title: Label
var _tag: Label
var _coach: Label
var _progress: Label
var _stat_time: Label
var _stat_moves: Label
var _stat_queens: Label
var _stat_clashes: Label
var _board: Control
var _queen_btn: Button
var _mark_btn: Button
var _teach_btn: Button
var _hint_btn: Button
var _undo_btn: Button
var _ac_btn: Button
var _sound_btn: Button
var _win: PanelContainer
var _win_title: Label
var _win_stars: Label
var _win_text: Label
var _next_btn: Button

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
	var back := UI.button("‹ Levels", 24)
	back.pressed.connect(func() -> void: back_requested.emit())
	top.add_child(back)
	_title = UI.label("Garden Queens", 32, UI.INK, true)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(_title)
	_sound_btn = UI.button("Sound: On", 24)
	_sound_btn.pressed.connect(_on_sound)
	top.add_child(_sound_btn)

	_tag = UI.label("", 20, UI.MUTED)
	_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_tag)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	vbox.add_child(stats)
	for i in 4:
		var l := UI.label("", 22, UI.INK)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats.add_child(l)
		match i:
			0: _stat_time = l
			1: _stat_moves = l
			2: _stat_queens = l
			3: _stat_clashes = l

	_coach = UI.label("", 23, UI.INK)
	_coach.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_coach.custom_minimum_size = Vector2(0, 84)
	vbox.add_child(_coach)
	_progress = UI.label("", 22, UI.MUTED)
	_progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_progress)

	var aspect := AspectRatioContainer.new()
	aspect.ratio = 1.0
	aspect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(aspect)
	_board = BoardView.new()
	_board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board.cell_tapped.connect(_on_tap)
	aspect.add_child(_board)

	var modes := HBoxContainer.new()
	modes.add_theme_constant_override("separation", 10)
	vbox.add_child(modes)
	_queen_btn = UI.button("Queen", 26, true)
	_queen_btn.toggle_mode = true
	_queen_btn.button_pressed = true
	_queen_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_queen_btn.pressed.connect(func() -> void: _set_mode("queen"))
	modes.add_child(_queen_btn)
	_mark_btn = UI.button("Cross out", 26)
	_mark_btn.toggle_mode = true
	_mark_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mark_btn.pressed.connect(func() -> void: _set_mode("mark"))
	modes.add_child(_mark_btn)

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
	vbox.add_child(row2)
	_teach_btn = UI.button("Teach me a move", 24, true)
	_teach_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_teach_btn.pressed.connect(_on_teach)
	row2.add_child(_teach_btn)
	_hint_btn = UI.button("Hint", 24)
	_hint_btn.pressed.connect(_on_hint)
	row2.add_child(_hint_btn)
	_undo_btn = UI.button("Undo", 24)
	_undo_btn.pressed.connect(_on_undo)
	row2.add_child(_undo_btn)

	var row3 := HBoxContainer.new()
	row3.add_theme_constant_override("separation", 10)
	vbox.add_child(row3)
	_ac_btn = UI.button("Auto-cross: On", 22)
	_ac_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ac_btn.pressed.connect(_on_autocross)
	row3.add_child(_ac_btn)
	var clear_btn := UI.button("Clear", 22)
	clear_btn.pressed.connect(_on_clear)
	row3.add_child(clear_btn)
	var new_btn := UI.button("New garden", 22)
	new_btn.pressed.connect(func() -> void: start_level(level_idx))
	row3.add_child(new_btn)

	_win = PanelContainer.new()
	_win.add_theme_stylebox_override("panel", UI.panel_style(UI.PANEL, 18, UI.LINE))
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
	_next_btn = UI.button("Next garden ›", 24, true)
	_next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_next_btn.pressed.connect(func() -> void: next_requested.emit(level_idx + 1))
	wrow.add_child(_next_btn)
	var replay := UI.button("Replay", 24)
	replay.pressed.connect(func() -> void: start_level(level_idx))
	wrow.add_child(replay)

	_refresh_toggles()

func _process(delta: float) -> void:
	if started and not solved and not regions.is_empty():
		var before := int(seconds)
		seconds += delta
		if int(seconds) != before and _stat_time != null:
			_stat_time.text = "Time " + _fmt_time(int(seconds))

static func _fmt_time(s: int) -> String:
	return "%d:%02d" % [s / 60, s % 60]

func _refresh_toggles() -> void:
	_sound_btn.text = "Sound: On" if Save.sound else "Sound: Off"
	_ac_btn.text = "Auto-cross: On" if Save.auto_cross else "Auto-cross: Off"
	if _board != null:
		_board.auto_cross = Save.auto_cross

func _set_mode(m: String) -> void:
	mode = m
	_queen_btn.button_pressed = m == "queen"
	_mark_btn.button_pressed = m == "mark"

func start_level(idx: int) -> void:
	level_idx = idx
	n = GardenPuzzle.level_size(idx)
	_teach_token += 1
	_title.text = "Level %d · %s" % [idx + 1, GardenPuzzle.level_name(idx)]
	_tag.text = "%d × %d GARDEN" % [n, n]
	_coach.text = "Growing your garden…"
	_win.visible = false
	# Ek frame ruk kar heading paint hone do (bari boards par
	# generation kabhi kabhi waqt leti hai — web bhi yahi karti thi).
	await get_tree().process_frame
	var gen := GardenPuzzle.generate(n, rng)
	regions = gen["regions"]
	solution = gen["solution"]
	cells = []
	for r in n:
		var row: Array = []
		row.resize(n)
		row.fill(0)
		cells.append(row)
	moves = 0
	clashes = 0
	seconds = 0.0
	started = false
	solved = false
	teaching = false
	used_hint = false
	used_teach = false
	undo_stack.clear()
	_teach_btn.disabled = false
	_hint_btn.disabled = false
	_undo_btn.disabled = true
	_board.flash_cell = Vector2i(-1, -1)
	_coach.text = "Level %d — %s. Tap Teach me a move and watch how the first queen is found — or start tapping squares yourself." % [idx + 1, GardenPuzzle.level_name(idx)]
	_render()

func _stars_for() -> int:
	if used_teach:
		return 1
	if used_hint:
		return 2
	return 3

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

func _render(flash: Vector2i = Vector2i(-1, -1)) -> void:
	_board.n = n
	_board.regions = regions
	_board.cells = cells
	_board.auto_cross = Save.auto_cross
	_board.solved = solved
	_board.flash_cell = flash
	_board.queue_redraw()
	var info := GardenPuzzle.conflict_info(cells, regions, n)
	var bad: Dictionary = info["bad"]
	var queens := GardenPuzzle.queen_positions(cells, n).size()
	_stat_time.text = "Time " + _fmt_time(int(seconds))
	_stat_moves.text = "Moves %d" % moves
	_stat_queens.text = "Queens %d/%d" % [queens, n]
	_stat_clashes.text = "Clashes %d" % clashes
	if solved:
		_progress.text = "Solved in %s with %d moves." % [_fmt_time(int(seconds)), moves]
	elif not bad.is_empty():
		_progress.text = "Two queens are breaking a rule — the red crowns show where."
		if not teaching:
			_coach.text = String(info["reason"]) + " Move one of the red queens."
	elif queens == 0:
		_progress.text = "Tap a square to place a queen."
	else:
		_progress.text = "%d of %d queens placed, no clashes yet." % [queens, n]
		if not teaching:
			if queens == n - 1:
				_coach.text = "One queen to go. Look for the row, column or bed that has only one square left."
			else:
				_coach.text = "No clashes — good. " + ("The faded ✕ squares are blocked by your queens. Look for a bed with one open square left." if Save.auto_cross else "Now cross out what your queens block, and look for a bed with one square left.") + " Or tap Teach me a move."

func _on_tap(r: int, c: int) -> void:
	if solved or teaching or regions.is_empty():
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
	_render()
	_check_win()

func _check_win() -> void:
	if not GardenPuzzle.is_win(cells, regions, n):
		return
	solved = true
	var stars := _stars_for()
	Save.record_result(level_idx, stars)
	var last := level_idx == GardenPuzzle.level_count() - 1
	var all_done := Save.finished_count() == GardenPuzzle.level_count()
	_win_title.text = "The whole garden path blooms!" if (all_done and last) else "The garden blooms!"
	_win_stars.text = _star_str(stars)
	_win_text.text = "Level %d solved in %s with %d moves%s. %s%s" % [
		level_idx + 1, _fmt_time(int(seconds)), moves,
		(" and %d clash%s" % [clashes, "" if clashes == 1 else "es"]) if clashes > 0 else ", no clashes",
		"All three stars — solved entirely on your own." if stars == 3 else ("Two stars — a hint helped." if stars == 2 else "One star — the teacher helped. Replay it solo for three."),
		(" That was the last garden on the path — replay any level for a fresh one." if last and not all_done else ("" if last else " Level %d is open now." % (level_idx + 2))),
	]
	_next_btn.visible = not last
	_coach.text = "You did it — every row, column and bed has exactly one queen, and none of them touch."
	_win.visible = true
	_snd_win()
	_render()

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
	_coach.text = "Auto-cross on — squares your queens block fade to ✕ by themselves, so you only think about where queens go." if Save.auto_cross else "Auto-cross off — the full workout: you cross out blocked squares yourself with the Cross out mode."
	if not regions.is_empty():
		_render()

func _on_clear() -> void:
	if solved or teaching or regions.is_empty():
		return
	_push_undo()
	for r in n:
		(cells[r] as Array).fill(0)
	_coach.text = "Board cleared. The garden itself is the same — only your queens and marks are gone."
	_render()

func _on_undo() -> void:
	if teaching or undo_stack.is_empty():
		return
	cells = undo_stack.pop_back()
	_undo_btn.disabled = undo_stack.is_empty()
	if solved:
		solved = false
		_win.visible = false
	_coach.text = "Undone — back one step."
	_render()

func _on_hint() -> void:
	if solved or teaching or regions.is_empty():
		return
	if not started:
		started = true
	_push_undo()
	used_hint = true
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
	_coach.text = "Hint used — that queen is placed for you, and any queen in her way was lifted. Teach me a move shows the thinking instead, but costs a star too."
	_render(pick)
	_check_win()

# ------------------------------------------------------------------
# Teach me a move — asal deduction, step by step (web port)
# ------------------------------------------------------------------

func _on_teach() -> void:
	if solved or teaching or regions.is_empty():
		return
	if not (GardenPuzzle.conflict_info(cells, regions, n)["bad"] as Dictionary).is_empty():
		_coach.text = "First fix the clash — the red queens are breaking a rule. Move one of them, then I can teach."
		return
	_push_undo()
	used_teach = true
	var token := _teach_token
	# Player ka ✕ agar kisi zaroori square par ho to hata do.
	var tidied := false
	for r in n:
		for c in n:
			if int(cells[r][c]) == 1 and int(solution[r]) == c:
				cells[r][c] = 0
				tidied = true
	if tidied:
		_render()
	# Galat queen puzzle ko impossible bana de to use uthao.
	var guard := 0
	while guard < n:
		guard += 1
		var chk := GardenPuzzle.solve_fixed(regions, n, 1, GardenPuzzle.fixed_from_queens(cells, n))
		if int(chk["count"]) != 0:
			break
		var wrong: Array = []
		for q in GardenPuzzle.queen_positions(cells, n):
			if int(solution[q.x]) != q.y:
				wrong.append(q)
		if wrong.is_empty():
			break
		cells[wrong[0].x][wrong[0].y] = 0
		_coach.text = "One queen was sitting in a square that can never work — I've lifted her. Now watch."
		_render()
	if not started:
		started = true
	teaching = true
	_teach_btn.disabled = true
	_hint_btn.disabled = true
	_undo_btn.disabled = true

	var blocked := GardenPuzzle.blocked_set(cells, regions, n)
	var to_mark: Array = []
	for r in n:
		for c in n:
			if blocked.has(Vector2i(r, c)) and int(cells[r][c]) == 0:
				to_mark.append(Vector2i(r, c))
	var tidy_note := "First, I've lifted one of your ✕ marks — it was sitting on a square a queen needs. " if tidied else ""
	_coach.text = tidy_note + ("Step 1: cross out every square your queens already block — their rows, columns, beds and the squares they touch." if not GardenPuzzle.queen_positions(cells, n).is_empty() else "Step 1: no queens yet, so nothing to cross out. Straight to finding the first queen…")
	for cell in to_mark:
		if token != _teach_token:
			return
		cells[cell.x][cell.y] = 1
		_render()
		await get_tree().create_timer(0.04).timeout
	if token != _teach_token:
		return
	await get_tree().create_timer(0.45).timeout
	if token != _teach_token:
		return
	_teach_step2()

func _teach_step2() -> void:
	var blocked := GardenPuzzle.blocked_set(cells, regions, n)
	var units := GardenPuzzle.units_list(regions, n)
	for k in units.size():
		var cand := GardenPuzzle.candidates_of(units[k], cells, blocked)
		if cand.size() == 1:
			_place_taught_queen(cand[0], "In this %s only one square is still open — so the queen must go there. That's the whole trick: cross out, then look for the bed, row or column with one square left." % String(units[k]["name"]))
			return
	# Koi single-candidate unit nahi: ek candidate ko impossible
	# sabit karke cross out karo.
	for m in units.size():
		var cand2 := GardenPuzzle.candidates_of(units[m], cells, blocked)
		if cand2.size() < 2 or cand2.size() > 4:
			continue
		for t in cand2.size():
			var test := GardenPuzzle.solve_fixed(regions, n, 1, GardenPuzzle.fixed_from_queens(cells, n, cand2[t]))
			if int(test["count"]) == 0:
				var cell: Vector2i = cand2[t]
				cells[cell.x][cell.y] = 1
				moves += 1
				_coach.text = "Step 2: this square looks open, but a queen there would leave another bed with nowhere to go — so it's crossed out. Tap Teach me a move again and the next step appears."
				_end_teach(cell)
				return
	# Fallback: sab se tight unit ki solution queen dikhao.
	var best: Dictionary = {}
	var best_cand: Array = []
	for unit in units:
		var cs := GardenPuzzle.candidates_of(unit, cells, blocked)
		if not cs.is_empty() and (best_cand.is_empty() or cs.size() < best_cand.size()):
			best = unit
			best_cand = cs
	if not best_cand.is_empty():
		var target := Vector2i(-1, -1)
		for cell in best_cand:
			if int(solution[cell.x]) == cell.y:
				target = cell
		if target.x >= 0:
			_place_taught_queen(target, "This one takes deeper counting, so here it is: the queen for this %s lives here. Notice how much of the board she crosses out." % String(best["name"]))
			return
	_coach.text = "Nothing left to teach on this garden — you're one step from done."
	_end_teach(Vector2i(-1, -1))

func _place_taught_queen(cell: Vector2i, why: String) -> void:
	cells[cell.x][cell.y] = 2
	moves += 1
	_snd_place()
	_coach.text = "Step 2: " + why
	_end_teach(cell)
	_check_win()

func _end_teach(cell: Vector2i) -> void:
	teaching = false
	_teach_btn.disabled = false
	_hint_btn.disabled = false
	_undo_btn.disabled = undo_stack.is_empty()
	_render(cell)

# ------------------------------------------------------------------
# Sound (Tone helper — koi audio file nahi)
# ------------------------------------------------------------------

func _snd_place() -> void:
	if Save.sound:
		Tone.play(self, 660.0, 0.12, 0.35)
		Tone.play(self, 990.0, 0.10, 0.18)

func _snd_mark() -> void:
	if Save.sound:
		Tone.play(self, 340.0, 0.06, 0.22)

func _snd_clash() -> void:
	if Save.sound:
		Tone.play(self, 170.0, 0.18, 0.16)

func _snd_win() -> void:
	if Save.sound:
		for f in [523.0, 659.0, 784.0, 1047.0]:
			Tone.play(self, f, 0.22, 0.3)
