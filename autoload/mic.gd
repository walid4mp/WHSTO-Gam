extends Node
## Microphone: level meter and short voice notes. Nothing leaves the phone.

signal ready_changed(ok: bool)
signal voice(b: PackedByteArray)      # live speech for a Wi-Fi room, 8 bit

const DIR := "user://voice"
const MAX_SECS := 15.0
var on := false            # listening
var level := 0.0           # 0..1, smoothed
var recording := false
var secs := 0.0
var streaming := false
var _live := PackedByteArray()
var _hold := 0.0
var _acc := 0.0
var _n := 0
var _cap := AudioEffectCapture.new()
var _in := AudioStreamPlayer.new()
var _out := AudioStreamPlayer.new()
var _data := PackedByteArray()
var _odd := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var i := AudioServer.bus_count
	AudioServer.add_bus(i)
	AudioServer.set_bus_name(i, "Mic")
	AudioServer.set_bus_mute(i, true)      # the player must not hear themself
	AudioServer.add_bus_effect(i, _cap)
	_in.bus = "Mic"
	add_child(_in)
	add_child(_out)
	get_tree().on_request_permissions_result.connect(func(p: String, ok: bool):
		if p.contains("RECORD_AUDIO"): ready_changed.emit(ok))

func allowed() -> bool:
	return OS.get_name() != "Android" or OS.get_granted_permissions().has("android.permission.RECORD_AUDIO")

## Asks Android once. Returns true when the microphone can be used right now.
func ask() -> bool:
	if allowed(): return true
	OS.request_permission("android.permission.RECORD_AUDIO")
	return false

func start(source: AudioStream = null) -> void:
	if on: return
	_in.stream = source if source else AudioStreamMicrophone.new()
	_in.play()
	_cap.clear_buffer()
	on = true

func stop() -> void:
	if not on: return
	streaming = false
	_live.clear()
	_in.stop()
	_in.stream = null
	on = false
	level = 0.0

func record(source: AudioStream = null) -> void:
	stop_play()
	start(source)
	_cap.clear_buffer()
	_data.clear()
	secs = 0.0
	recording = true

## Ends the recording and returns it, or null when nothing was captured.
func finish() -> AudioStreamWAV:
	recording = false
	stop()
	if _data.size() < 4000: return null
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = int(AudioServer.get_mix_rate() / 2)
	w.data = _data.duplicate()
	return w

func save_note(w: AudioStreamWAV) -> String:
	DirAccess.make_dir_recursive_absolute(DIR)
	var p := "%s/v%d.wav" % [DIR, int(Time.get_unix_time_from_system() * 100)]
	return p if w.save_to_wav(p) == OK else ""

func play(w: AudioStreamWAV, pitch := 1.0) -> void:
	_out.stop()
	_out.stream = w
	_out.pitch_scale = pitch
	_out.play()

func play_file(p: String, pitch := 1.0) -> bool:
	if not FileAccess.file_exists(p): return false
	play(AudioStreamWAV.load_from_file(p), pitch)
	return true

func stop_play() -> void:
	_out.stop()

func remove(p: String) -> void:
	if p.begins_with(DIR) and FileAccess.file_exists(p): DirAccess.remove_absolute(p)

func wipe() -> void:
	stop_play()
	var d := DirAccess.open(DIR)
	if d:
		for f in d.get_files(): d.remove(f)

func voice_rate() -> int:
	return int(AudioServer.get_mix_rate() / 3)

## 8-bit logarithmic samples keep quiet speech clear at half the size.
static func squeeze(v: float) -> int:
	var c := log(1.0 + 255.0 * minf(1, absf(v))) / log(256.0)
	return clampi(int(round(c * 127.0)), 0, 127) + (128 if v < 0 else 0)

static func expand(b: int) -> float:
	var c := (b & 127) / 127.0
	var v := (pow(256.0, c) - 1.0) / 255.0
	return -v if b >= 128 else v

func _stream(b: PackedVector2Array, d: float) -> void:
	_hold = 0.35 if level > 0.07 else _hold - d        # sends only while someone speaks
	for q in b:
		_acc += (q.x + q.y) * 0.5
		_n += 1
		if _n == 3:
			_live.append(squeeze(_acc / 3.0 * 1.6))
			_acc = 0.0
			_n = 0
	if _live.size() >= 560:
		for i in range(0, _live.size(), 1100):
			if _hold > 0: voice.emit(_live.slice(i, i + 1100))
		_live.clear()

func _process(d: float) -> void:
	if not on: return
	var n := _cap.get_frames_available()
	if n > 0:
		var b := _cap.get_buffer(n)
		var sum := 0.0
		for i in range(1 if _odd else 0, n, 2):
			var v := (b[i].x + b[i].y) * 0.5
			sum += v * v
			if recording:
				var at := _data.size()
				_data.resize(at + 2)
				_data.encode_s16(at, int(clampf(v * 1.6, -1, 1) * 32767))
		_odd = (n % 2 == 1) != _odd
		level = maxf(lerpf(level, 0, minf(1, d * 8)), minf(1.0, sqrt(sum / maxf(1, n / 2.0)) * 4.0))
		if streaming: _stream(b, d)
	if recording:
		secs += d

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED: stop()
