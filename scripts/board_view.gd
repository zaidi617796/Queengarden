extends Control
## Board — code-drawn garden grid: region colours, moti bed borders,
## crown polygons (gold = row+column+bed complete), ✕ marks, ghost
## auto-cross marks, conflict highlight. Tap → cell_tapped signal.
##
## TAP FIX (Dec 2026): Android par emulate_mouse_from_touch default ON
## hai — ek physical tap se InputEventScreenTouch AUR usi ka
## synthesized InputEventMouseButton dono _gui_input me ate thay,
## cell_tapped do dafa fire hota tha, aur game toggle logic queen ko
## laga kar foran hata deta tha (awaz ati thi, click nazar nahi ata
## tha). Ab same cell ka duplicate event 150 ms window me ignore
## hota hai — ek tap = ek move.
##
## Feedback animations: press flash + gold ring, queen pop-in
## (ease-out-back), cross fade/scale-in, clash pulse + shake.
## Animation state cells array ko har frame diff karke chalti hai —
## game logic se koi coupling nahi.

signal cell_tapped(r: int, c: int)

var n: int = 5
var regions: Array = []
var cells: Array = []
var auto_cross: bool = true
var solved: bool = false
var flash_cell := Vector2i(-1, -1)

const INK := Color("#003B2F")
const THIN := Color(0.0, 0.23, 0.16, 0.16)
const MARK := Color("#5F7263")
const GOLD := Color("#F21D24")
const CRIMSON := Color("#F21D24")
const CRIMSON_DARK := Color("#8F0E12")
const DANGER := Color("#F21D24")
const ACCENT := Color("#0B5741")

const DEDUPE_MS := 150
const POP_DUR := 0.30
const CROSS_DUR := 0.20
const PRESS_DUR := 0.32
const SHAKE_DUR := 0.35

var _t := 0.0
var _prev: Array = []
var _anims: Dictionary = {}   # Vector2i -> elapsed (queen pop / cross in)
var _press_cell := Vector2i(-1, -1)
var _press_t := 999.0
var _shakes: Dictionary = {}  # Vector2i -> elapsed
var _bad_prev: Dictionary = {}
var _last_cell := Vector2i(-999, -999)
var _last_msec := -10000

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(300, 300)

func _side() -> float:
	return minf(size.x, size.y)

func _cell_size() -> float:
	return _side() / float(maxi(n, 1))

func _origin() -> Vector2:
	return (size - Vector2(_side(), _side())) * 0.5

func _cell_rect(r: int, c: int) -> Rect2:
	var cs := _cell_size()
	return Rect2(_origin() + Vector2(c * cs, r * cs), Vector2(cs, cs))

# ------------------------------------------------------------------
# Input — dedupe ke saath
# ------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if regions.is_empty() or cells.is_empty():
		return
	var pos := Vector2.ZERO
	var hit := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pos = event.position
		hit = true
	elif event is InputEventScreenTouch and event.pressed:
		pos = event.position
		hit = true
	if not hit:
		return
	var cs := _cell_size()
	var local := pos - _origin()
	var c := int(local.x / cs)
	var r := int(local.y / cs)
	if r < 0 or c < 0 or r >= n or c >= n:
		return
	# Duplicate guard: touch + us ka mouse-emulated twin.
	var now := Time.get_ticks_msec()
	if Vector2i(r, c) == _last_cell and now - _last_msec < DEDUPE_MS:
		accept_event()
		return
	_last_cell = Vector2i(r, c)
	_last_msec = now
	# Press feedback pehle arm karo — game ke render se pehle.
	_press_cell = Vector2i(r, c)
	_press_t = 0.0
	queue_redraw()
	cell_tapped.emit(r, c)
	accept_event()

# ------------------------------------------------------------------
# Animation clock — cells diff + clash detection
# ------------------------------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	var active := false
	if _press_t < PRESS_DUR:
		_press_t += delta
		active = true
	# Cell animations aage barhao
	var done_keys: Array = []
	for k in _anims.keys():
		_anims[k] = float(_anims[k]) + delta
		if float(_anims[k]) >= POP_DUR:
			done_keys.append(k)
		else:
			active = true
	for k in done_keys:
		_anims.erase(k)
	var shake_done: Array = []
	for k in _shakes.keys():
		_shakes[k] = float(_shakes[k]) + delta
		if float(_shakes[k]) >= SHAKE_DUR:
			shake_done.append(k)
		else:
			active = true
	for k in shake_done:
		_shakes.erase(k)
	# Cells diff — nayi queen/cross par animation shuru
	if not cells.is_empty() and cells.size() == n:
		if _prev.size() != n:
			_prev = cells.duplicate(true)
			_anims.clear()
		else:
			for r in n:
				for c in n:
					var nv := int(cells[r][c])
					var ov := int(_prev[r][c])
					if nv != ov and (nv == 2 or nv == 1):
						_anims[Vector2i(r, c)] = 0.0
						active = true
			_prev = cells.duplicate(true)
	# Clash pulse + naye clash par shake
	if not regions.is_empty() and not cells.is_empty():
		var bad: Dictionary = GardenPuzzle.conflict_info(cells, regions, n)["bad"]
		if not bad.is_empty():
			active = true
			for k in bad.keys():
				if not _bad_prev.has(k) and not _shakes.has(k):
					_shakes[k] = 0.0
		_bad_prev = bad
	if flash_cell.x >= 0:
		active = true
	if active:
		queue_redraw()

static func _ease_out_back(t: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	var u := t - 1.0
	return 1.0 + c3 * u * u * u + c1 * u * u

# ------------------------------------------------------------------
# Drawing
# ------------------------------------------------------------------

func _draw() -> void:
	if regions.is_empty() or cells.is_empty():
		return
	var cs := _cell_size()
	var org := _origin()
	var info := GardenPuzzle.conflict_info(cells, regions, n)
	var bad: Dictionary = info["bad"]
	var blocked := GardenPuzzle.blocked_set(cells, regions, n)
	var pulse := 0.5 + 0.5 * sin(_t * 5.5)
	# Cell fills — crafted tiles: base + upar sheen + neeche shade
	for r in n:
		for c in n:
			var rect := Rect2(org + Vector2(c * cs, r * cs), Vector2(cs, cs))
			var col: Color = UI.REGIONS[int(regions[r][c]) % UI.REGIONS.size()]
			draw_rect(rect, col)
			draw_rect(Rect2(rect.position, Vector2(cs, cs * 0.45)), Color(1, 1, 1, 0.09))
			draw_rect(Rect2(rect.position + Vector2(0, cs * 0.74), Vector2(cs, cs * 0.26)), Color(0.10, 0.16, 0.08, 0.05))
			if bad.has(Vector2i(r, c)):
				draw_rect(rect, Color(DANGER, 0.16 + 0.13 * pulse))
	# Thin grid
	for i in range(n + 1):
		var p := i * cs
		draw_line(org + Vector2(p, 0), org + Vector2(p, _side()), THIN, 1.0)
		draw_line(org + Vector2(0, p), org + Vector2(_side(), p), THIN, 1.0)
	# Thick region borders
	for r in n:
		for c in n:
			var reg := int(regions[r][c])
			var x0 := org.x + c * cs
			var y0 := org.y + r * cs
			var x1 := x0 + cs
			var y1 := y0 + cs
			if r == 0 or int(regions[r - 1][c]) != reg:
				draw_line(Vector2(x0, y0), Vector2(x1, y0), INK, 4.0)
			if c == 0 or int(regions[r][c - 1]) != reg:
				draw_line(Vector2(x0, y0), Vector2(x0, y1), INK, 4.0)
			if c == n - 1 or int(regions[r][c + 1]) != reg:
				draw_line(Vector2(x1, y0), Vector2(x1, y1), INK, 4.0)
			if r == n - 1 or int(regions[r + 1][c]) != reg:
				draw_line(Vector2(x0, y1), Vector2(x1, y1), INK, 4.0)
	# Board frame — emerald bahar, patli mint line andar
	var frame := Rect2(org, Vector2(_side(), _side()))
	draw_rect(frame, INK, false, 5.0)
	draw_rect(frame.grow(-4.0), Color("#C8F2E4", 0.55), false, 1.5)
	# Marks + crowns
	for r in n:
		for c in n:
			var key := Vector2i(r, c)
			var rect := Rect2(org + Vector2(c * cs, r * cs), Vector2(cs, cs))
			var v := int(cells[r][c])
			if v == 2:
				# Queen piece hamesha crimson; clash par dark maroon
				# + pulse + shake alag se nazar ata hai.
				var col := CRIMSON
				if bad.has(key):
					col = CRIMSON_DARK
				var s := 1.0
				if _anims.has(key):
					s = maxf(_ease_out_back(clampf(float(_anims[key]) / POP_DUR, 0.0, 1.0)), 0.0)
				var xoff := 0.0
				if _shakes.has(key):
					var st := float(_shakes[key])
					xoff = sin(st * 30.0) * 3.0 * (1.0 - st / SHAKE_DUR)
				_draw_crown(rect, col, s, xoff, cs)
				# Nayi queen ke gird gold ring pulse
				if _anims.has(key):
					var at := clampf(float(_anims[key]) / PRESS_DUR, 0.0, 1.0)
					draw_arc(rect.get_center(), cs * (0.30 + 0.30 * at), 0.0, TAU, 48,
						Color(GOLD, 0.55 * (1.0 - at)), 3.5, true)
			elif v == 1:
				var ct := 1.0
				var ca := 1.0
				if _anims.has(key):
					ct = clampf(float(_anims[key]) / CROSS_DUR, 0.0, 1.0)
					ca = ct
				_draw_cross(rect, MARK, 0.55 + 0.45 * ct, ca)
			elif auto_cross and blocked.has(key) and not solved:
				_draw_cross(rect, Color(MARK, 0.45), 1.0, 1.0)
			if bad.has(key):
				draw_rect(rect.grow(-2.0), Color(DANGER, 0.45 + 0.40 * pulse), false, 3.0)
	# Press flash — tap ka fori saboot
	if _press_cell.x >= 0 and _press_t < PRESS_DUR:
		var pt := clampf(_press_t / PRESS_DUR, 0.0, 1.0)
		var prect := _cell_rect(_press_cell.x, _press_cell.y)
		draw_rect(prect, Color(1, 1, 1, 0.32 * (1.0 - pt)))
		draw_arc(prect.get_center(), cs * (0.18 + 0.38 * pt), 0.0, TAU, 48,
			Color(GOLD, 0.7 * (1.0 - pt)), 3.0, true)
	# Flash (hint / teach) — pulsing outline
	if flash_cell.x >= 0:
		var frect := Rect2(org + Vector2(flash_cell.y * cs, flash_cell.x * cs), Vector2(cs, cs))
		draw_rect(frect.grow(-2.0), Color(ACCENT, 0.10 + 0.06 * pulse))
		draw_rect(frect.grow(-2.0), Color(ACCENT, 0.55 + 0.45 * pulse), false, 4.0)

func _draw_cross(rect: Rect2, col: Color, scale_factor: float, alpha_mult: float) -> void:
	var half := rect.size.x * 0.20 * scale_factor
	var cen := rect.get_center()
	var cc := col
	cc.a *= alpha_mult
	draw_line(cen + Vector2(-half, -half), cen + Vector2(half, half), cc, 3.5, true)
	draw_line(cen + Vector2(half, -half), cen + Vector2(-half, half), cc, 3.5, true)

func _draw_crown(rect: Rect2, col: Color, scale_factor: float, x_off: float, cs: float) -> void:
	var shifted := Rect2(rect.position + Vector2(x_off, 0), rect.size)
	# Soft shadow pehle, phir crown — piece board par "rakha" lagta hai.
	draw_colored_polygon(UI.crown_points(shifted, scale_factor, cs * 0.05), Color(0.08, 0.12, 0.05, 0.25))
	draw_colored_polygon(UI.crown_points(shifted, scale_factor, 0.0), col)
