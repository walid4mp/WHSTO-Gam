extends Node
## Rooms with real people. Wi-Fi rooms connect the phones directly. Internet rooms pass through the
## relay in server/ and open only with a private code; voice there is for adults only.
## Only a nickname, the look, position, moves and live voice are shared. Voice is never stored.

signal changed
signal left(why: String)
signal asked(id: int, kind: String)
signal answered(id: int, kind: String, yes: bool)

const PORT := 47710
const BEACON := 47711
const MAX := 6
const SITE := "https://whsto-adventure.onrender.com"
const WEB := "https://whsto.com/apps/whsto-adventure/"   # privacy, terms and deletion pages
const MIN_AGE := 13          # internet rooms
const WHY := {"none": "لا توجد غرفة بهذا الرمز", "full": "الغرفة ممتلئة", "wait": "محاولات كثيرة. انتظر دقيقة", "busy": "الخادم مشغول. حاول بعد قليل", "banned": "أُوقف دخولك إلى الغرف يوماً بسبب بلاغات", "restart": "أُعيد تشغيل الخادم. ادخل من جديد"}
var players := {}          # id -> {name, cls, outfit, hat, rate, x, face, anim, level, muted}
var rooms := {}            # address -> {name, count, t}
var active := false
var hosting := false
var _udp := PacketPeerUDP.new()
var online := false
var code := ""               # of the internet room, once inside
var site := SITE             # tests use a local server
var _ws: WebSocketPeer
var _want := {}              # first message to the relay
var _try := 0
var _blocked := {}           # ids hidden in this room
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
	Mic.voice.connect(func(b):
		if players.is_empty(): return
		if not online: _voice.rpc(b)
		elif code != "" and Game.is_adult(): _ws.send(b))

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

func can_online() -> bool:
	return Game.s.birth > 0 and Game.age() >= MIN_AGE

## Opens a private internet room, or enters one when a code is given.
func go_online(c := "") -> void:
	leave("")
	active = true
	online = true
	_try += 1
	var me := _try
	_want = {"t": "join" if c != "" else "host", "code": c.to_upper(), "me": _me(), "adult": Game.is_adult()}
	# The free server sleeps when nobody plays. This request wakes it, which can take a minute.
	var ok := false
	for i in 3:
		var q := HTTPRequest.new()
		q.timeout = 80
		add_child(q)
		if q.request(site + "/health") == OK: ok = (await q.request_completed)[1] == 200
		q.queue_free()
		if ok or me != _try: break
		await get_tree().create_timer(2.0).timeout
		if me != _try: return
	if me != _try: return
	if ok:
		_ws = WebSocketPeer.new()
		ok = _ws.connect_to_url(site.replace("http", "ws") + "/room") == OK
	if not ok: leave("تعذر الاتصال بالخادم. تأكد من الإنترنت")

func _poll() -> void:
	_ws.poll()
	var st := _ws.get_ready_state()
	if st == WebSocketPeer.STATE_OPEN and not _want.is_empty():
		_ws.send_text(JSON.stringify(_want))
		_want = {}
	while _ws and _ws.get_available_packet_count() > 0:
		var b := _ws.get_packet()
		if not _ws.was_string_packet():
			if b.size() > 1: _on_voice(b[0], b.slice(1))
			continue
		var m = JSON.parse_string(b.get_string_from_utf8())
		if m is Dictionary: _told(m)
	if _ws and _ws.get_ready_state() == WebSocketPeer.STATE_CLOSED: leave(WHY.get(_ws.get_close_reason(), "انقطع الاتصال بالغرفة"))

func _told(m: Dictionary) -> void:
	var id := int(m.id) if m.get("id") is float else 0
	match m.get("t", ""):
		"in":
			code = str(m.get("code", ""))
			for o in m.get("others", []): _add(int(o.id), o.me)
			changed.emit()
		"join": if m.get("me") is Dictionary: _add(id, m.me)
		"gone": _gone(id)
		"s": if m.get("x") is float: _on_state(id, m.x, int(m.get("f", 1)), str(m.get("a", "")))
		"ask": _on_ask(id, str(m.get("k", "")))
		"ans": _on_answer(id, str(m.get("k", "")), m.get("y") == true)

## Hides a player for the rest of this room. In an internet room the server is told why.
func report(id: int, why: String) -> void:
	if not players.has(id): return
	if online: _tell({"t": "report", "to": id, "why": why})
	_blocked[id] = true
	_gone(id)

func _tell(m: Dictionary) -> void:
	if _ws and _ws.get_ready_state() == WebSocketPeer.STATE_OPEN: _ws.send_text(JSON.stringify(m))

func connected() -> bool:
	if online: return code != ""
	return active and multiplayer.multiplayer_peer and multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

func leave(why := "") -> void:
	var was := active
	_try += 1
	online = false
	code = ""
	_want = {}
	_blocked.clear()
	if _ws:
		_tell({"t": "bye"})
		_ws.poll()
		_ws.close()
	_ws = null
	active = false
	hosting = false
	Mic.streaming = false
	for id in _out: _out[id].queue_free()
	_out.clear()
	players.clear()
	_udp.close()
	if was:
		if multiplayer.multiplayer_peer and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer: multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		if why != "": left.emit(why)

func search(on: bool) -> void:
	_find = on
	rooms.clear()
	_udp.close()
	if on: _udp.bind(BEACON)

func _process(d: float) -> void:
	_t += d
	if _ws: _poll()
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
	_add(multiplayer.get_remote_sender_id(), m)

func _add(id: int, m: Dictionary) -> void:
	if players.has(id) or players.size() >= MAX: return
	var item := func(k: String, cat: String, other: String) -> String:
		var v := str(m.get(k, ""))
		return v if Game.ITEMS.has(v) and Game.ITEMS[v].cat == cat else other
	players[id] = {"name": clean(m.get("name", "")), "cls": str(m.get("cls")) if Game.CLASSES.has(str(m.get("cls"))) else "warrior", "outfit": item.call("outfit", "outfit", "o_blue"), "hat": item.call("hat", "hat", "h_none"),
		"rate": clampi(int(m.rate) if m.get("rate") is int or m.get("rate") is float else 16000, 8000, 24000), "x": 640.0, "face": 1, "anim": "idle", "level": 0.0, "muted": false}
	changed.emit()

@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func _state(x: float, face: int, anim: String) -> void:
	_on_state(multiplayer.get_remote_sender_id(), x, face, anim)

func _on_state(id: int, x: float, face: int, anim: String) -> void:
	if not players.has(id) or not is_finite(x): return
	players[id].x = clampf(x, 40, 1240)
	players[id].face = 1 if face > 0 else -1
	# Only everyday moves and friend dances; couple dances stay with in-game characters.
	if anim in ["idle", "run", "wave", "laugh", "dance", "cheer", "thumb"] or (Game.ITEMS.has(anim) and Game.ITEMS[anim].cat in ["dance", "duo"]): players[id].anim = anim

func send_state(x: float, face: int, anim: String) -> void:
	if not connected() or players.is_empty(): return
	if online: _tell({"t": "s", "x": roundi(x), "f": face, "a": anim})
	else: _state.rpc(x, face, anim)

@rpc("any_peer", "call_remote", "unreliable", 2)
func _voice(b: PackedByteArray) -> void:
	_on_voice(multiplayer.get_remote_sender_id(), b)

func _on_voice(id: int, b: PackedByteArray) -> void:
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
	if not players.has(id): return
	if online: _tell({"t": "ask", "to": id, "k": kind})
	else: _ask.rpc_id(id, kind)

func answer(id: int, kind: String, yes: bool) -> void:
	if not players.has(id): return
	if online: _tell({"t": "ans", "to": id, "k": kind, "y": yes})
	else: _answer.rpc_id(id, kind, yes)

@rpc("any_peer", "call_remote", "reliable")
func _ask(kind: String) -> void:
	_on_ask(multiplayer.get_remote_sender_id(), kind)

func _on_ask(id: int, kind: String) -> void:
	if players.has(id) and not players[id].muted and Game.ITEMS.has(kind) and Game.ITEMS[kind].cat == "duo": asked.emit(id, kind)

@rpc("any_peer", "call_remote", "reliable")
func _answer(kind: String, yes: bool) -> void:
	_on_answer(multiplayer.get_remote_sender_id(), kind, yes)

func _on_answer(id: int, kind: String, yes: bool) -> void:
	if players.has(id) and Game.ITEMS.has(kind) and Game.ITEMS[kind].cat == "duo": answered.emit(id, kind, yes)
