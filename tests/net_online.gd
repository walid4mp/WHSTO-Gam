extends Node
## Two copies meet in an internet room through a local relay (cd server && PORT=18778 node server.js):
## godot --headless --path . res://tests/net_online.tscn -- host <file>     and     -- join <file>

var fails := 0
func ok(c: bool, t: String) -> void:
	print(("PASS  " if c else "FAIL  ") + t)
	if not c: fails += 1

func until(f: Callable, secs := 10.0) -> bool:
	for i in int(secs * 10):
		if f.call(): return true
		await get_tree().create_timer(0.1).timeout
	return f.call()

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var host: bool = a[0] == "host"
	Game.s = Game._fresh()
	Game.s.name = "المضيف" if host else "0555123456"
	Game.s.cls = "warrior" if host else "mage"
	Game.s.outfit = "o_royal"
	Game.s.birth = 0
	ok(not Net.can_online(), "a guest without a birth year cannot go online")
	Game.s.birth = 1995
	ok(Net.can_online(), "an adult can")
	Net.site = "http://127.0.0.1:18778"
	Net.answered.connect(func(_id, k, y): if y: set_meta("yes", k))
	Net.asked.connect(func(id, k): Net.answer(id, k, true))
	var why := [""]
	Net.left.connect(func(w): why[0] = w)
	if host:
		Net.go_online()
		ok(await until(func(): return Net.code.length() == 6), "room opens with a code")
		FileAccess.open(a[1], FileAccess.WRITE).store_string(Net.code)
	else:
		Net.go_online("ZZZZZZ")
		ok(await until(func(): return why[0] != ""), "a wrong code is refused: " + why[0])
		ok(why[0] == Net.WHY.none and not Net.active, "with the right reason")
		await until(func(): return FileAccess.file_exists(a[1]) and FileAccess.get_file_as_string(a[1]).length() == 6)
		Net.go_online(FileAccess.get_file_as_string(a[1]).to_lower())
	ok(await until(func(): return Net.players.size() == 1), "sees the other player")
	if Net.players.is_empty(): get_tree().quit(1); return
	var id: int = Net.players.keys()[0]
	var p: Dictionary = Net.players[id]
	ok(p.cls == ("mage" if host else "warrior") and p.outfit == "o_royal" and p.rate == Mic.voice_rate(), "look arrives")
	ok(p.name == ("لاعب" if host else "المضيف"), "a phone number as a name is hidden: " + p.name)
	Mic.start(load("res://assets/audio/roar.wav"))
	Mic.streaming = true
	var top := 0.0
	var bad := false
	for i in 30:
		Net.send_state(700.0 if host else 300.0, 1, "l_kiss" if i < 5 else "dance")
		if i == 10: Net.ask(id, "x_five" if host else "l_hug")
		await get_tree().create_timer(0.1).timeout
		bad = bad or p.anim.begins_with("l_")
		top = maxf(top, p.level)
	ok(p.anim == "dance" and absf(p.x - (300 if host else 700)) < 1, "moves arrive")
	ok(not bad, "couple moves are refused between real players")
	ok(top > 0.15, "live voice arrives, level %.2f" % top)
	ok(get_meta("yes", "") == ("x_five" if host else ""), "friend dances only")
	if host:
		Net.report(id, "abuse")
		Net.send_state(1, 1, "idle")
		await get_tree().create_timer(0.5).timeout
		ok(Net.players.is_empty(), "a reported player stays hidden")
	else: await get_tree().create_timer(2.0).timeout
	Net.leave()
	ok(not Net.active and Net.code == "", "leaving works")
	print("FAILS ", fails)
	get_tree().quit(fails)
