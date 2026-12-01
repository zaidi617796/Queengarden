extends Control
## Board — code-drawn garden grid: region colours, moti bed borders,
## crown polygons (gold = row+column+bed complete), ✕ marks, ghost
## auto-cross marks, conflict highlight. Tap → cell_tapped signal.

signal cell_tapped(r: int, c: int)

var n: int = 5
var regions: Array = []
var cells: Array = []
var auto_cross: bool = true
var solved: bool = false
var flash_cell := Vector2i(-1, -1)

const INK := Color("#26332A")
const THIN := Color(0.13, 0.19, 0.12, 0.18)
const MARK := Color("#7A8574")
const GOLD := Color("#C08A12")
const DANGER := Color("#C0392B")
const ACCENT := Color("#2E7D46")

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(300, 300)

func _side() -> float:
	return minf(size.x, size.y)

func _cell_size() -> float:
	return _side() / float(maxi(n, 1))

func _origin() -> Vector2:
	return (size - Vector2(_side(), _side())) * 0.5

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
	if r >= 0 and c >= 0 and r < n and c < n:
		cell_tapped.emit(r, c)
		accept_event()

func _draw() -> void:
	if regions.is_empty() or cells.is_empty():
		return
	var cs := _cell_size()
	var org := _origin()
	var info := GardenPuzzle.conflict_info(cells, regions, n)
	var bad: Dictionary = info["bad"]
	var blocked := GardenPuzzle.blocked_set(cells, regions, n)
	var done := GardenPuzzle.done_units(cells, regions, n, bad)
	# Cell fills
	for r in n:
		for c in n:
			var rect := Rect2(org + Vector2(c * cs, r * cs), Vector2(cs, cs))
			var col: Color = UI.REGIONS[int(regions[r][c]) % UI.REGIONS.size()]
			draw_rect(rect, col)
			if bad.has(Vector2i(r, c)):
				draw_rect(rect, Color(DANGER, 0.30))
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
				draw_line(Vector2(x0, y0), Vector2(x1, y0), INK, 3.0)
			if c == 0 or int(regions[r][c - 1]) != reg:
				draw_line(Vector2(x0, y0), Vector2(x0, y1), INK, 3.0)
			if c == n - 1 or int(regions[r][c + 1]) != reg:
				draw_line(Vector2(x1, y0), Vector2(x1, y1), INK, 3.0)
			if r == n - 1 or int(regions[r + 1][c]) != reg:
				draw_line(Vector2(x0, y1), Vector2(x1, y1), INK, 3.0)
	# Marks + crowns
	for r in n:
		for c in n:
			var rect := Rect2(org + Vector2(c * cs, r * cs), Vector2(cs, cs))
			var v := int(cells[r][c])
			if v == 2:
				var gold: bool = (done["rows"] as Dictionary).has(r) and (done["cols"] as Dictionary).has(c) and (done["regs"] as Dictionary).has(int(regions[r][c]))
				var col := GOLD if gold else INK
				if bad.has(Vector2i(r, c)):
					col = DANGER
				_draw_crown(rect, col)
			elif v == 1:
				_draw_cross(rect, MARK, 1.0)
			elif auto_cross and blocked.has(Vector2i(r, c)) and not solved:
				_draw_cross(rect, Color(MARK, 0.45), 1.0)
	# Flash (hint / teach)
	if flash_cell.x >= 0:
		var rect := Rect2(org + Vector2(flash_cell.y * cs, flash_cell.x * cs), Vector2(cs, cs))
		draw_rect(rect.grow(-2.0), ACCENT, false, 4.0)

func _draw_cross(rect: Rect2, col: Color, _alpha: float) -> void:
	var inset := rect.size.x * 0.30
	var a := rect.position + Vector2(inset, inset)
	var b := rect.position + rect.size - Vector2(inset, inset)
	var c2 := rect.position + Vector2(rect.size.x - inset, inset)
	var d := rect.position + Vector2(inset, rect.size.y - inset)
	draw_line(a, b, col, 3.0, true)
	draw_line(c2, d, col, 3.0, true)

func _draw_crown(rect: Rect2, col: Color) -> void:
	# Web CROWN_SVG path (24×19) scaled into the cell with padding.
	var pad := rect.size.x * 0.16
	var w := rect.size.x - pad * 2.0
	var h := w * 19.0 / 24.0
	var ox := rect.position.x + pad
	var oy := rect.position.y + (rect.size.y - h) * 0.5
	var pts := PackedVector2Array()
	var raw := [
		Vector2(2, 16.5), Vector2(0.8, 5.2), Vector2(6.4, 9), Vector2(12, 2.2),
		Vector2(17.6, 9), Vector2(23.2, 5.2), Vector2(22, 16.5),
		Vector2(22, 18.5), Vector2(2, 18.5),
	]
	for p in raw:
		pts.append(Vector2(ox + p.x / 24.0 * w, oy + p.y / 19.0 * h))
	draw_colored_polygon(pts, col)
