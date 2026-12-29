extends Node
## Rule checks plus a bot that plays every stage, the boss and the minigames.
## Run: godot --headless --path . --fixed-fps 60 res://tests/play.tscn [-- class first last level]
## first and last are region numbers 0..9, so the run can be split; "war" as first plays the war mode.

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
	if OS.get_cmdline_user_args().size() < 2:
		_rules()
		await _mic()
	var a := OS.get_cmdline_user_args()
	Game.s = Game._fresh()
	Game.s.name = "اختبار"; Game.s.birth = 1995
	Game.s.cls = a[0] if a.size() > 0 else "warrior"
	Game.s.friends = {"khaled": 20}; Game.s.party = ["khaled"]
	if a.size() > 3: Game.s.lvl = int(a[3])
	if a.size() > 1 and a[1] == "war":
		await _war(a[2])
	else:
		var lo := int(a[1]) if a.size() > 1 else 0
		var hi := int(a[2]) if a.size() > 2 else 9
		for q in range(lo, hi + 1):
			var id: String = Game.REGIONS[q].id
			for st in ([1] if id == "fortress" else [1, 2, 3]): await _stage(id, st)
		if hi == 9: ok(Game.s.achv.has("boss"), "boss achievement")
	if a.size() < 2:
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
	# A save from 0.1.0 has no weapon and may hold old skins.
	var old := Game._fresh()
	old.erase("weapon"); old.stats.erase("waves"); old.inv.erase("w_pistol")
	old.name = "قديم"; old.inv.o_fire = 1; old.outfit = "o_fire"; old.done = {"forest1": 1, "cave1": 1}
	var f := FileAccess.open(Game.PATH, FileAccess.WRITE); f.store_string(JSON.stringify(old)); f.close()
	Game.s = Game._fresh(); Game.load_save()
	ok(Game.s.outfit == "o_fire" and Game.weapon() == "w_sword" and int(Game.s.stats.waves) == 0, "old save opens")
	ok(Game.count("w_pistol") == 1, "old save gets the free pistol")
	ok(Game.region_open(Game.region("cave")) and not Game.region_open(Game.region("volcano")), "old progress keeps regions open")
	for g in Game.REGIONS:
		for m in g.mobs: ok(preload("res://scripts/screens/adventure.gd").MOB.has(m), "monster exists: " + m)
	Game.s.coins = 99999
	for id in Game.ITEMS:
		if Game.ITEMS[id].cat == "weapon" and Game.ITEMS[id].price > 0: Game.buy(id)
	ok(Game.weapons().size() == 15, "own %d weapons" % Game.weapons().size())
	ok(Game.s.achv.has("arms"), "weapons achievement")
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = 22050
	var pcm := PackedByteArray(); pcm.resize(20000); w.data = pcm
	var vp := Mic.save_note(w)
	ok(vp != "" and Mic.play_file(vp, 1.5), "voice note saves and plays")
	Mic.wipe(); ok(not FileAccess.file_exists(vp), "voice notes are wiped")
	Game.s = Game._fresh()
	ok(Game.daily().size() == 3, "three daily tasks")

## Feeds a sound file through the same path as the microphone.
func _mic() -> void:
	Mic.record(load("res://assets/audio/roar.wav"))
	var top := 0.0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 700:
		await get_tree().process_frame
		top = maxf(top, Mic.level)
	var w := Mic.finish()
	ok(w != null and w.get_length() > 0.3 and w.get_length() < 1.2, "recording has sound, %.2f s" % (w.get_length() if w else 0.0))
	ok(top > 0.35, "level meter reacts, %.2f" % top)
	ok(not Mic.on, "microphone closes after recording")

func _open(n: String, a := {}) -> Screen:
	Nav.go(n, a)
	for i in 40: await get_tree().process_frame
	return get_tree().current_scene

func _stage(r: String, st: int) -> void:
	var tries := 0
	_shop()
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

## Buys the strongest weapon the bot can afford, as a player would.
func _shop() -> void:
	var dps := func(id): return Game.ITEMS[id].dmg * Game.ITEMS[id].get("n", 1) / Game.ITEMS[id].cd
	for id in Game.ITEMS:
		var it: Dictionary = Game.ITEMS[id]
		if it.cat == "weapon" and it.price > 0 and Game.count(id) == 0 and it.price <= Game.s.coins and dps.call(id) > dps.call(Game.weapon()) * 1.15:
			Game.buy(id)
			Game.s.weapon = id
			print("  bought ", id, ", coins left ", Game.s.coins)
	if Game.count("potion") < 3 and Game.s.coins > 100: Game.buy("potion")

func _war(r: String) -> void:
	if OS.get_cmdline_user_args().size() > 4: Game.s.coins = int(OS.get_cmdline_user_args()[4])
	_shop()
	var g = await _open("adventure", {"region": r, "war": true})
	g.pad.set_process(false)
	var f := 0
	var seen := false
	while not g.over and f < 60 * 420:
		f += 1
		seen = seen or g.boss != null
		if f % 900 == 0: g.battle_cry()
		if f % 600 == 0:
			for w in g.pad.btns: g.pad.btns[w].cd = 0
		for id in g.pad.btns: g.pad.btns[id].cd = maxf(0, g.pad.btns[id].cd - 1 / 60.0)
		_bot(g, g.pad)
		await get_tree().process_frame
	ok(g.wave >= 5 and seen, "war %s: wave %d after %ds, boss seen %s, %d kills, over %s" % [r, g.wave, f / 60, seen, g.kills, g.over])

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
	elif near and absf(near.position.x - g.pos.x) < (300 if Game.ITEMS[g.wid].kind != "melee" else 100):
		g.pl.face = 1 if near.position.x > g.pos.x else -1
		pad.dir = 0.0
		for k in ["attack", "skill"]: pad._fire(k)
	elif g.kills < g.need and g.pos.x > g.length - 150 and near: pad.dir = signf(near.position.x - g.pos.x)
	elif g.war and near: pad.dir = signf(near.position.x - g.pos.x)
	if g.war:      # jump over shots, as a player would
		for q in g.eshots:
			if g.on_floor and absf(q.p.x - g.pos.x) < 110 and signf(q.v.x) == signf(g.pos.x - q.p.x) and q.p.y > g.pos.y - 90: pad._fire("jump")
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
