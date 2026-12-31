extends Node
## Opens every screen with a sample profile and saves screenshots.
## Run: godot --path . res://tests/shots.tscn -- <output folder> [screen ...]

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0] if a.size() > 0 else "user://shots"
	var only := a.slice(1)
	DirAccess.make_dir_recursive_absolute(out)
	get_parent().remove_child.call_deferred(self)
	await get_tree().process_frame
	Game.get_tree().root.add_child.call_deferred(self)
	await tree_entered
	Game.s = Game._fresh()
	var s := Game.s
	s.name = "وليد"; s.birth = 1998; s.coins = 2685; s.lvl = 5; s.xp = 120
	s.friends = {"sara": 72, "khaled": 40, "zaki": 25}; s.requests = ["nini"]; s.best = "khaled"; s.party = ["sara", "khaled"]
	s.inv.merge({"o_royal": 1, "h_crown": 1, "h_wings": 1, "d_robot": 1, "cake": 2, "o_ninja": 1, "o_galaxy": 1, "o_knight": 1, "w_rifle": 1, "w_rocket": 1, "w_fire": 1, "w_laser": 1, "w_axe": 1}); s.hat = "h_crown"
	s.done = {"forest1": 3, "forest2": 2, "desert1": 1, "desert2": 1, "ice1": 1, "ice2": 2, "cave1": 1, "cave2": 1}
	for g in Game.REGIONS.slice(5, 15): for i in 3: s.done[g.id + str(i + 1)] = 1 + (i + g.id.length()) % 3
	s.done.merge({"fortress1": 2})
	s.goals = {"jungle1": 7, "jungle2": 3, "sea1": 5, "pirate1": 1, "forest1": 7}
	s.contracts = {"sara": {"i": 3, "n": 6}, "khaled": {"i": 4, "n": 0}, "zaki": {"i": 1, "n": 2}, "reem": {"i": 4, "n": 2}}
	s.achv = ["first", "social"]; s.settings.romance = true; s.love.pref = "all"
	var jobs := [["splash", {}], ["login", {}], ["character_select", {}], ["main_menu", {}], ["world_map", {}], ["lobby", {}], ["friends", {}], ["chat", {"id": "sara"}], ["chat", {"id": "group"}, "chat_group"], ["love", {}], ["store", {}], ["inventory", {}], ["profile", {}], ["settings", {}], ["events", {}], ["minigames", {}], ["place", {"id": "plaza"}], ["place", {"id": "cafe"}, "place_cafe"],
		["adventure", {"region": "forest", "stage": 1}], ["adventure", {"region": "ice", "stage": 2}, "adventure_ice"], ["adventure", {"region": "fortress", "stage": 1}, "boss"], ["adventure", {"region": "forest", "war": true}, "war"], ["store", {"tab": 1}, "store_skins"], ["world_map", {"tab": 1}, "map_war"], ["adventure", {"region": "volcano", "stage": 3}, "boss_dragon"], ["adventure", {"region": "city", "war": true}, "fight_rifle"], ["adventure", {"region": "desert", "war": true}, "fight_rocket"], ["adventure", {"region": "grave", "war": true}, "fight_fire"], ["adventure", {"region": "grave", "stage": 3}, "boss_ghost"], ["chat", {"id": "sara"}, "chat_voice"], ["events", {}, "skins"], ["events", {}, "skins2"], ["wheel", {}], ["missions", {}], ["gems", {}], ["random", {}], ["room", {}], ["room", {"in": 1}, "room_in"], ["events", {}, "skins3"], ["events", {}, "dances"], ["store", {"tab": 0}, "store_guns"], ["store", {"tab": 4}, "store_duo"], ["place", {"id": "party"}, "duo_friend"], ["date", {"id": "garden"}, "duo_love"], ["adventure", {"region": "forest", "stage": 2}, "road_cave"], ["adventure", {"region": "volcano", "stage": 1}, "road_maze"], ["adventure", {"region": "city", "stage": 1}, "road_saw"], ["adventure", {"region": "volcano", "stage": 2}, "road_fire"], ["world_map", {"page": 1}, "map_far"], ["quests", {}], ["gift", {}], ["adventure", {"region": "jungle", "stage": 1}, "road_jungle"], ["adventure", {"region": "sea", "stage": 1}, "road_sea"], ["adventure", {"region": "pirate", "stage": 1}, "road_pirate"], ["adventure", {"region": "candy", "stage": 1}, "road_candy"], ["adventure", {"region": "mine", "stage": 1}, "road_mine"], ["adventure", {"region": "space", "stage": 1}, "road_space"], ["adventure", {"region": "sea", "stage": 3}, "boss_sea"], ["adventure", {"region": "pirate", "stage": 3}, "boss_pirate"], ["adventure", {"region": "candy", "stage": 3}, "boss_candy"], ["adventure", {"region": "space", "stage": 3}, "boss_space"], ["adventure", {"region": "jungle", "stage": 3}, "boss_jungle"], ["adventure", {"region": "mine", "stage": 3}, "boss_mine"], ["adventure", {"region": "candy", "stage": 3}, "road_cage"], ["adventure", {"region": "sea", "stage": 1}, "road_win"], ["settings", {}, "set_privacy"], ["settings", {}, "set_about"], ["missions", {}, "missions_week"], ["race", {}], ["dance", {}], ["jump", {}], ["pie", {}], ["date", {"id": "beach"}], ["date", {"id": "restaurant"}, "date_restaurant"], ["love", {}, "love_couple"]]
	for j in jobs:
		var n: String = j[2] if j.size() > 2 else j[0]
		if not only.is_empty() and not only.has(n): continue
		Ads.fake = 1 if n in ["gems", "wheel", "road_win"] else -1
		if n in ["date", "date_restaurant", "love_couple", "duo_love", "store_duo"]:
			s.love.partner = "sara"; s.love.since = int(Time.get_unix_time_from_system()) - 86400 * 4; s.love.memories = ["بداية القصة", "موعد على الشاطئ"]
		# Skips drawing while waiting (slow without a GPU); needs --fixed-fps, remove if GPU particles are added.
		RenderingServer.render_loop_enabled = false
		var gun: String = {"fight_rifle": "w_rifle", "fight_rocket": "w_rocket", "fight_fire": "w_fire"}.get(n, "")
		s.weapon = gun
		if gun != "":
			s.outfit = {"w_rifle": "o_ninja", "w_rocket": "o_galaxy", "w_fire": "o_knight"}[gun]
			s.hat = "h_none"
		if n == "chat_voice": s.chats["sara"] = [["me", "مرحباً"], ["me", "", "user://voice/x.wav", 6.0, 1.0], ["sara", "وصلت رسالتك الصوتية!"]]
		Nav.go(j[0], j[1])
		var wait: float = {"race": 6.5, "dance": 5.0, "random": 1.6, "pie": 2.6, "boss": 2.9, "war": 8.0, "boss_dragon": 3.0, "adventure": 1.4, "adventure_ice": 1.4}.get(n, 0.9)
		await get_tree().create_timer(wait).timeout
		if n == "room_in":
			Net.active = true; Net.online = true; Net.code = "K7MTAX"
			Net._add(2, {"name": "نجم الليل", "cls": "mage", "outfit": "o_galaxy", "hat": "h_crown"}); Net._add(3, {"name": "بطل", "cls": "archer", "outfit": "o_ninja"})
			Net.players[3].x = 860.0; Net.players[3].anim = "dance"
			get_tree().current_scene.rebuild()
			await get_tree().create_timer(1.0).timeout
		if gun != "": await _fight(get_tree().current_scene)
		if n.begins_with("skins"): _skins(int(n.right(1)) if n != "skins" else 1)
		if n == "dances": _dances()
		if n.begins_with("set_") or n == "missions_week":
			get_tree().current_scene._tab = {"set_privacy": 2, "set_about": 5, "missions_week": 1}[n]
			get_tree().current_scene.rebuild()
		if n.begins_with("road_") or n in ["boss_sea", "boss_pirate", "boss_candy", "boss_space", "boss_jungle", "boss_mine"]: await _road(get_tree().current_scene, n)
		if n == "duo_friend":
			var g = get_tree().current_scene
			g.npc[0].id = "khaled"
			g.duo = {"n": g.npc[0], "kind": "x_five", "t": 0.0, "c": Vector2(640, 512)}
			g.stop_b.visible = true
			await get_tree().create_timer(0.4).timeout
		if n == "duo_love":
			get_tree().current_scene.kind = "l_hug"
			await get_tree().create_timer(1.2).timeout
		RenderingServer.render_loop_enabled = true
		for i in 5: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
	print("SHOTS DONE")
	get_tree().quit()


## Every skin on a different head, half of them per picture.
## Walks a road by autopilot until the wanted piece is on screen.
func _road(g, n: String) -> void:
	g.mhp = 9999.0; g.hp = 9999.0
	g._set_auto(true)
	for i in 60 * 90:
		await get_tree().process_frame
		if n == "road_win":
			if g.over:
				await get_tree().create_timer(2.6).timeout
				return
			continue
		if g.over: return
		if n == "road_cage":
			if g.traps.any(func(t): return t.k == "cage" and absf(t.x - g.pos.x) < 210): return
		if n.begins_with("boss_") and g._met:
			await get_tree().create_timer(3.2).timeout
			return
		match n:
			"road_cave": if g.caves[0][0] + 330 < g.pos.x: return
			"road_maze": if g.gates[0].x0 + 330 < g.pos.x: return
			"road_saw": if g.traps.any(func(t): return t.k == "saw" and absf(t.x - g.pos.x) < 150): return
			"road_jungle", "road_pirate": if g.traps.any(func(t): return t.k == "gun" and t.x - g.pos.x < 420 and t.x > g.pos.x): return
			"road_sea": if g.traps.any(func(t): return t.k == "bubble" and absf(t.x - g.pos.x) < 150): return
			"road_mine": if g.traps.any(func(t): return t.has("art") and t.k == "saw" and absf(t.x - g.pos.x) < 330): return
			"road_candy", "road_space": if g.pos.x > 1500 and g.foes.any(func(f): return absf(f.position.x - g.pos.x) < 330): return
			"road_fire": if g.traps.any(func(t): return t.k == "vent" and t.x - g.pos.x < 230 and t.x > g.pos.x and g.flame_on(t)): return

func _dances() -> void:
	var sc: Screen = get_tree().current_scene
	for c in sc.root.get_children(): c.queue_free()
	var solo := Game.ITEMS.keys().filter(func(k): return Game.ITEMS[k].cat == "dance")
	for i in solo.size():
		var a := sc.actor_at(sc.root, Actor.make(["hero", "archer", "sara", "zaki", "mage"][i % 5]), Vector2(70 + i * 126, 250), 1.3)
		a.anim = solo[i]
	var pair := Duo.GAP.keys()
	for i in pair.size():
		var a := sc.actor_at(sc.root, Actor.make("khaled" if i < 5 else "hero"), Vector2.ZERO, 1.2)
		var b := sc.actor_at(sc.root, Actor.make("zaki" if i < 5 else "sara"), Vector2.ZERO, 1.2)
		Duo.pose(a, b, pair[i], Vector2(80 + i * 140, 520), 1.2, 1.1)

func _skins(page: int) -> void:
	var sc: Screen = get_tree().current_scene
	for c in sc.root.get_children(): c.queue_free()
	var heads := ["hero", "archer", "mage", "rogue", "khaled", "sara", "reem"]
	var skins := Game.ITEMS.keys().filter(func(k): return Game.ITEMS[k].cat == "outfit")
	var arms := Game.ITEMS.keys().filter(func(k): return Game.ITEMS[k].cat == "weapon")
	for q in 14:
		var i := q + 13 * (page - 1)
		if i >= skins.size(): break
		var a := sc.actor_at(sc.root, Actor.make(heads[i % 7], true), Vector2(100 + (q % 7) * 178, 270 if q < 7 else 540), 1.5)
		a.dress(skins[i], "h_none")
		a.weapon = arms[i % arms.size()] if q % 3 else ""
		a.anim = ["idle", "run", "jump"][i % 3]

## Lets the hero fight for a moment so the picture shows real combat.
func _fight(g) -> void:
	g.inv = 60.0
	g.pad.set_process(false)
	for i in 1500:
		var f = null
		for x in g.foes:
			if f == null or absf(x.position.x - g.pos.x) < absf(f.position.x - g.pos.x): f = x
		if f:
			g.pl.face = 1 if f.position.x > g.pos.x else -1
			if absf(f.position.x - g.pos.x) < (330 if g.wid != "w_fire" else 110) and g.pad.btns.attack.cd <= 0: g.pad._fire("attack")
			g.pad.btns.attack.cd = maxf(0, g.pad.btns.attack.cd - 1 / 60.0)
			if i > 420 and g.foes.size() >= 3 and g.pl.atk > 0.75 and absf(f.position.x - g.pos.x) < 330: return
		await get_tree().process_frame
