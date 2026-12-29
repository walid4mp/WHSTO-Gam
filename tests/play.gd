extends Node
## Rule checks plus a bot that plays every stage, the boss and the minigames.
## Run: godot --headless --path . --fixed-fps 60 res://tests/play.tscn [-- class]

var fails := 0

func ok(c: bool, t: String) -> void:
	print(("PASS  " if c else "FAIL  ") + t)
	if not c: fails += 1

func _ready() -> void:
	get_parent().remove_child.call_deferred(self)
	await get_tree().process_frame
	Game.get_tree().root.add_child.call_deferred(self)
	await tree_entered
	var keep := {}
	for p in [Game.PATH]:
		if FileAccess.file_exists(p): keep[p] = FileAccess.get_file_as_string(p)
	_rules()
	var a := OS.get_cmdline_user_args()
	Game.s = Game._fresh()
	Game.s.name = "اختبار"; Game.s.birth = 1995
	Game.s.cls = a[0] if a.size() > 0 else "warrior"
	Game.s.friends = {"khaled": 20}; Game.s.party = ["khaled"]
	for r in ["forest", "desert", "ice", "cave"]:
		for st in [1, 2]: await _stage(r, st)
	await _stage("fortress", 1)
	ok(Game.s.achv.has("boss"), "boss achievement")
	for g in ["race", "dance", "jump", "pie"]: await _mini(g)
	for p in keep:
		var f := FileAccess.open(p, FileAccess.WRITE); f.store_string(keep[p])
	print("FAILS ", fails)
	get_tree().quit(fails)

func _rules() -> void:
	var y := int(Time.get_date_dict_from_system().year)
	Game.s = Game._fresh()
	ok(not Game.is_adult(), "guest is not treated as adult")
	Game.s.birth = y - 18; ok(not Game.is_adult(), "18 this year, birthday unknown: locked")
	Game.s.birth = y - 19; ok(Game.is_adult(), "19 this year: adult")
	ok(not Game.romance_on(), "romance is off by default")
	Game.s.settings.romance = true; Game.s.birth = y - 14
	ok(not Game.romance_on(), "a minor cannot enable romance")
	for k in Game.NPC: ok(Game.NPC[k].age >= 21, "character is adult: " + k)
	ok(Game.check_message("رقمي 0555123456") != "", "phone number blocked")
	ok(Game.check_message("رقمي ٠٥٥٥١٢٣٤٥٦") != "", "arabic digits blocked")
	ok(Game.check_message("a@b.com") != "", "e-mail blocked")
	ok(Game.check_message("هيا نلعب معاً") == "", "normal message allowed")
	var c: int = Game.s.coins
	ok(not Game.buy("h_wings") and Game.s.coins == c, "cannot buy without coins")
	ok(Game.buy("flower") and Game.s.coins == c - 80 and Game.count("flower") == 2, "buy a gift")
	Game.add_friend("sara"); Game.s.love.partner = "sara"; Game.s.party = ["sara"]; Game.s.best = "sara"
	Game.block("sara")
	ok(Game.s.love.partner == "" and Game.s.party.is_empty() and Game.s.best == "" and not Game.is_friend("sara"), "block ends every tie")
	Game.s.name = "حفظ"; Game.s.coins = 777; Game.save()
	Game.s = Game._fresh(); Game.load_save()
	ok(Game.s.coins == 777 and Game.s.name == "حفظ" and Game.s.blocked.has("sara"), "save and load")
	ok(Game.daily().size() == 3, "three daily tasks")

func _open(n: String, a := {}) -> Screen:
	Nav.go(n, a)
	for i in 40: await get_tree().process_frame
	return get_tree().current_scene

func _stage(r: String, st: int) -> void:
	var tries := 0
	while tries < 3:
		tries += 1
		var g = await _open("adventure", {"region": r, "stage": st})
		var pad: Pad = g.pad
		pad.set_process(false)
		var f := 0
		while not g.over and f < 60 * 200:
			f += 1
			for id in pad.btns: pad.btns[id].cd = maxf(0, pad.btns[id].cd - 1 / 60.0)
			_bot(g, pad)
			await get_tree().process_frame
		if g.over and g.hp > 0:
			ok(true, "%s-%d won in %ds, hp %d%%, try %d, lvl %d" % [r, st, f / 60, int(g.hp / g.mhp * 100), tries, Game.s.lvl])
			for i in 110: await get_tree().process_frame
			return
		print("  lost %s-%d after %ds: x %d of %d, y %d, kills %d/%d, hp %d, lvl %d" % [r, st, f / 60, g.pos.x, g.length, g.pos.y, g.kills, g.need, g.hp, Game.s.lvl])
		for i in 90: await get_tree().process_frame
	ok(false, "%s-%d not won" % [r, st])

func _bot(g, pad: Pad) -> void:
	var near = null
	for f in g.foes:
		if absf(f.position.y - g.pos.y) < 240 and (near == null or absf(f.position.x - g.pos.x) < absf(near.position.x - g.pos.x)): near = f
	pad.dir = 1.0
	if g.boss and near:
		var dx: float = near.position.x - g.pos.x
		pad.dir = signf(dx) if absf(dx) > 175 else (0.0 if absf(dx) > 120 else -signf(dx))
		for z in g.zones:
			if absf(z.x - g.pos.x) < z.w + 40: pad.dir = signf(g.pos.x - z.x) if g.pos.x != z.x else 1.0
		for w in g.waves:
			if absf(w.x - g.pos.x) < 95 and signf(w.v) == signf(g.pos.x - w.x) and g.on_floor: pad._fire("jump")
		if absf(dx) < 250 and g.zones.is_empty():
			g.pl.face = 1 if dx > 0 else -1
			for k in ["star", "skill", "attack"]: pad._fire(k)
	elif near and absf(near.position.x - g.pos.x) < (300 if Game.CLASSES[Game.s.cls].ranged else 100):
		g.pl.face = 1 if near.position.x > g.pos.x else -1
		pad.dir = 0.0
		for k in ["attack", "skill"]: pad._fire(k)
	elif g.kills < g.need and g.pos.x > g.length - 150 and near: pad.dir = signf(near.position.x - g.pos.x)
	if g.hp < g.mhp * 0.4: pad._fire("potion")
	if pad.dir != 0 and not g.boss:
		var ahead: float = g.pos.x + pad.dir * 46
		if g.on_floor and g._floor_at(ahead, g.GY, g.GY) == INF: pad._fire("jump")
		elif not g.on_floor and g.vel.y > 120 and g._floor_at(g.pos.x, g.GY, g.GY) == INF: pad._fire("jump")

func _mini(n: String) -> void:
	var g = await _open(n)
	var f := 0
	while Game.s.score.get(n, 0) == 0 and f < 60 * 60:
		f += 1
		match n:
			"race":
				if f % 9 == 0: g._tap("attack")
				var m = g._me()
				for p in g.peel:
					if p.lane == 3 and p.x - m.x > 0 and p.x - m.x < 60: g._tap("jump")
			"dance":
				for q in g.notes:
					if not q.hit and absf(q.t - g.t) < 0.05: g._hit(q.l)
			"jump":
				g.pad.set_process(false)
				var best = null
				var apex: float = g.p.y - (g.v.y * g.v.y / 3300.0 if g.v.y < 0 else 0.0)
				for q in g.plats:
					if not q.dead and q.y > apex + 12 and (best == null or q.y < best.y): best = q
				if f > 60 * 25: best = null
				g.pad.dir = 0.0 if best == null else clampf((best.x - g.p.x) / 40.0, -1, 1)
				if f > 60 * 25: g.pad.dir = 1.0 if g.p.x < 640 else -1.0
				if f > 60 * 35: g.p.y = 1e6
			"pie":
				if f % 25 == 0:
					for s in g.spots:
						if s.a and not s.hit and not s.love and s.up > 0.6:
							var e := InputEventScreenTouch.new()
							e.pressed = true
							e.position = g.root.global_position + s.hold.position + s.hold.size / 2
							g._input(e)
							break
		await get_tree().process_frame
	ok(Game.s.score.get(n, 0) > 0, "%s finished, score %d" % [n, Game.s.score.get(n, 0)])
	for i in 30: await get_tree().process_frame
