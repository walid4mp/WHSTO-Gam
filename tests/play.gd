extends Node
## Rule checks plus a bot that plays every stage, the boss and the minigames.
## Run: godot --headless --path . --fixed-fps 60 res://tests/play.tscn [-- class first last level]
## first and last are region numbers 0..15, so the run can be split; "war" as first plays the war mode.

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
		await _rules()
		await _mic()
	var a := OS.get_cmdline_user_args()
	Game.s = Game._fresh()
	Game.s.name = "اختبار"; Game.s.birth = 1995
	Game.s.cls = a[0] if a.size() > 0 else "warrior"
	Game.s.friends = {"khaled": 20}; Game.s.party = ["khaled"]
	# Open requests, so roads also hold cages (odd classes) or things to gather (the others).
	var far: Array = [3, 3, 4, 4, 0] if Game.s.cls in ["mage", "archer"] else [2, 4, 3, 1, 4]
	for i in 5: Game.s.contracts[["sara", "khaled", "zaki", "reem", "nini"][i]] = {"i": far[i], "n": 0}
	if a.size() > 3: Game.s.lvl = int(a[3])
	if a.size() > 1 and a[1] == "loop":
		await _loop()
	elif a.size() > 1 and a[1] == "war":
		await _war(a[2])
	else:
		var lo := int(a[1]) if a.size() > 1 else 0
		var hi := int(a[2]) if a.size() > 2 else Game.REGIONS.size() - 1
		for q in range(lo, hi + 1):
			var id: String = Game.REGIONS[q].id
			for st in ([1] if id == "fortress" else [1, 2, 3]): await _stage(id, st)
		if lo <= 9 and hi >= 9: ok(Game.s.achv.has("boss"), "boss achievement")
	if a.size() < 2:
		for g in ["race", "dance", "jump", "pie"]: await _mini(g)
	for p in keep:
		var f := FileAccess.open(p, FileAccess.WRITE); f.store_string(keep[p])
	print("  rescued %d, gathered %d, side goals %d, traps passed %d" % [Game.s.stats.rescue, Game.s.stats.gather, Game.goals_done(), Game.s.stats.trap])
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
	Game.s.coins = 99999; Game.s.gems = 999
	for id in Game.ITEMS:
		if Game.ITEMS[id].cat == "weapon" and Game.ITEMS[id].price > 0: Game.buy(id)
	ok(Game.weapons().size() == 27, "own %d weapons" % Game.weapons().size())
	ok(Game.s.achv.has("arms"), "weapons achievement")
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = 22050
	var pcm := PackedByteArray(); pcm.resize(20000); w.data = pcm
	var vp := Mic.save_note(w)
	ok(vp != "" and Mic.play_file(vp, 1.5), "voice note saves and plays")
	Mic.wipe(); ok(not FileAccess.file_exists(vp), "voice notes are wiped")
	Game.s = Game._fresh()
	ok(Game.daily().size() == 5, "five daily tasks")
	_economy()
	_quests()
	await _ads()

func _economy() -> void:
	Game.s = Game._fresh()
	ok(not Game.buy("w_plasma"), "a gem item needs gems")
	Game.s.gems = 100; var c: int = Game.s.coins
	ok(Game.buy("w_plasma") and Game.s.gems == 0 and Game.s.coins == c, "a gem item costs gems only")
	for k in Game.WHEELS:
		var sum := 0
		for p in Game.WHEELS[k].prizes: sum += p[3]
		ok(sum == 100, "chances of the %s wheel add up to 100" % k)
	ok(Game.free_spin() and not Game.spin("gold").is_empty() and not Game.free_spin(), "one free spin a day")
	Game.s.coins = 0; Game.s.gems = 0
	ok(Game.spin("gold").is_empty() and Game.spin("gem").is_empty(), "no spin without currency")
	Game.s.gems = 10 * 19 + 10
	var rare := 0
	for i in 20:
		if Game.spin("gem", 0.0)[0] == 6: rare += 1
	ok(rare == 1 and Game.s.gems == 0 and Game.s.wheel.pity == 0, "a rare prize is certain on spin 20")
	for id in Game.RARE: Game.s.inv[id] = 1
	Game.s.gems = 10; Game.s.coins = 0
	Game.spin("gem", 95.0)
	ok(Game.s.coins == 3000, "a repeated rare prize becomes gold")
	var hits := {}
	Game.s.coins = 200 * 4000
	for i in 4000:
		var q := Game.spin("gold")
		hits[q[0]] = hits.get(q[0], 0) + 1
	ok(range(8).all(func(i): return absf(hits.get(i, 0) / 40.0 - Game.WHEELS.gold.prizes[i][3]) < 3.0), "4000 real spins match the shown chances")
	Game.s = Game._fresh()
	Game.s.stats.kill = 30
	ok(Game.mission("kill").ready and Game.claim_mission("kill") and not Game.claim_mission("kill") and Game.s.coins == 400 and Game.s.gems == 22, "a mission pays once per step")
	for k in Game.MISSIONS:
		Game.mission_value(k)
		ok(not k in ["dates", "love"], "mission has a value: " + k)
	ok(Game.swap_gems() and Game.s.coins == 800, "gems to gold")
	Game.s.coins = 5000
	ok(Game.swap_coins() and Game.swap_coins() and not Game.swap_coins(), "gold to gems twice a day")
	for i in 60:
		var a := Game.random_args(true, false)
		if not Game.region_open(Game.region(a.region)): ok(false, "random play stays in open regions")
	for id in Game.ITEMS:
		var it: Dictionary = Game.ITEMS[id]
		if it.cat == "outfit" and it.has("skin"): ok(ResourceLoader.exists("res://assets/outfits/o_%s.webp" % it.skin), "art: " + id)
		if it.cat == "weapon": ok(ResourceLoader.exists("res://assets/weapons/%s.webp" % id) and ResourceLoader.exists("res://assets/audio/%s.wav" % it.get("snd", "slash")), "art and sound: " + id)
		if it.cat in ["duo", "love"]: ok(Duo.GAP.has(id), "dance: " + id)
	var worst := 0.0
	for i in 200:
		var v := i / 100.0 - 1.0
		worst = maxf(worst, absf(Mic.expand(Mic.squeeze(v)) - v))
	ok(worst < 0.03, "voice packing keeps the signal, error %.3f" % worst)

## Side goals, requests, weekly missions and daily gifts.
func _quests() -> void:
	Game.s = Game._fresh()
	Game.s.name = "اختبار"
	var kinds := {}
	for g in Game.REGIONS:
		for st in ([1] if g.id == "fortress" else [1, 2, 3]):
			var a := Quests.goals(g.id, st)
			if a.size() != 3 or a != Quests.goals(g.id, st) or a[0][0] == a[1][0] or a[1][0] == a[2][0] or a[0][0] == a[2][0]: ok(false, "three fixed goals: %s%d" % [g.id, st])
			for q in a: kinds[q[0]] = Quests.goal_text(q)
	ok(kinds.size() == 9, "all goal kinds are used: %d" % kinds.size())
	var c: int = Game.s.coins
	Game.s.gems = 10
	ok(Game.finish_goals("forest1", [true, false, true]) == 2 and Game.s.gems == 14 and Game.s.coins == c, "goals pay gems once")
	ok(Game.finish_goals("forest1", [true, true, false]) == 1 and Game.s.coins == c + 200 and Game.s.gems == 16, "the last goal adds gold")
	ok(Game.finish_goals("forest1", [true, true, true]) == 0 and Game.s.gems == 16 and Game.goals_done() == 3, "no second payment")
	ok(not Game.claim_contract("sara"), "an open request cannot be claimed")
	ok(not Game.contract_hit("gather", "herb", "desert"), "wrong place does not count")
	for i in 4: Game.contract_hit("gather", "herb", "forest")
	ok(Game.contract("sara").ready and Game.claim_contract("sara") and not Game.claim_contract("sara") and Game.contract("sara").i == 1, "a request pays once and opens the next")
	Game.contract_hit("war", "", "city", 3)
	Game.s.contracts.zaki = {"i": 2, "n": 0}
	Game.contract_hit("war", "", "city", 3); Game.contract_hit("war", "", "city", 2)
	ok(Game.contract("zaki").n == 3, "waves keep the best, not the sum")
	Game.s.contracts.sara = {"i": 2, "n": 0}; Game.block("reem")
	ok(Game.contract("reem").is_empty() and Game.contract("sara").i == 3, "a blocked character neither asks nor appears")
	for w in Quests.CHAIN:
		for q in Quests.CHAIN[w]:
			var fine: bool = Quests.goal_line(q) != ""
			if q[0] == "hunt": fine = Quests.MOB_NAME.has(q[1]) and Game.REGIONS.any(func(r): return r.mobs.has(q[1]))
			if q[0] == "gather": fine = Quests.ITEM.has(q[1]) and ResourceLoader.exists("res://assets/props/p_%s.webp" % q[1])
			if q[0] == "rescue": fine = Game.NPC.has(q[1]) and q[1] != w
			if not fine: ok(false, "request: %s %s" % [w, q])
	ok(Game.week().size() == 5 and Game.week() == Game.week(), "five weekly missions")
	var k: String = Game.week()[0]
	ok(not Game.claim_week(k), "weekly mission is not free")
	Game.task(k, Game.WEEK[k][1])
	ok(Game.claim_week(k) and not Game.claim_week(k), "weekly mission pays once")
	ok(Game.take_gift() == ["coin", 100] and Game.take_gift().is_empty(), "one gift a day")
	Game.s.gift.day = "2020-01-01"
	ok(Game.take_gift() == ["gem", 3], "a missed day keeps the place")
	for g in Game.REGIONS:
		for f in ["sky", "far", "mid", "gnd"]: if not ResourceLoader.exists("res://assets/stage/%s_%s.webp" % [f, g.id]): ok(false, "art of " + g.id)
		for m in [["amb_" + g.id, "ogg"], [g.get("music", "battle"), "ogg"]]: if not ResourceLoader.exists("res://assets/audio/%s.%s" % m): ok(false, "sound %s" % [m])

func _ads() -> void:
	Game.s = Game._fresh()
	Game.s.birth = 1995
	ok(not Ads.can("gold") and not await Ads.watch("gold"), "no ad, no reward")
	var c: int = Game.s.coins
	Ads.fake = 0
	ok(not await Ads.watch("gold") and Game.s.coins == c and Ads.left("gold") == 5, "closing early gives nothing")
	Ads.fake = 1
	var n := 0
	for i in 9: if await Ads.watch("gold"): n += 1
	ok(n == 5 and Game.s.coins == c + 750, "the daily cap holds")
	Game.s.coins = 0; Game.s.wheel.day = Game.today()
	ok(Game.spin("gold").is_empty() and not Game.spin("gold", 0.0, true).is_empty(), "an ad spin costs nothing")
	Ads.fake = -1
	Ads._rounds = 99; Ads._last = -9999.0
	ok(not Ads.due(), "beginners see no full-screen ad")
	Game.s.lvl = 5; ok(Ads.due(), "an adult after four rounds may")
	Game.s.birth = int(Time.get_date_dict_from_system().year) - 14
	ok(not Ads.due(), "minors never")
	Ads._rounds = 0
	Game.s.birth = 1995
	for k in ["double", "revive"]: ok(Ads.left(k) == 6, "offer is fresh: " + k)
	Ads.fake = 1
	var g = await _open("adventure", {"region": "forest", "stage": 1})
	g.hp = 0.0; g._lose()
	await get_tree().create_timer(1.6).timeout
	var press := func(txt): for b in g.find_children("*", "Button", true, false): if b.text == txt: b.pressed.emit(); return true; return false
	ok(press.call("شاهد وأكمل"), "a second chance is offered")
	for i in 20: await get_tree().process_frame
	ok(not g.over and g.hp == g.mhp and Ads.left("revive") == 5, "the player stands up again")
	g.hp = 0.0; g._lose()
	await get_tree().create_timer(1.6).timeout
	ok(not press.call("شاهد وأكمل") and Ads.left("revive") == 5, "only one second chance in a round")
	Ads.fake = -1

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
	while tries < (int(OS.get_environment("TRIES")) if OS.has_environment("TRIES") else 3):
		tries += 1
		var g = await _open("adventure", {"region": r, "stage": st})
		g._set_auto(true)
		var f := 0
		while not g.over and f < 60 * 150:
			f += 1
			if OS.has_environment("TRACE") and f % 12 == 0: print("T %d x %d y %d dir %.0f hp %d foes %s traps %s" % [f, g.pos.x, g.pos.y, g.pad.dir, g.hp, g.foes.filter(func(q): return absf(q.position.x - g.pos.x) < 400).map(func(q): return [q.kind, int(q.position.x), int(q.position.y)]), g.traps.filter(func(q): return absf(q.x - g.pos.x) < 200).map(func(q): return [q.k, int(q.x)])])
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
		if it.cat == "weapon" and it.price > 0 and it.get("cur", "") == "" and Game.count(id) == 0 and it.price <= Game.s.coins and dps.call(id) > dps.call(Game.weapon()) * 1.15:
			Game.buy(id)
			Game.s.weapon = id
			print("  bought ", id, ", coins left ", Game.s.coins)
	if Game.count("potion") < 3 and Game.s.coins > 100: Game.buy("potion")

## Random play must carry on by itself from round to round.
func _loop() -> void:
	Game.s.lvl = 14
	Game.s.done = {"forest1": 1, "forest2": 1, "forest3": 1, "desert1": 1, "desert2": 1}
	var g = await _open("adventure", Game.random_args(true, true))
	var rounds := 1
	for i in 60 * 900:
		await get_tree().process_frame
		var now = get_tree().current_scene
		if now and now != g and Nav.current == "adventure":
			g = now
			rounds += 1
			print("  round %d: %s" % [rounds, Nav.args])
			if rounds == 5: break
	ok(rounds == 5, "random play went on by itself, round %d" % rounds)

func _war(r: String) -> void:
	if OS.get_cmdline_user_args().size() > 4: Game.s.coins = int(OS.get_cmdline_user_args()[4])
	_shop()
	var g = await _open("adventure", {"region": r, "war": true})
	g._set_auto(true)
	var f := 0
	var seen := false
	while not g.over and f < 60 * 420:
		f += 1
		seen = seen or g.boss != null
		if f % 900 == 0: g.battle_cry()
		if f % 600 == 0:
			for w in g.pad.btns: g.pad.btns[w].cd = 0
		await get_tree().process_frame
	ok(g.wave >= 5 and seen, "war %s: wave %d after %ds, boss seen %s, %d kills, over %s" % [r, g.wave, f / 60, seen, g.kills, g.over])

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
