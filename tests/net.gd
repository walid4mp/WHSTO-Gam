extends Node
## Two copies of the game on one computer share a Wi-Fi room. Run both at the same time:
## godot --headless --path . res://tests/net.tscn -- host     and     -- join

var fails := 0
func ok(c: bool, t: String) -> void:
	print(("PASS  " if c else "FAIL  ") + t)
	if not c: fails += 1

func _ready() -> void:
	var host: bool = OS.get_cmdline_user_args()[0] == "host"
	Game.s = Game._fresh()
	Game.s.name = "المضيف" if host else "0555123456"
	Game.s.cls = "warrior" if host else "mage"
	Game.s.outfit = "o_royal"
	Net.asked.connect(func(id, k): Net.answer(id, k, true))
	var yes := [""]
	Net.answered.connect(func(_id, k, y): if y: yes[0] = k)
	if host: ok(Net.host(), "room opens")
	else:
		Net.search(true)
		await get_tree().create_timer(2.5).timeout
		print("INFO  rooms found by broadcast: ", Net.rooms.size())
		ok(Net.join("127.0.0.1"), "joining")
	for i in 100:
		await get_tree().create_timer(0.1).timeout
		if not Net.players.is_empty(): break
	ok(Net.players.size() == 1, "sees the other player")
	if Net.players.is_empty(): get_tree().quit(1); return
	var id: int = Net.players.keys()[0]
	var p: Dictionary = Net.players[id]
	ok(p.cls == ("mage" if host else "warrior") and p.outfit == "o_royal", "look arrives")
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
	if host: ok(yes[0] == "x_five", "friend dance is accepted")
	else: ok(yes[0] == "", "a couple dance cannot be asked")
	if host:
		await get_tree().create_timer(3.0).timeout
		ok(Net.players.is_empty(), "leaving is noticed")
	Net.leave()
	print("FAILS ", fails)
	get_tree().quit(fails)
