extends Node
## Autoload "Audio" — background music (code-generated soft loop)
## + haptics helper. Music Save.music se, haptics Save.vibration se.

const SR := 16000
const DUR := 16.0 # 4 chords × 4 s — loop

var _player: AudioStreamPlayer
var _stream: AudioStreamWAV = null
var _building := false

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.volume_db = -13.0
	add_child(_player)
	call_deferred("_build_and_maybe_play")

func _build_and_maybe_play() -> void:
	_ensure_stream()
	if Save.music and _stream != null:
		_player.stream = _stream
		_player.play()

func set_music_enabled(on: bool) -> void:
	if on:
		_ensure_stream()
		if _stream != null:
			_player.stream = _stream
			if not _player.playing:
				_player.play()
	else:
		_player.stop()

func buzz(ms: int) -> void:
	if Save.vibration:
		# Desktop/headless par ye khud no-op hai.
		Input.vibrate_handheld(ms)

# --- Music generation -------------------------------------------------
# Soft pad: Am – F – C – G, har chord 4 s, envelope har chord ke
# dono kinaron par zero — is liye loop wrap par click nahi ata.
# Upar A-minor pentatonic ki halki melody (plucks).

const CHORDS: Array = [
	[110.0, 164.81, 261.63], # Am
	[87.31, 174.61, 220.0],  # F
	[130.81, 196.0, 261.63], # C
	[98.0, 196.0, 246.94],   # G
]
const NOTES: Array = [
	[0.5, 440.0], [1.5, 523.25], [2.5, 659.25],
	[4.5, 587.33], [5.5, 523.25],
	[8.5, 440.0], [9.5, 392.0], [10.5, 440.0],
	[12.5, 523.25], [13.5, 659.25], [14.5, 783.99],
]

func _ensure_stream() -> void:
	if _stream != null or _building:
		return
	_building = true
	var frames := int(DUR * SR)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var chord_dur := DUR / 4.0
	for i in frames:
		var t := float(i) / SR
		var ci := int(t / chord_dur) % 4
		var local := t - float(int(t / chord_dur)) * chord_dur
		var env := pow(sin(PI * clampf(local / chord_dur, 0.0, 1.0)), 1.5)
		var s := 0.0
		for f in CHORDS[ci]:
			s += sin(TAU * float(f) * t)
		s *= 0.045 * env
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))
	for note in NOTES:
		_mix_pluck(data, float(note[0]), float(note[1]))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SR
	wav.stereo = false
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = frames
	_stream = wav
	_building = false

func _mix_pluck(data: PackedByteArray, start: float, freq: float) -> void:
	var dur := 1.4
	var frames := int(dur * SR)
	var s0 := int(start * SR)
	for i in frames:
		var idx := (s0 + i) * 2
		if idx + 1 >= data.size():
			return
		var t := float(i) / SR
		var env := exp(-3.5 * t / dur)
		var s := (sin(TAU * freq * t) + 0.3 * sin(TAU * freq * 2.0 * t)) * 0.09 * env
		var cur := data.decode_s16(idx)
		data.encode_s16(idx, int(clampf(cur / 32767.0 + s, -1.0, 1.0) * 32767.0))
