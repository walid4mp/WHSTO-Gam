extends Screen
## Requests of the characters: a short story, a goal somewhere in the world, and a reward.

func build() -> void:
	bg("plaza", 0.4)
	header("طلبات الأصدقاء")
	label(root, Rect2(30, 64, 1220, 30), "أنجزت %d من %d طلباً   •   كل شخصية لها قصة من 6 طلبات" % [Game.contracts_done(), Quests.CHAIN.size() * 6], 18, "#ffe9a8")
	var g := grid(root, Rect2(30, 100, 1220, 464), 2, 12)
	var who := Quests.CHAIN.keys()
	who.sort_custom(func(a, b): return int(Game.contract(a).get("ready", false)) > int(Game.contract(b).get("ready", false)))
	for id in who: _card(g, id)

func _card(g: Control, id: String) -> void:
	var c := Game.contract(id)
	var done := c.is_empty()
	var p := row(g, Vector2(604, 178), false, "#24602ff0" if not done and c.ready else "#1c2858f0")
	avatar(p, Vector2(510, 12), id, 82)
	label(p, Rect2(500, 96, 102, 30), npc_name(id), 19, "#ffd77a")
	if done:
		var blocked: bool = Game.s.blocked.has(id)
		label(p, Rect2(20, 30, 470, 110), "محظور: طلباته متوقفة" if blocked else "أنجزت كل الطلبات. شكراً يا بطل!", 22, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
		return
	label(p, Rect2(500, 126, 102, 26), "%d / %d" % [c.i + 1, Quests.CHAIN[id].size()], 16, "#cdd6ff")
	var q: Array = c.q
	rlabel(p, Rect2(16, 4, 478, 60), q[4], 18, "#ffffff", true)
	rlabel(p, Rect2(16, 66, 478, 30), Quests.goal_line(q), 18, "#8affc8")
	bar(p, Rect2(210, 102, 284, 18), c.n / float(q[3]), "#35e06f" if c.ready else "#35c9ff")
	label(p, Rect2(130, 98, 76, 26), "%d / %d" % [c.n, q[3]], 16, "#cdd6ff")
	coin(p, Vector2(480, 148), 11)
	rlabel(p, Rect2(400, 130, 64, 36), str(c.coins), 18, "#ffd77a")
	img(p, Rect2(362, 134, 28, 28), "props/p_gem.webp")
	rlabel(p, Rect2(310, 130, 46, 36), str(c.gems), 18, "#7fe8ff")
	var b := btn(p, Rect2(12, 128, 210, 44), "استلم" if c.ready else "انطلق", "gold" if c.ready else "blue", _claim.bind(id) if c.ready else _travel.bind(q), "gift" if c.ready else "map", 19)
	b.mouse_filter = MOUSE_FILTER_PASS

func _claim(id: String) -> void:
	if not Game.claim_contract(id): return
	rebuild()
	Snd.sfx("jackpot")
	burst(Vector2(640, 260), ["#ffc83a", "#ff5fa8", "#3aa0ff", "#35e06f"], 44)
	toast(["شكراً! كنت أعرف أنني أستطيع الاعتماد عليك", "رائع! لدي حكاية أخرى إن كان عندك وقت"].pick_random(), "smile")

## Opens the right road, or says what is still missing.
func _travel(q: Array) -> void:
	var g: Dictionary
	if q[2] != "": g = Game.region(q[2])
	else:
		for r in Game.REGIONS:
			if r.mobs.has(q[1]) and (g.is_empty() or Game.region_open(r)): g = r
	if not Game.region_open(g):
		toast("أكمل %d مراحل لفتح %s" % [g.need, g.name], "lock")
		return
	var st := 1
	if q[0] == "boss":
		st = 3
		if not Game.s.done.has(g.id + "2"):
			toast("أكمل المرحلتين الأوليين في %s أولاً" % g.name, "lock")
			Nav.go("world_map", {"page": int(Game.REGIONS.find(g) > 9)})
			return
	Nav.go("adventure", {"region": g.id, "war": true} if q[0] == "war" else {"region": g.id, "stage": st})
