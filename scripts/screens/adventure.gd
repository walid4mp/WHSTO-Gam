extends Screen
## Side-scrolling stage: platforms, slimes, companions, and the fortress boss.

const GY := 392.0
const GRAV := 1750.0
const LOOKS := {
	"forest": ["#4fae4a", "#2c6e35", "#6b4a2e", "#4a3120"], "desert": ["#f2c565", "#c98f35", "#a8713c", "#7a4e28"],
	"ice": ["#dff4ff", "#8fd0f5", "#5a84b5", "#3b5c8c"], "cave": ["#8a6bd0", "#543c96", "#3a2d63", "#251c45"], "fortress": ["#a59ac8", "#6d6396", "#4b4472", "#322d52"],
}
const QUIPS := ["من سرق سيفي؟ آه... في يدي", "هل يمكننا أكل الجيلاتين؟", "أنا لا أهرب، أنا أتقدم للخلف!", "بطلي! انتبه خلفك", "رائحة كعك... أم وحش؟", "أسرع! العشاء يبرد", "هذه الضربة كانت مقصودة... أقسم"]

var region := "forest"
var stage := 1
var diff := 1.0
var length := 3600.0
var world: Node2D
var ground: Node2D
var fx: Node2D
var pad: Pad
var pl: Actor
var pos := Vector2(120, GY)
var vel := Vector2.ZERO
var on_floor := true
var jumps := 0
var hp := 100.0
var mhp := 100.0
var inv := 0.0
var dash := 0.0
var safe_x := 120.0
var segs := []          # [x0, x1]
var plats := []         # Rect2, one-way
var coins := []         # Vector2
var foes := []          # Foe
var shots := []         # {p, v, dmg, me, r, life, pierce, hit}
var zones := []         # {x, w, t, max, dmg}
var waves := []         # {x, v, life, hit}
var mates := []         # {a, x, y, cd, slip, talk}
var got := 0
var kills := 0
var need := 0
var combo := 0
var combo_t := 0.0
var best_combo := 0
var over := false
var cam := -230.0
var shake := 0.0
var clock := 0.0
var boss: Foe
var boss_t := 2.0
var boss_mode := "wait"
var ui_hp: Bar
var ui_hpl: Label
var ui_q: Label
var ui_c: Label
var ui_combo: Label
var ui_boss: Bar
var ui_bl: Label
var mate_bars := []

func build() -> void:
	region = Nav.args.get("region", "forest")
	stage = Nav.args.get("stage", 1)
	var ri := 0
	for i in Game.REGIONS.size():
		if Game.REGIONS[i].id == region:
			ri = i
	diff = 1.0 + ri * 0.45 + (stage - 1) * 0.2
	Snd.music("battle")
	bg(region)
	mhp = Game.max_hp()
	hp = mhp
	world = Node2D.new()
	root.add_child(world)
	ground = Node2D.new()
	world.add_child(ground)
	ground.draw.connect(_draw_ground)
	if region == "fortress": _make_arena()
	else: _make_stage(ri)
	for id in Game.s.party:
		var a := actor_at(world, Actor.make(id, true), Vector2(60, GY))
		mates.append({"a": a, "x": 60.0 - mates.size() * 50, "y": GY, "cd": 1.0, "slip": 0.0, "talk": randf_range(5, 11)})
	pl = actor_at(world, Actor.player(true), pos)
	fx = Node2D.new()
	fx.z_index = 5
	world.add_child(fx)
	fx.draw.connect(_draw_fx)
	_make_hud()

func _make_stage(ri: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash(region) + stage * 77
	length = 4600.0 + stage * 1300 + ri * 400
	var x := -900.0
	var first := true
	while x < length:
		var w := 900.0 if first else r.randf_range(480, 860)
		var x1 := minf(x + w + (900 if first else 0), length + 700)
		if length - x1 < 500: x1 = length + 900
		segs.append([x, x1])
		if not first:
			var n := 1 + int(r.randf() < 0.4 + ri * 0.12)
			for i in n:
				_foe(["green", "purple", "ice", "fire"][r.randi() % 4] if r.randf() < 0.3 else Game.REGIONS[ri].enemy, clampf(r.randf_range(x + 160, x1 - 90), x + 60, length - 150))
		if r.randf() < 0.85:
			var px := r.randf_range(x + 90, maxf(x + 100, x1 - 320))
			if px > 350 and px < length - 300:
				var pw := r.randf_range(150, 240)
				plats.append(Rect2(px, GY - 112, pw, 22))
				for i in 4: coins.append(Vector2(px + 26 + i * (pw - 52) / 3.0, GY - 142))
				if r.randf() < 0.55:
					var p2 := Rect2(px + pw * 0.6 + 40, GY - 212, 140, 22)
					plats.append(p2)
					for i in 3: coins.append(Vector2(p2.position.x + 30 + i * 40, GY - 244))
		if not first:
			for i in 3: coins.append(Vector2(minf(x + 40 + i * 36, x1 - 10), GY - 34))
		x = x1 + r.randf_range(105, 165)
		if not first and x < length:
			for i in 3: coins.append(Vector2(x1 + (x - x1) * (i + 0.5) / 3.0, GY - 120 - (24 if i == 1 else 0)))
		first = false
	need = int(ceil(foes.size() * 0.6))

func _make_arena() -> void:
	length = 1240.0
	segs.append([-900, 2200])
	plats.append(Rect2(150, GY - 118, 190, 22))
	plats.append(Rect2(940, GY - 118, 190, 22))
	boss = _foe("boss", 940)
	need = 1

func _foe(k: String, x: float) -> Foe:
	var f := Foe.new()
	f.kind = k
	f.position = Vector2(x, GY)
	f.home = x
	if k == "boss":
		f.mhp = 2400.0
		f.dmg = 20
	else:
		f.mhp = (34 + {"green": 0, "purple": 14, "ice": 24, "fire": 10}[k]) * diff
		f.dmg = 9 * diff
	f.hp = f.mhp
	world.add_child(f)
	foes.append(f)
	return f

func _make_hud() -> void:
	var top := panel(root, Rect2(14, 10, 330, 78), "#0f1840c0")
	avatar(top, Vector2(8, 8), Game.s.cls, 62)
	rlabel(top, Rect2(80, 2, 236, 30), "%s  •  م %d" % [Game.s.name, Game.s.lvl], 18)
	ui_hp = bar(top, Rect2(80, 34, 236, 24), 1.0)
	ui_hpl = label(top, Rect2(80, 33, 236, 24), "", 15)
	var q := panel(root, Rect2(930, 10, 274, 78), "#0f1840c0")
	ui_q = rlabel(q, Rect2(10, 2, 252, 36), "", 17)
	coin(q, Vector2(24, 56), 11)
	ui_c = label(q, Rect2(38, 38, 80, 36), "0", 20, "#ffd77a", HORIZONTAL_ALIGNMENT_LEFT)
	icon_btn(root, Vector2(1216, 12), "pause", "gold", _pause, 50)
	icon_btn(root, Vector2(1216, 74), "smile", "pink", _emote, 50)
	ui_combo = label(root, Rect2(700, 96, 480, 80), "", 50, "#ffc83a")
	ui_combo.pivot_offset = Vector2(240, 40)
	if boss:
		ui_boss = bar(root, Rect2(370, 38, 540, 30), 1.0, "#e0308a")
		ui_bl = label(root, Rect2(370, 4, 540, 34), "", 22, "#ffd77a")
		for x in [0.66, 0.33]:
			var m := ColorRect.new()
			m.color = Color.WHITE
			add_to(m, Rect2(540 * x, 3, 3, 24), ui_boss)
	for i in mates.size():
		avatar(root, Vector2(20 + i * 56, 96), mates[i].a.who, 46)
	pad = Pad.new()
	root.add_child(pad)
	var mag: bool = Game.CLASSES[Game.s.cls].ranged
	pad.add("attack", Vector2(1156, 456), 58, "target" if mag else "sword", "#c98a10", Game.CLASSES[Game.s.cls].cd)
	pad.add("jump", Vector2(1040, 506), 44, "arrow-up", "#2f6bff")
	pad.add("dash", Vector2(1046, 398), 36, "footprints", "#22a65a", 1.1)
	pad.add("skill", Vector2(1126, 344), 36, "zap", "#8a3ff0", 5.0)
	pad.add("star", Vector2(1214, 334), 36, "star", "#e0308a", 9.0)
	pad.add("potion", Vector2(944, 512), 32, "heart", "#d8322f", 1.0, str(Game.count("potion")))
	pad.hit.connect(_act)
	_hud()

func _hud() -> void:
	ui_hp.v = hp / mhp
	ui_hpl.text = "%d / %d" % [ceili(hp), int(mhp)]
	ui_c.text = str(got)
	if boss:
		ui_q.text = "اهزم حارس القلعة"
		ui_boss.v = boss.hp / boss.mhp
		ui_bl.text = "حارس القلعة  •  المرحلة %d" % _phase()
	else:
		ui_q.text = "اهزم الوحوش %d/%d" % [mini(kills, need), need] if kills < need else "اصل إلى الراية!"

func _phase() -> int:
	var v := boss.hp / boss.mhp
	return 1 if v > 0.66 else (2 if v > 0.33 else 3)

# --- actions ---
func _act(id: String) -> void:
	if over:
		return
	match id:
		"jump":
			if on_floor or jumps < 2:
				jumps = 1 if on_floor else jumps + 1
				vel.y = -690 if jumps == 1 else -610
				on_floor = false
				Snd.sfx("jump", 1.0 + jumps * 0.1)
		"attack":
			pl.atk = 1.0
			if Game.CLASSES[Game.s.cls].ranged:
				var arrow: bool = Game.s.cls == "archer"
				Snd.sfx("shoot" if arrow else "magic", 1.2)
				shots.append({"p": pos + Vector2(pl.face * 36, -46), "v": Vector2(pl.face * (900 if arrow else 640), 0), "dmg": Game.atk(), "me": true, "r": 20 if arrow else 18, "life": 0.85, "pierce": false, "hit": [], "k": "arrow" if arrow else "orb"})
			else:
				Snd.sfx("swing", randf_range(0.9, 1.15))
				_melee(Rect2(pos.x + (0 if pl.face > 0 else -104), pos.y - 124, 104, 136), Game.atk())
		"skill":
			pl.atk = 1.0
			Snd.sfx("magic")
			shots.append({"p": pos + Vector2(pl.face * 40, -56), "v": Vector2(pl.face * 720, 0), "dmg": Game.atk() * 2.2, "me": true, "r": 46, "life": 0.8, "pierce": true, "hit": [], "k": "wave"})
		"star":
			Snd.sfx("boom")
			shake = 9
			burst(pos + Vector2(0, -60), ["#ffc83a", "#ff5fa8", "#ffffff"], 34, world)
			_melee(Rect2(pos.x - 210, pos.y - 230, 420, 260), Game.atk() * 2.6)
			for m in mates: m.a.anim = "cheer"
		"dash":
			dash = 0.2
			inv = maxf(inv, 0.32)
			Snd.sfx("swing", 1.6)
		"potion":
			if hp >= mhp:
				toast("صحتك كاملة", "heart")
			elif Game.use_item("potion"):
				hp = minf(mhp, hp + 50)
				Snd.sfx("heart")
				_pop(pos + Vector2(0, -130), "+50", "#5cff9a")
				pad.btns.potion.text = str(Game.count("potion"))
				_hud()
			else:
				toast("لا جرعات. اشترِ من المتجر", "store")

func _emote() -> void:
	if over: return
	Game.task("emote")
	Game.s.stats.emotes += 1
	pl.anim = "dance"
	_emote_t = 1.6
	say(world, pos + Vector2(0, -150), ["رقصة النصر!", "هكذا يرقص الأبطال", "تيرا لا لا!"].pick_random(), 1.2)
	for m in mates: m.slip = -1.6
var _emote_t := 0.0

func _pause() -> void:
	if over: return
	get_tree().paused = true
	dialog("استراحة", "خذ نفساً، الوحوش تنتظرك بأدب.", [["متابعة", "green", func(): get_tree().paused = false], ["إعادة", "blue", func(): _keep(); Nav.go("adventure", Nav.args, false)], ["خروج", "red", func(): _keep(); Nav.back()]])

func _keep() -> void:
	get_tree().paused = false
	Game.add_coins(got)
	got = 0
	Game.save()

func on_back() -> void:
	if not get_tree().paused:
		_pause()

func _melee(r: Rect2, dmg: float) -> void:
	var any := false
	for f in foes.duplicate():
		if f.hp > 0 and r.intersects(f.box()):
			_hurt_foe(f, dmg, signf(f.position.x - pos.x))
			any = true
	if any: shake = maxf(shake, 4)

func _hurt_foe(f: Foe, dmg: float, dirx: float, mine := true) -> void:
	var crit := randf() < 0.15
	dmg = dmg * randf_range(0.9, 1.1) * (1.8 if crit else 1.0)
	f.hp -= dmg
	f.flash = 1.0
	if f.kind != "boss":
		f.vel = Vector2(dirx * 210, -170)
		f.stun = 0.28
	_pop(f.position + Vector2(randf_range(-20, 20), -f.box().size.y - 12), str(int(dmg)), "#ffd650" if crit else "#ffffff")
	Snd.sfx("hit", randf_range(0.9, 1.2))
	if mine:
		combo += 1
		combo_t = 2.2
		best_combo = maxi(best_combo, combo)
		if combo >= 3:
			ui_combo.text = "كومبو %d" % combo
			ui_combo.scale = Vector2(1.25, 1.25)
		if combo == 20: Game.award("combo")
	if f.hp <= 0:
		_kill(f)
	_hud()

func _kill(f: Foe) -> void:
	foes.erase(f)
	kills += 1
	Game.s.stats.kill += 1
	Game.task("kill")
	if Game.s.stats.kill >= 50: Game.award("k50")
	var b := f.kind == "boss"
	burst(f.position + Vector2(0, -40), ["#ffc83a", "#ffffff", f.tint()], 70 if b else 18, world)
	Snd.sfx("boom" if b else "pop")
	for i in 3: coins.append(f.position + Vector2(i * 22 - 22, -28))
	f.queue_free()
	if b:
		boss = null
		ui_boss.v = 0
		zones.clear(); waves.clear()
		for q in foes: q.queue_free()
		foes.clear()
		shake = 20
		Game.award("boss")
		_win()

func _hurt(d: float, fromx: float) -> void:
	if inv > 0 or over:
		return
	hp = maxf(0, hp - d)
	inv = 0.9
	pl.flash = 1.0
	vel = Vector2(signf(pos.x - fromx) * 260, -260)
	on_floor = false
	combo = 0
	ui_combo.text = ""
	shake = 8
	Snd.sfx("hurt")
	Game.vibe(45)
	_pop(pos + Vector2(0, -130), "-%d" % int(d), "#ff6b6b")
	_hud()
	if hp <= 0: _lose()

func _pop(at: Vector2, t: String, c: String) -> void:
	var l := label(world, Rect2(at.x - 60, at.y - 20, 120, 40), t, 28, c)
	l.z_index = 12
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", at.y - 70, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_ease(Tween.EASE_IN)
	tw.tween_callback(l.queue_free)

func _win() -> void:
	over = true
	pl.anim = "cheer"
	for m in mates: m.a.anim = "dance"
	var key := region + str(stage)
	var first: bool = not Game.s.done.has(key)
	var frac := hp / mhp
	var stars := 1 + int(frac > 0.4) + int(frac > 0.75)
	Game.s.done[key] = maxi(int(Game.s.done.get(key, 0)), stars)
	var bonus := int((60 if first else 25) * diff) + (300 if region == "fortress" and first else 0)
	Game.add_coins(got + bonus)
	var up := Game.add_xp(int(50 * diff))
	Game.best_score("combo", best_combo)
	Game.task("stage"); Game.task("coin", got)
	for id in Game.s.party: Game.add_bond(id, 4)
	Game.award("first")
	Game.save()
	Snd.sfx("win")
	burst(pos + Vector2(0, -120), ["#ffc83a", "#ff5fa8", "#3aa0ff", "#35e06f"], 60, world)
	await get_tree().create_timer(1.5).timeout
	if not is_inside_tree(): return
	var lay := dialog("انتصار!", "\n\nعملات %d + مكافأة %d%s" % [got, bonus, "\nصعدت إلى المستوى %d!" % Game.s.lvl if up else ""], [["الخريطة", "gold", func(): Nav.go("world_map", {}, false)], ["إعادة", "blue", func(): Nav.go("adventure", Nav.args, false)], ["القائمة", "navy", Nav.home]])
	for i in 3:
		img_icon(lay.get_child(1), Rect2(230 + i * 62, 62, 54, 54), "star", "#ffc83a" if i < stars else "#4a5070")

func _lose() -> void:
	over = true
	pl.anim = "slip"
	Snd.sfx("lose")
	_keep_quiet()
	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree(): return
	dialog("سقطت... لكن بأناقة!", "احتفظت بالعملات التي جمعتها. جرّب المراوغة والجرعات.", [["حاول مجدداً", "gold", func(): Nav.go("adventure", Nav.args, false)], ["المتجر", "blue", func(): Nav.go("store", {"tab": 4}, false)], ["القائمة", "navy", Nav.home]])

func _keep_quiet() -> void:
	Game.add_coins(got)
	Game.task("coin", got)
	Game.best_score("combo", best_combo)
	Game.save()

# --- simulation ---
func _floor_at(x: float, y0: float, y1: float) -> float:
	## Highest surface crossed while falling from y0 to y1, or INF.
	var best := INF
	for s in segs:
		if x > s[0] - 14 and x < s[1] + 14 and y0 <= GY + 2 and y1 >= GY: best = GY
	for r in plats:
		if x > r.position.x - 14 and x < r.end.x + 14 and y0 <= r.position.y + 2 and y1 >= r.position.y: best = minf(best, r.position.y)
	return best

func _process(d: float) -> void:
	if world == null: return
	d = minf(d, 0.033)
	clock += d
	if not over: _player(d)
	else:
		vel.x = 0
		vel.y += GRAV * d
		var fy := _floor_at(pos.x, pos.y, pos.y + vel.y * d)
		pos.y = fy if fy < INF else pos.y + vel.y * d
		if fy < INF: vel.y = 0
		pl.position = pos
	_mates(d)
	for f in foes.duplicate():
		if f.kind != "boss": _slime(f, d)
	if boss and not over: _boss(d)
	_shots(d)
	combo_t -= d
	if combo_t <= 0 and combo > 0:
		combo = 0
		ui_combo.text = ""
	ui_combo.scale = ui_combo.scale.lerp(Vector2.ONE, d * 9)
	cam = lerpf(cam, clampf(pos.x - 470 + pl.face * 50, -230 if not boss else -60, maxf(0, length - 980)), minf(1, d * 6))
	shake = maxf(0, shake - d * 26)
	world.position = Vector2(-cam, 0) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	var k := maxf(0, cam) / maxf(1, length)
	bgr.offset_left = -170 * k
	bgr.offset_right = 170 * (1 - k)
	fx.queue_redraw()

func _player(d: float) -> void:
	inv = maxf(0, inv - d)
	_emote_t -= d
	var spd: float = Game.CLASSES[Game.s.cls].spd
	if dash > 0:
		dash -= d
		vel = Vector2(pl.face * 860, 0)
	else:
		vel.x = move_toward(vel.x, pad.dir * spd, 2600 * d)
		vel.y += GRAV * d
		if vel.y < -200 and jumps == 1 and not pad.held("jump") and not Input.is_physical_key_pressed(KEY_SPACE): vel.y += GRAV * d * 0.9
	if pad.dir != 0: pl.face = 1 if pad.dir > 0 else -1
	pos.x = clampf(pos.x + vel.x * d, 20, length + 60)
	var ny := pos.y + vel.y * d
	var fy := _floor_at(pos.x, pos.y, ny) if vel.y >= 0 else INF
	if fy < INF:
		pos.y = fy
		vel.y = 0
		on_floor = true
		jumps = 0
		if fy == GY: safe_x = pos.x
	else:
		pos.y = ny
		if on_floor: jumps = 1
		on_floor = false
	if pos.y > 700:
		var back := safe_x
		for s in segs:
			if safe_x >= s[0] - 14 and safe_x <= s[1] + 14: back = clampf(safe_x, s[0] + 40, maxf(s[0] + 40, s[1] - 150))
		# Back on the ground with both jumps, so holding forward cannot drop you in again.
		pos = Vector2(back, GY)
		on_floor = true
		jumps = 0
		dash = 0
		inv = 0
		_hurt(mhp * 0.15, pos.x)
		vel = Vector2.ZERO
	pl.position = pos
	pl.modulate.a = 0.45 if inv > 0 and fmod(clock, 0.16) < 0.08 else 1.0
	if _emote_t > 0 and pad.dir == 0 and on_floor: pl.anim = "dance"
	else: pl.anim = "jump" if not on_floor else ("run" if absf(vel.x) > 40 else "idle")
	pl.speed = 1.25 if pl.anim == "run" else 1.0
	for c in coins.duplicate():
		if c.distance_to(pos + Vector2(0, -50)) < 62:
			coins.erase(c)
			got += 1
			Snd.sfx("coin", 1.0 + (got % 5) * 0.06)
			_hud()
	if not boss and region != "fortress" and pos.x > length - 40:
		if kills >= need: _win()
		elif _nag <= 0:
			_nag = 3.0
			toast("اهزم %d وحوش أخرى أولاً" % (need - kills), "swords")
	_nag -= d
var _nag := 0.0

func _slime(f: Foe, d: float) -> void:
	f.stun -= d
	f.cd -= d
	f.vel.y += GRAV * d
	var dx := pos.x - f.position.x
	if f.on_floor and f.stun <= 0:
		f.vel.x = 0
		if f.cd <= 0:
			var chase := absf(dx) < 420 and absf(pos.y - f.position.y) < 230
			var dirx := signf(dx) if chase else (1.0 if f.position.x < f.home else -1.0)
			f.vel = Vector2(dirx * (190 if chase else 90) * (1.35 if f.kind == "fire" else 1.0), -430 if f.kind != "ice" else -320)
			f.on_floor = false
			f.cd = randf_range(0.7, 1.3) / (1.0 + diff * 0.12)
			f.face = dirx
	var nx := f.position.x + f.vel.x * d
	if _floor_at(nx, GY, GY) == INF and f.stun <= 0:
		nx = f.position.x
		f.vel.x = 0
	f.position.x = nx
	var ny := f.position.y + f.vel.y * d
	var fy := _floor_at(f.position.x, f.position.y, ny) if f.vel.y >= 0 else INF
	f.on_floor = fy < INF
	f.position.y = fy if f.on_floor else ny
	if f.on_floor:
		f.vel.y = 0
		if f.stun > 0: f.vel.x *= 0.8
	if f.position.y > 720:
		_kill(f)
		return
	if not over and f.box().grow(-6).intersects(Rect2(pos.x - 17, pos.y - 104, 34, 104)): _hurt(f.dmg, f.position.x)

func _mates(d: float) -> void:
	for i in mates.size():
		var m: Dictionary = mates[i]
		var a: Actor = m.a
		m.cd -= d
		m.talk -= d
		if over: continue
		if m.slip > 0:
			m.slip -= d
			a.anim = "slip"
			continue
		if m.slip < 0:
			m.slip = minf(0, m.slip + d)
			a.anim = "dance"
			continue
		var tx := pos.x - pl.face * (72 + i * 54)
		var tgt: Foe = null
		for f in foes:
			if absf(f.position.x - pos.x) < 330 and (tgt == null or absf(f.position.x - m.x) < absf(tgt.position.x - m.x)): tgt = f
		if tgt: tx = tgt.position.x - signf(tgt.position.x - m.x) * (56 if tgt.kind != "boss" else 130)
		var dx: float = tx - m.x
		var mv := clampf(dx * 5, -390, 390)
		m.x += mv * d
		if absf(pos.x - m.x) > 900: m.x = pos.x - 200
		var solid := _floor_at(m.x, GY, GY) < INF
		m.y = move_toward(m.y, GY if solid else GY - 70, 420 * d)
		a.position = Vector2(m.x, m.y)
		a.anim = "jump" if m.y < GY - 4 else ("run" if absf(mv) > 45 else "idle")
		a.face = (1 if tgt.position.x > m.x else -1) if tgt else (1 if mv > 0 else -1) if absf(mv) > 20 else pl.face
		if tgt and m.cd <= 0 and absf(dx) < 60:
			m.cd = 1.15
			a.atk = 1.0
			_hurt_foe(tgt, Game.atk() * 0.55, a.face, false)
		if m.talk <= 0:
			m.talk = randf_range(12, 20)
			if randf() < 0.3 and solid:
				m.slip = 1.1
				say(world, a.position + Vector2(0, -145), "من وضع الموزة هنا؟!", 1.6)
				Snd.sfx("laugh")
			else: say(world, a.position + Vector2(0, -145), QUIPS.pick_random(), 2.0)

func _boss(d: float) -> void:
	var ph := _phase()
	boss_t -= d
	match boss_mode:
		"wait":
			boss.face = signf(pos.x - boss.position.x)
			if absf(pos.x - boss.position.x) > 190: boss.position.x += boss.face * (55 + ph * 22) * d
			if boss_t <= 0:
				boss_mode = ["slam", "rocks", "leap"].pick_random()
				boss_t = 1.05 - ph * 0.15
				if boss_mode == "rocks":
					for i in 2 + ph: zones.append({"x": clampf(pos.x + (i - (1 + ph) / 2.0) * 165 + randf_range(-30, 30), 60, 1200), "w": 58.0, "t": 1.15 - ph * 0.08, "max": 1.15 - ph * 0.08, "dmg": 17})
				elif boss_mode == "leap":
					boss.home = clampf(pos.x, 150, 1100)
					zones.append({"x": boss.home, "w": 135.0, "t": boss_t + 0.45, "max": boss_t + 0.45, "dmg": 24})
		"slam":
			boss.rise = 26.0 * (1.0 - boss_t)
			if boss_t <= 0:
				boss.rise = 0
				Snd.sfx("boom")
				Game.vibe(30)
				shake = 14
				for s in [-1, 1]: waves.append({"x": boss.position.x + s * 110, "v": s * (330 + ph * 60), "life": 2.6})
				_rest(ph)
		"rocks":
			if boss_t <= 0: _rest(ph)
		"leap":
			if boss_t <= 0:
				boss_mode = "air"
				boss_t = 0.45
				boss.start = boss.position.x
		"air":
			var k := 1.0 - boss_t / 0.45
			boss.position.x = lerpf(boss.start, boss.home, k)
			boss.position.y = GY - sin(k * PI) * 170
			if boss_t <= 0:
				boss.position.y = GY
				Snd.sfx("boom")
				shake = 16
				_rest(ph)
	if ph == 3 and foes.size() < 3 and randf() < d * 0.25:
		_foe("purple", 80.0 if randf() < 0.5 else 1160.0)
	if boss_mode != "air" and boss.box().grow_individual(-34, -30, -34, 0).intersects(Rect2(pos.x - 17, pos.y - 104, 34, 104)): _hurt(13, boss.position.x)
	for z in zones.duplicate():
		z.t -= d
		if z.t <= 0:
			zones.erase(z)
			shake = maxf(shake, 7)
			Snd.sfx("hit", 0.6)
			burst(Vector2(z.x, GY - 10), ["#8d93c6", "#5a5f8f", "#ffb52e"], 12, world)
			if absf(pos.x - z.x) < z.w + 8 and pos.y > GY - 105: _hurt(z.dmg, z.x)
	for w in waves.duplicate():
		w.x += w.v * d
		w.life -= d
		if w.life <= 0: waves.erase(w)
		elif absf(w.x - pos.x) < 30 and pos.y > GY - 34: _hurt(16, w.x)

func _rest(ph: int) -> void:
	boss_mode = "wait"
	boss_t = 2.0 - ph * 0.4

func _shots(d: float) -> void:
	for s in shots.duplicate():
		s.p += s.v * d
		s.life -= d
		for f in foes.duplicate():
			if f.hp > 0 and not s.hit.has(f) and f.box().grow(s.r).has_point(s.p):
				s.hit.append(f)
				_hurt_foe(f, s.dmg, signf(s.v.x))
				if not s.pierce: s.life = 0
				break
		if s.life <= 0: shots.erase(s)

# --- drawing ---
func _draw_ground() -> void:
	var c: Array = LOOKS[region]
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for s in segs:
		var w: float = s[1] - s[0]
		ground.draw_rect(Rect2(s[0] - 4, GY - 4, w + 8, 420), Color("#17122e"))
		ground.draw_rect(Rect2(s[0], GY + 20, w, 400), Color(c[2]))
		for i in int(w / 74):
			var q := Rect2(s[0] + 10 + i * 74 + r.randf() * 20, GY + 46 + r.randf() * 90, 30 + r.randf() * 26, 15 + r.randf() * 10)
			ground.draw_style_box(box(c[3], "", 7, 0, 0), q)
		ground.draw_rect(Rect2(s[0], GY, w, 22), Color(c[1]))
		ground.draw_rect(Rect2(s[0], GY, w, 12), Color(c[0]))
		for i in int(w / 26):
			var x: float = s[0] + 13 + i * 26
			ground.draw_circle(Vector2(x, GY + 21), 10, Color(c[1]))
			if region == "forest" and i % 3 == 0:
				ground.draw_line(Vector2(x, GY), Vector2(x - 4, GY - 11), Color(c[0]), 4)
				ground.draw_line(Vector2(x, GY), Vector2(x + 5, GY - 13), Color(c[0]), 4)
	for p in plats:
		ground.draw_style_box(box("#17122e", "", 12, 0, 0), p.grow(4))
		ground.draw_style_box(box(c[2], "", 9, 0, 0), p)
		ground.draw_style_box(box(c[0], "", 8, 0, 0), Rect2(p.position, Vector2(p.size.x, 11)))
	if region != "fortress":
		var fxp := length + 10
		ground.draw_line(Vector2(fxp, GY), Vector2(fxp, GY - 190), Color("#17122e"), 13)
		ground.draw_line(Vector2(fxp, GY), Vector2(fxp, GY - 188), Color("#e8ddff"), 7)
		ground.draw_colored_polygon(PackedVector2Array([Vector2(fxp + 4, GY - 190), Vector2(fxp + 96, GY - 160), Vector2(fxp + 4, GY - 128)]), Color("#ffc02e"))
		ground.draw_circle(Vector2(fxp, GY - 194), 9, Color("#ff5fa8"))

func _draw_fx() -> void:
	for c in coins:
		if absf(c.x - cam - 640) > 760: continue
		var k := absf(cos(clock * 3.2 + c.x * 0.02))
		var y: float = c.y + sin(clock * 3 + c.x * 0.03) * 3
		fx.draw_set_transform(Vector2(c.x, y), 0, Vector2(maxf(0.18, k), 1))
		fx.draw_circle(Vector2.ZERO, 14, Color("#7a4300"))
		fx.draw_circle(Vector2.ZERO, 12, Color("#ffb52e"))
		fx.draw_circle(Vector2.ZERO, 8, Color("#ffe27a"))
	fx.draw_set_transform(Vector2.ZERO)
	for z in zones:
		var k: float = 1.0 - z.t / z.max
		fx.draw_rect(Rect2(z.x - z.w, GY - 6, z.w * 2, 14), Color(1, 0.15, 0.2, 0.35 + 0.4 * k))
		fx.draw_rect(Rect2(z.x - z.w, GY - 300, z.w * 2, 300), Color(1, 0.15, 0.2, 0.10 + 0.12 * k))
		if z.w < 100:
			var y := lerpf(-120, GY - 26, k * k)
			fx.draw_circle(Vector2(z.x, y), 34, Color("#17122e"))
			fx.draw_circle(Vector2(z.x, y), 29, Color("#6d73a8"))
			fx.draw_circle(Vector2(z.x - 9, y - 9), 10, Color("#9aa0d4"))
	for w in waves:
		for i in 3:
			var h := 44.0 - i * 12
			var x: float = w.x - signf(w.v) * i * 22
			fx.draw_colored_polygon(PackedVector2Array([Vector2(x - 15, GY), Vector2(x, GY - h), Vector2(x + 15, GY)]), Color("#ffb52e") if i == 0 else Color("#ff7a3a"))
	for s in shots:
		var f := signf(s.v.x)
		match s.k:
			"arrow":
				fx.draw_line(s.p - Vector2(f * 34, 0), s.p, Color("#17122e"), 7)
				fx.draw_line(s.p - Vector2(f * 34, 0), s.p, Color("#ffe27a"), 3)
				fx.draw_colored_polygon(PackedVector2Array([s.p + Vector2(f * 13, 0), s.p + Vector2(-f * 3, -8), s.p + Vector2(-f * 3, 8)]), Color.WHITE)
			"orb":
				for i in 4: fx.draw_circle(s.p - Vector2(f * i * 13, sin(clock * 20 + i) * 4), 15 - i * 3, Color(0.72, 0.45, 1, 0.7 - i * 0.15))
				fx.draw_circle(s.p, 8, Color.WHITE)
			"wave":
				for i in 3: fx.draw_arc(s.p - Vector2(f * (30 + i * 9), 0), 58 - i * 5, -1.1 if f > 0 else PI - 1.1, 1.1 if f > 0 else PI + 1.1, 18, [Color.WHITE, Color("#8fe4ff"), Color("#6a5cff")][i], 13 - i * 3, true)
	if pl.atk > 0.05 and not Game.CLASSES[Game.s.cls].ranged:
		var a := lerpf(-1.9, 0.9, 1.0 - pl.atk)
		var pts := PackedVector2Array()
		for i in 14:
			var q := a - i * 0.12
			pts.append(pos + Vector2(0, -56) + Vector2(cos(q) * pl.face, sin(q)) * 86)
		for i in 13: fx.draw_line(pts[i], pts[i + 1], Color(0.75, 0.92, 1, pl.atk * (1 - i / 13.0)), 15 - i)


class Foe extends Node2D:
	var kind := "green"
	var hp := 40.0
	var mhp := 40.0
	var dmg := 9.0
	var vel := Vector2.ZERO
	var on_floor := true
	var cd := randf() * 1.5
	var stun := 0.0
	var home := 0.0
	var start := 0.0
	var face := 1.0
	var flash := 0.0
	var rise := 0.0
	var _t := randf() * 9.0
	var _tex: Texture2D
	func _ready() -> void:
		_tex = load("res://assets/art/%s.png" % ("golem" if kind == "boss" else "slime_" + kind))
	func tint() -> String:
		return {"green": "#35c96f", "purple": "#8a4bff", "ice": "#5cc8ff", "fire": "#ff7a3a", "boss": "#8d93c6"}[kind]
	func box() -> Rect2:
		return Rect2(position.x - 105, position.y - 235, 210, 235) if kind == "boss" else Rect2(position.x - 36, position.y - 64, 72, 64)
	func _process(d: float) -> void:
		_t += d
		flash = maxf(0, flash - d * 6)
		queue_redraw()
	func _draw() -> void:
		var tone := Color.WHITE.lerp(Color(2.4, 2.4, 2.4), flash)
		if kind == "boss":
			var sq := 1.0 + sin(_t * 2.2) * 0.015
			draw_set_transform(Vector2(0, -rise), 0, Vector2((1 if face <= 0 else -1), sq))
			draw_texture_rect(_tex, Rect2(-168, -274, 336, 288), false, tone)
			draw_set_transform(Vector2.ZERO)
			return
		var k := clampf(-vel.y / 1500.0, -0.22, 0.25) if not on_floor else sin(_t * 5) * 0.05
		draw_set_transform(Vector2.ZERO, 0, Vector2((1 - k), 1 + k))
		draw_texture_rect(_tex, Rect2(-48, -76, 96, 83), false, tone)
		draw_set_transform(Vector2.ZERO)
		if hp < mhp:
			draw_rect(Rect2(-32, -92, 64, 9), Color("#17122e"))
			draw_rect(Rect2(-30, -90, 60 * maxf(0, hp / mhp), 5), Color("#ff4d5e"))
