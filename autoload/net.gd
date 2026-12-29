extends Node
## Wi-Fi rooms: phones on the same network play and talk directly, without any server.
## Only a nickname, the look, position, moves and live voice are shared. Voice is never stored.

signal changed
signal left(why: String)
signal asked(id: int, kind: String)
signal answered(id: int, kind: String, yes: bool)

const PORT := 47710
const BEACON := 47711
const MAX := 6
var players := {}          # id -> {name, cls, outfit, hat, rate, x, face, anim, level, muted}
var rooms := {}            # address -> {name, count, t}
var active := false
var hosting := false
var _udp := PacketPeerUDP.new()
var _find := false
var _t := 0.0
var _out := {}             # id -> AudioStreamPlayer
var _quota := {}           # id -> bytes in this second

func _ready() -> void:
	multiplayer.peer_connected.connect(func(id): _hello.rpc_id(id, _me()))
	multiplayer.peer_disconnected.connect(_gone)
	multiplayer.connected_to_server.connect(func(): changed.emit())
	multiplayer.connection_failed.connect(func(): leave("تعذر الاتصال بالغرفة"))
	multiplayer.server_disconnected.connect(func(): leave("أُغلقت الغرفة"))
	Mic.voice.connect(func(b): if active and not players.is_empty(): _voice.rpc(b))

func _me() -> Dictionary:
	return {"name": Game.s.name, "cls": Game.s.cls, "outfit": Game.s.outfit, "hat": Game.s.hat, "rate": Mic.voice_rate()}

## This phone's address on the local network, or empty.
func address() -> String:
	for a in IP.get_local_addresses():
		if a.begins_with("192.168.") or a.begins_with("10.") or (a.begins_with("172.") and int(a.split(".")[1]) in range(16, 32)): return a
	return ""

func host() -> bool:
	leave("")
	var p := ENetMultiplayerPeer.new()
	if p.create_server(PORT, MAX - 1) != OK: return false
	multiplayer.multiplayer_peer = p
	active = true
	hosting = true
	_udp.close()
	_udp.set_broadcast_enabled(true)
	_udp.set_dest_address("255.255.255.255", BEACON)
	return true

func join(ip: String) -> bool:
	if not ip.is_valid_ip_address(): return false
	leave("")
	var p := ENetMultiplayerPeer.new()
	if p.create_client(ip, PORT) != OK: return false
	multiplayer.multiplayer_peer = p
	active = true
	return true

func connected() -> bool:
	return active and multiplayer.multiplayer_peer and multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

func leave(why := "") -> void:
	var was := active
	active = false
	hosting = false
	Mic.streaming = false
	for id in _out: _out[id].queue_free()
	_out.clear()
	players.clear()
	_udp.close()
	if was:
		if multiplayer.multiplayer_peer: multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		if why != "": left.emit(why)

func search(on: bool) -> void:
	_find = on
	rooms.clear()
	_udp.close()
	if on: _udp.bind(BEACON)

func _process(d: float) -> void:
	_t += d
	for id in players: players[id].level = maxf(0, players[id].level - d * 3)
	if _t > 1.0:
		_t = 0.0
		_quota.clear()
		if hosting: _udp.put_packet(JSON.stringify({"g": "whsto", "n": Game.s.name, "c": players.size() + 1}).to_utf8_buffer())
		for a in rooms.keys():
			if Time.get_ticks_msec() - rooms[a].t > 4000:
				rooms.erase(a)
				changed.emit()
	if not _find: return
	while _udp.get_available_packet_count() > 0:
		var b := _udp.get_packet()
		var ip := _udp.get_packet_ip()
		if b.size() > 300: continue
		var m = JSON.parse_string(b.get_string_from_utf8())
		if m is Dictionary and m.get("g", "") == "whsto":
			var fresh := not rooms.has(ip)
			rooms[ip] = {"name": clean(m.get("n", "")), "count": int(m.get("c", 1)) if m.get("c") is float else 1, "t": Time.get_ticks_msec()}
			if fresh: changed.emit()

## Names from other phones pass the same filter as chat messages.
func clean(n) -> String:
	var t := str(n).strip_edges().left(14).replace("\n", " ")
	return t if t != "" and Game.check_message(t) == "" else "لاعب"

func _gone(id: int) -> void:
	players.erase(id)
	if _out.has(id):
		_out[id].queue_free()
		_out.erase(id)
	changed.emit()

@rpc("any_peer", "call_remote", "reliable")
func _hello(m: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if players.has(id) or players.size() >= MAX: return
	var item := func(k: String, cat: String, other: String) -> String:
		var v := str(m.get(k, ""))
		return v if Game.ITEMS.has(v) and Game.ITEMS[v].cat == cat else other
	players[id] = {"name": clean(m.get("name", "")), "cls": str(m.get("cls")) if Game.CLASSES.has(str(m.get("cls"))) else "warrior", "outfit": item.call("outfit", "outfit", "o_blue"), "hat": item.call("hat", "hat", "h_none"),
		"rate": clampi(int(m.rate) if m.get("rate") is int else 16000, 8000, 24000), "x": 640.0, "face": 1, "anim": "idle", "level": 0.0, "muted": false}
	changed.emit()

@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func _state(x: float, face: int, anim: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not players.has(id) or not is_finite(x): return
	players[id].x = clampf(x, 40, 1240)
	players[id].face = 1 if face > 0 else -1
	# Only everyday moves and friend dances; couple dances stay with in-game characters.
	if anim in ["idle", "run", "wave", "laugh", "dance", "cheer", "thumb"] or (Game.ITEMS.has(anim) and Game.ITEMS[anim].cat in ["dance", "duo"]): players[id].anim = anim

func send_state(x: float, face: int, anim: String) -> void:
	if connected() and not players.is_empty(): _state.rpc(x, face, anim)

@rpc("any_peer", "call_remote", "unreliable", 2)
func _voice(b: PackedByteArray) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not players.has(id) or b.is_empty() or b.size() > 4000: return
	_quota[id] = _quota.get(id, 0) + b.size()
	var p: Dictionary = players[id]
	if p.muted or _quota[id] > 40000: return
	var a: AudioStreamPlayer = _out.get(id)
	if a == null:
		a = AudioStreamPlayer.new()
		var g := AudioStreamGenerator.new()
		g.mix_rate = p.rate
		g.buffer_length = 0.5
		a.stream = g
		add_child(a)
		_out[id] = a
	if not a.playing: a.play()
	var pb: AudioStreamGeneratorPlayback = a.get_stream_playback()
	var f := PackedVector2Array()
	f.resize(b.size())
	var sum := 0.0
	for i in b.size():
		var v := Mic.expand(b[i])
		f[i] = Vector2(v, v)
		sum += v * v
	if pb.can_push_buffer(f.size()): pb.push_buffer(f)
	p.level = maxf(p.level, minf(1, sqrt(sum / b.size()) * 4))

func ask(id: int, kind: String) -> void:
	if players.has(id): _ask.rpc_id(id, kind)

func answer(id: int, kind: String, yes: bool) -> void:
	if players.has(id): _answer.rpc_id(id, kind, yes)

@rpc("any_peer", "call_remote", "reliable")
func _ask(kind: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if players.has(id) and not players[id].muted and Game.ITEMS.has(kind) and Game.ITEMS[kind].cat == "duo": asked.emit(id, kind)

@rpc("any_peer", "call_remote", "reliable")
func _answer(kind: String, yes: bool) -> void:
	var id := multiplayer.get_remote_sender_id()
	if players.has(id) and Game.ITEMS.has(kind) and Game.ITEMS[kind].cat == "duo": answered.emit(id, kind, yes)
