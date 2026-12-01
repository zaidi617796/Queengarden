class_name Petals
extends Control
## Petal burst — level complete par girti hui pattiyan (garden
## colours: pink, crimson-soft, mint, cream, halki green). Code-drawn
## ellipse petals, sway + rotation ke saath. Mouse ignore — sirf
## visual celebration.

const LIFE := 6.0
const COLORS: Array[Color] = [
	Color("#F5B8C6"), Color("#FF7A7E"), Color("#C8F2E4"),
	Color("#FFF6D8"), Color("#AEDC9C"), Color("#FADF94"),
]

var _petals: Array = []
var _age := 999.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_rng.randomize()

func burst(count: int = 42) -> void:
	_petals.clear()
	for i in count:
		_petals.append({
			"pos": Vector2(_rng.randf_range(0.0, maxf(size.x, 720.0)), _rng.randf_range(-140.0, -10.0)),
			"vel": _rng.randf_range(55.0, 135.0),
			"rot": _rng.randf_range(0.0, TAU),
			"rot_spd": _rng.randf_range(-1.6, 1.6),
			"scale": _rng.randf_range(0.6, 1.25),
			"sway": _rng.randf_range(14.0, 34.0),
			"phase": _rng.randf_range(0.0, TAU),
			"col": COLORS[_rng.randi_range(0, COLORS.size() - 1)],
		})
	_age = 0.0
	visible = true
	queue_redraw()

func _process(delta: float) -> void:
	if not visible:
		return
	_age += delta
	if _age >= LIFE:
		visible = false
		_petals.clear()
		return
	for p in _petals:
		p["pos"] = (p["pos"] as Vector2) + Vector2(
			sin(_age * 1.7 + float(p["phase"])) * float(p["sway"]) * delta,
			float(p["vel"]) * delta)
		p["rot"] = float(p["rot"]) + float(p["rot_spd"]) * delta
	queue_redraw()

func _draw() -> void:
	if not visible:
		return
	var fade := 1.0
	if _age > LIFE - 1.2:
		fade = clampf((LIFE - _age) / 1.2, 0.0, 1.0)
	elif _age < 0.4:
		fade = clampf(_age / 0.4, 0.0, 1.0)
	for p in _petals:
		var col: Color = p["col"]
		col.a = 0.85 * fade
		_draw_petal(p["pos"], 10.0 * float(p["scale"]), 5.5 * float(p["scale"]), float(p["rot"]), col)

func _draw_petal(cen: Vector2, rx: float, ry: float, rot: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var steps := 12
	for i in steps:
		var a := TAU * float(i) / float(steps)
		# Teardrop-ish: ek sira halka sa nukila
		var taper := 1.0 - 0.35 * (0.5 + 0.5 * cos(a))
		var local := Vector2(cos(a) * rx * taper, sin(a) * ry)
		pts.append(cen + local.rotated(rot))
	draw_colored_polygon(pts, col)
