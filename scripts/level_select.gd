extends Control
## Level select — 10-level garden path, stars + locks Save se
## (web version session-only thi; app me progress persist hota hai).

signal level_selected(idx: int)

var _grid: GridContainer
var _foot: Label

func _ready() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 36)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	var title := UI.label("Garden Queens", 54, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var sub := UI.label("One queen in every row, column and colour bed — and no two queens may touch.", 24, UI.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(sub)
	var how := UI.label("New to it? Open a garden and tap “Teach me a move” — the first queen is found step by step, in plain words.", 22, UI.MUTED)
	how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(how)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	_foot = UI.label("", 22, UI.MUTED)
	_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_foot)
	refresh()

func _star_str(s: int) -> String:
	var out := ""
	for i in 3:
		out += "★" if i < s else "☆"
	return out

func refresh() -> void:
	if _grid == null:
		return
	for ch in _grid.get_children():
		ch.queue_free()
	for i in GardenPuzzle.level_count():
		var stars := Save.best_stars(i)
		var locked := not Save.is_unlocked(i)
		var text := "%d · %s\n%d×%d" % [i + 1, GardenPuzzle.level_name(i), GardenPuzzle.level_size(i), GardenPuzzle.level_size(i)]
		if locked:
			text += "\nLocked"
		elif stars > 0:
			text += "\n" + _star_str(stars)
		var b := UI.button(text, 26, stars > 0)
		b.custom_minimum_size = Vector2(0, 120)
		b.disabled = locked
		var idx := i
		b.pressed.connect(func() -> void: level_selected.emit(idx))
		_grid.add_child(b)
	var done := Save.finished_count()
	if done == GardenPuzzle.level_count():
		_foot.text = "All 10 gardens finished — the whole path is in bloom. Replay any level for a fresh garden."
	elif done > 0:
		_foot.text = "%d of 10 gardens finished. ★★★ solved on your own · ★★ with a hint · ★ with the teacher." % done
	else:
		_foot.text = "★★★ solved on your own · ★★ with a hint · ★ with the teacher."
