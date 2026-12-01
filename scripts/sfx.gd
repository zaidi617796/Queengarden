class_name Sfx
extends RefCounted
## Sound pack — saari awazein code se synthesized (koi audio file
## nahi). Garden-soft chimes/plucks: tap, queen place, cross, clash,
## undo, win jingle, star pop. Streams ek dafa ban kar cache hote
## hain. Har play se pehle caller Save.sound check karta hai
## (UI.button khud bhi karta hai).

const SR := 22050

static var _cache: Dictionary = {}

static func _blank(dur: float) -> PackedByteArray:
	var data := PackedByteArray()
	data.resize(int(dur * SR) * 2)
	return data

static func _mix(data: PackedByteArray, frame: int, value: float) -> void:
	var idx := frame * 2
	if idx < 0 or idx + 1 >= data.size():
		return
	var cur := data.decode_s16(idx)
	var v := int(clampf(cur / 32767.0 + value, -1.0, 1.0) * 32767.0)
	data.encode_s16(idx, v)

## Ek pluck: sine + halka harmonic, tez attack, exponential decay.
static func _pluck(data: PackedByteArray, start: float, freq: float, dur: float, vol: float, harm: float = 0.35) -> void:
	var frames := int(dur * SR)
	var s0 := int(start * SR)
	for i in frames:
		var t := float(i) / SR
		var env := exp(-4.0 * t / dur)
		var s := (sin(TAU * freq * t) + harm * sin(TAU * freq * 2.0 * t)) * vol * env
		_mix(data, s0 + i, s)

static func _thud(data: PackedByteArray, dur: float, vol: float) -> void:
	var frames := int(dur * SR)
	for i in frames:
		var t := float(i) / SR
		var attack := clampf(t / 0.012, 0.0, 1.0)
		var env := attack * exp(-5.0 * t / dur)
		var s := (sin(TAU * 147.0 * t) + 0.7 * sin(TAU * 110.0 * t)) * vol * env
		_mix(data, i, s)

static func _glide(data: PackedByteArray, f0: float, f1: float, dur: float, vol: float) -> void:
	var frames := int(dur * SR)
	var phase := 0.0
	for i in frames:
		var t := float(i) / SR
		var f := lerpf(f0, f1, t / dur)
		phase += TAU * f / SR
		var env := sin(PI * clampf(t / dur, 0.0, 1.0))
		_mix(data, i, (sin(phase) + 0.2 * sin(2.0 * phase)) * vol * env)

static func _finish(data: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SR
	wav.stereo = false
	wav.data = data
	return wav

static func _stream_for(name: String) -> AudioStreamWAV:
	if _cache.has(name):
		return _cache[name]
	var data: PackedByteArray
	match name:
		"tap":
			data = _blank(0.10)
			_pluck(data, 0.0, 620.0, 0.09, 0.15, 0.25)
		"place":
			data = _blank(0.40)
			_pluck(data, 0.0, 659.25, 0.30, 0.30)
			_pluck(data, 0.055, 987.77, 0.32, 0.20)
		"cross":
			data = _blank(0.10)
			_pluck(data, 0.0, 300.0, 0.08, 0.20, 0.5)
		"clash":
			data = _blank(0.32)
			_thud(data, 0.32, 0.30)
		"undo":
			data = _blank(0.18)
			_glide(data, 520.0, 360.0, 0.18, 0.22)
		"win":
			data = _blank(1.05)
			_pluck(data, 0.0, 523.25, 0.5, 0.28)
			_pluck(data, 0.09, 659.25, 0.5, 0.28)
			_pluck(data, 0.18, 783.99, 0.55, 0.28)
			_pluck(data, 0.27, 1046.5, 0.7, 0.30)
			_pluck(data, 0.38, 1318.5, 0.6, 0.10)
		"star":
			data = _blank(0.34)
			_pluck(data, 0.0, 1318.5, 0.32, 0.24, 0.5)
		_:
			data = _blank(0.05)
	var stream := _finish(data)
	_cache[name] = stream
	return stream

static func _play(parent: Node, name: String) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var p := AudioStreamPlayer.new()
	p.stream = _stream_for(name)
	parent.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

static func tap(parent: Node) -> void:
	_play(parent, "tap")

static func place(parent: Node) -> void:
	_play(parent, "place")

static func cross(parent: Node) -> void:
	_play(parent, "cross")

static func clash(parent: Node) -> void:
	_play(parent, "clash")

static func undo(parent: Node) -> void:
	_play(parent, "undo")

static func win(parent: Node) -> void:
	_play(parent, "win")

static func star(parent: Node) -> void:
	_play(parent, "star")
