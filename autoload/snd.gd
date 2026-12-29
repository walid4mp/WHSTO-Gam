extends Node
## Sound effects and looping music. Volumes come from the player's settings.

var _music := AudioStreamPlayer.new()
var _pool: Array[AudioStreamPlayer] = []
var _cache := {}
var _now := ""
var _amb := AudioStreamPlayer.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music)
	add_child(_amb)
	for i in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)

func sfx(n: String, pitch := 1.0) -> void:
	var vol: float = Game.s.settings.sfx
	if vol <= 0.0:
		return
	if not _cache.has(n):
		_cache[n] = load("res://assets/audio/%s.wav" % n)
	for p in _pool:
		if not p.playing:
			p.stream = _cache[n]
			p.volume_db = linear_to_db(vol)
			p.pitch_scale = pitch
			p.play()
			return

func music(n: String) -> void:
	if n == _now:
		return
	_now = n
	var st: AudioStreamOggVorbis = load("res://assets/audio/%s.ogg" % n)
	st.loop = true
	_music.stream = st
	apply_volume()
	_music.play()

## Quiet looping nature sound under the music, or none.
func ambient(n: String) -> void:
	if n == "":
		_amb.stop()
		return
	var st: AudioStreamOggVorbis = load("res://assets/audio/amb_%s.ogg" % n)
	st.loop = true
	_amb.stream = st
	apply_volume()
	_amb.play()

func apply_volume() -> void:
	_music.volume_db = linear_to_db(maxf(0.0001, Game.s.settings.music * 0.55))
	_amb.volume_db = linear_to_db(maxf(0.0001, Game.s.settings.sfx * 0.4))

## Pauses the music while the microphone is recording.
func duck(on: bool) -> void:
	_music.stream_paused = on
