extends Screen
## Side-scrolling battle: stages, boss arenas and the endless war mode.

const GY := 392.0
const GRAV := 1750.0
## Monsters. ai: hop, walk (melee), shoot, fly (swoop), gunfly. w and h are the hit box.
const MOB := {
	"green": {"ai": "hop", "hp": 32, "dmg": 8, "w": 72, "h": 64, "tint": "#35c96f"}, "purple": {"ai": "hop", "hp": 44, "dmg": 9, "w": 72, "h": 64, "tint": "#8a4bff"},
	"ice": {"ai": "hop", "hp": 50, "dmg": 9, "w": 72, "h": 64, "tint": "#5cc8ff"}, "fire": {"ai": "hop", "hp": 40, "dmg": 10, "w": 72, "h": 64, "tint": "#ff7a3a"},
	"goblin": {"ai": "walk", "hp": 34, "dmg": 9, "spd": 135, "reach": 74, "w": 54, "h": 84, "tint": "#6fc04a"}, "zombie": {"ai": "walk", "hp": 52, "dmg": 10, "spd": 74, "reach": 70, "w": 50, "h": 104, "tint": "#8fbf7a"},
	"mummy": {"ai": "walk", "hp": 58, "dmg": 11, "spd": 80, "reach": 72, "w": 52, "h": 104, "tint": "#e8d9b0"}, "bones": {"ai": "walk", "hp": 44, "dmg": 12, "spd": 140, "reach": 96, "w": 50, "h": 108, "tint": "#ece4d0"},
	"orc": {"ai": "walk", "hp": 100, "dmg": 18, "spd": 96, "reach": 98, "w": 78, "h": 118, "heavy": true, "tint": "#4f9a5a"}, "yeti": {"ai": "walk", "hp": 92, "dmg": 16, "spd": 104, "reach": 82, "w": 76, "h": 118, "heavy": true, "tint": "#dceaff"},
	"knight": {"ai": "walk", "hp": 84, "dmg": 16, "spd": 124, "reach": 100, "w": 58, "h": 116, "heavy": true, "tint": "#5d5a8a"},
	"spider": {"ai": "walk", "hp": 36, "dmg": 10, "spd": 178, "reach": 120, "lunge": 360, "w": 96, "h": 58, "tint": "#5a3a8a"}, "scorpion": {"ai": "walk", "hp": 54, "dmg": 13, "spd": 118, "reach": 112, "w": 104, "h": 60, "tint": "#d8743a"},
	"skeleton": {"ai": "shoot", "hp": 38, "dmg": 10, "spd": 78, "shot": "arrow", "w": 50, "h": 108, "tint": "#ece4d0"}, "robot": {"ai": "shoot", "hp": 72, "dmg": 13, "spd": 70, "shot": "plasma", "w": 58, "h": 112, "heavy": true, "tint": "#9aa8c8"},
	"bat": {"ai": "fly", "hp": 24, "dmg": 8, "w": 62, "h": 54, "tint": "#8f5ce0"}, "ghost": {"ai": "fly", "hp": 38, "dmg": 10, "w": 54, "h": 74, "tint": "#b8e8ff"},
	"imp": {"ai": "gunfly", "hp": 38, "dmg": 11, "shot": "fire", "w": 56, "h": 66, "tint": "#e84a3a"}, "drone": {"ai": "gunfly", "hp": 44, "dmg": 12, "shot": "laser", "w": 66, "h": 48, "tint": "#9aa8c8"},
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
var rd := {}              # region data
var ri := 0
var war := false
var wave := 0
var queue := []           # monsters still to arrive in this wave
var spawn_t := 1.0
var rest_t := 2.2
var eshots := []          # {p, v, dmg, k, life}
var layers: Node2D
var wid := ""             # weapon in hand
var cry := 0.0            # battle-cry cooldown
var mic_btn: Button
var _noise := 0.1
var _far: Texture2D
var _mid: Texture2D
var _gnd: Texture2D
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
	war = Nav.args.get("war", false)
	rd = Game.region(region)
	ri = Game.REGIONS.find(rd)
	diff = 1.0 + ri * 0.2 + (stage - 1) * 0.1
	Snd.music("battle")
	bgr.texture = load("res://assets/stage/sky_%s.webp" % region)
	_far = load("res://assets/stage/far_%s.webp" % region)
	_mid = load("res://assets/stage/mid_%s.webp" % region)
	_gnd = load("res://assets/stage/gnd_%s.webp" % region)
	mhp = Game.max_hp()
	hp = mhp
	layers = Node2D.new()
	root.add_child(layers)
	layers.draw.connect(_draw_layers)
	world = Node2D.new()
	root.add_child(world)
	ground = Node2D.new()
	ground.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	world.add_child(ground)
	ground.draw.connect(_draw_ground)
	if war: _make_war()
	elif region == "fortress" or stage == 3: _make_arena()
	else: _make_stage()
	for id in Game.s.party:
		var a := actor_at(world, Actor.make(id, true), Vector2(60, GY))
		mates.append({"a": a, "x": pos.x - 60 - mates.size() * 50, "y": GY, "cd": 1.0, "slip": 0.0, "talk": randf_range(5, 11)})
	pl = actor_at(world, Actor.player(true), pos)
	wid = Game.weapon()
	fx = Node2D.new()
	fx.z_index = 5
	world.add_child(fx)
	fx.draw.connect(_draw_fx)
	_make_hud()

func _exit_tree() -> void:
	Mic.stop()

func _make_stage() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash(region) + stage * 77
	length = 4700.0 + stage * 1300 + ri * 200
	var x := -900.0
	var first := true
	while x < length:
		var w := 900.0 if first else r.randf_range(480, 860)
		var x1 := minf(x + w + (900 if first else 0), length + 700)
		if length - x1 < 500: x1 = length + 900
		segs.append([x, x1])
		if not first:
			var n := 1 + int(r.randf() < 0.45 + ri * 0.05) + int(r.randf() < ri * 0.05)
			for q in n:
				_foe(rd.mobs[r.randi() % rd.mobs.size()], clampf(r.randf_range(x + 160, x1 - 90), x + 60, length - 150))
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
	_add_boss(850.0 + ri * 390.0, 940)
	need = 1

func _add_boss(health: float, x: float) -> void:
	boss = _foe("boss", x)
	boss.mhp = health
	boss.hp = health
	boss_mode = "wait"
	boss_t = 2.0

func _make_war() -> void:
	length = 2300.0
	pos.x = 1100
	safe_x = 1100
	segs.append([-1200, 3500])
	for x in [330, 760, 1330, 1770]: plats.append(Rect2(x, GY - 116, 210, 22))
	plats.append(Rect2(1040, GY - 214, 230, 22))

func _foe(k: String, x: float) -> Foe:
	var f := Foe.new()
	f.kind = k
	f.position = Vector2(x, GY)
	f.home = x
	if k == "boss":
		f.sheet = rd.boss
		f.dmg = 12 + ri * 1.3
		f.w = 190; f.h = 225
	else:
		var m: Dictionary = MOB[k]
		f.m = m
		f.w = m.w; f.h = m.h
		f.mhp = m.hp * diff
		f.dmg = m.dmg * (1.0 + (diff - 1.0) * 0.5)
		if m.ai.contains("fly"): f.position.y = GY - 150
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
	if boss or war:
		ui_boss = bar(root, Rect2(370, 38, 540, 30), 1.0, "#e0308a")
		ui_bl = label(root, Rect2(370, 4, 540, 34), "", 22, "#ffd77a")
		for x in [0.66, 0.33]:
			var m := ColorRect.new()
			m.color = Color.WHITE
			add_to(m, Rect2(540 * x, 3, 3, 24), ui_boss)
		ui_boss.visible = boss != null
		ui_bl.visible = boss != null
	mic_btn = icon_btn(root, Vector2(1216, 136), "mic", "navy", _toggle_mic, 50)
	for i in mates.size():
		avatar(root, Vector2(20 + i * 56, 96), mates[i].a.who, 46)
	pad = Pad.new()
	root.add_child(pad)
	pad.add("attack", Vector2(1156, 456), 58, "sword", "#c98a10", 0.3)
	pad.btns.attack.auto = true
	pad.add("swap", Vector2(944, 428), 32, "repeat", "#3a55c8", 0.25)
	pad.add("jump", Vector2(1040, 506), 44, "arrow-up", "#2f6bff")
	pad.add("dash", Vector2(1046, 398), 36, "footprints", "#22a65a", 1.1)
	pad.add("skill", Vector2(1126, 344), 36, "zap", "#8a3ff0", 5.0)
	pad.add("star", Vector2(1214, 334), 36, "star", "#e0308a", 9.0)
	pad.add("potion", Vector2(944, 512), 32, "heart", "#d8322f", 1.0, str(Game.count("potion")))
	pad.hit.connect(_act)
	_equip(wid)
	_hud()

func _hud() -> void:
	ui_hp.v = hp / mhp
	ui_hpl.text = "%d / %d" % [ceili(hp), int(mhp)]
	ui_c.text = str(got)
	if ui_boss:
		ui_boss.visible = boss != null
		ui_bl.visible = boss != null
	if boss:
		ui_boss.v = boss.hp / boss.mhp
		ui_bl.text = "%s  •  الطور %d" % [rd.bn, _phase()]
	if war: ui_q.text = "الموجة %d  •  بقي %d" % [maxi(1, wave), foes.size() + queue.size()]
	elif boss: ui_q.text = "اهزم %s" % rd.bn
	else: ui_q.text = "اهزم الوحوش %d/%d" % [mini(kills, need), need] if kills < need else "اصل إلى الراية!"

func _equip(id: String) -> void:
	wid = id
	pl.weapon = id
	pl.aim = 0
	var w: Dictionary = Game.ITEMS[id]
	pad.btns.attack.max = w.cd
	pad.btns.attack.icon = load("res://assets/icons/%s.svg" % ("sword" if w.kind == "melee" else "crosshair" if w.kind == "gun" else "target"))

func _toggle_mic() -> void:
	if Mic.on:
		Mic.stop()
		toast("صرخة الحرب متوقفة", "mic-off")
	elif Mic.ask():
		Mic.start()
		toast("اصرخ في المايك لتدفع الوحوش بعيداً!", "mic")
	else:
		toast("اسمح باستخدام المايك ثم اضغط الزر مجدداً", "mic")
	_btn_style(mic_btn, "green" if Mic.on else "navy", 25)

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
		"attack": _attack()
		"swap":
			var all := Game.weapons()
			if all.size() < 2: return
			Game.s.weapon = all[(all.find(wid) + 1) % all.size()]
			_equip(Game.s.weapon)
			Snd.sfx("swap")
			_pop(pos + Vector2(0, -150), Game.ITEMS[wid].name, "#ffd77a")
		"skill":
			pl.atk = 1.0
			Snd.sfx("magic")
			shots.append({"p": pos + Vector2(pl.face * 40, -60), "v": Vector2(pl.face * 720, 0), "dmg": Game.power() * 2.4, "me": true, "r": 46, "life": 0.8, "pierce": true, "hit": [], "k": "wave"})
		"star":
			Snd.sfx("boom")
			shake = 9
			burst(pos + Vector2(0, -60), ["#ffc83a", "#ff5fa8", "#ffffff"], 34, world)
			_melee(Rect2(pos.x - 210, pos.y - 230, 420, 260), Game.power() * 2.8)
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

func _attack() -> void:
	var w: Dictionary = Game.ITEMS[wid]
	pl.atk = 1.0
	if w.kind == "melee":
		Snd.sfx("slash", randf_range(0.9, 1.15) * (0.75 if w.cd > 0.5 else 1.0))
		var r: float = w.reach
		_melee(Rect2(pos.x - 14 if pl.face > 0 else pos.x + 14 - r, pos.y - 132, r, 146), Game.atk(wid), w.get("fx", ""))
		match w.get("fx", ""):
			"quake":
				shake = 10
				Snd.sfx("boom", 1.3)
				_melee(Rect2(pos.x - 230, GY - 60, 460, 70), Game.atk(wid) * 0.4)
				burst(pos + Vector2(pl.face * 70, -8), ["#8fe4ff", "#ffffff", "#ffb52e"], 14, world)
			"wave":
				shots.append({"p": pos + Vector2(pl.face * 60, -58), "v": Vector2(pl.face * 820, 0), "dmg": Game.atk(wid) * 0.5, "me": true, "r": 34, "life": 0.45, "pierce": true, "hit": [], "k": "wave"})
		return
	pl.aim = _aim()
	Snd.sfx(w.get("snd", "shoot" if w.kind == "bow" else "magic"), randf_range(0.92, 1.1))
	if w.get("snd", "") in ["shotgun", "rocket"]: shake = maxf(shake, 5)
	for i in int(w.get("n", 1)):
		var a: float = pl.aim + randf_range(-1, 1) * w.get("spread", 0.0)
		var v := Vector2(cos(a) * pl.face, sin(a))
		shots.append({"p": pos + Vector2(pl.face * 6, -66) + v * (w.get("tip", 26) + 14), "v": v * w.spd * randf_range(0.94, 1.0), "dmg": Game.atk(wid), "me": true, "r": 22 if w.shot != "bullet" else 13,
			"life": w.get("life", 0.8), "pierce": w.get("pierce", false), "hit": [], "k": w.shot, "boom": w.get("boom", 0)})

## Points ranged weapons at the closest monster in front of the player.
func _aim() -> float:
	var best := 0.0
	var bd := 680.0
	for f in foes:
		var v: Vector2 = f.box().get_center() - (pos + Vector2(0, -64))
		if signf(v.x) == pl.face and v.length() < bd and absf(v.y) < absf(v.x) * 1.4 + 30:
			bd = v.length()
			best = clampf(atan2(v.y, absf(v.x)), -0.95, 0.7)
	return best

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

func _melee(r: Rect2, dmg: float, effect := "") -> void:
	var any := false
	for f in foes.duplicate():
		if f.hp > 0 and r.intersects(f.box()):
			if effect == "ice": f.stun = 0.9; f.cold = 0.9
			if effect == "fire": f.burn = 2.0
			_hurt_foe(f, dmg, signf(f.position.x - pos.x))
			any = true
	if any: shake = maxf(shake, 4)

func _hurt_foe(f: Foe, dmg: float, dirx: float, mine := true) -> void:
	var crit := randf() < 0.15
	dmg = dmg * randf_range(0.9, 1.1) * (1.8 if crit else 1.0)
	f.hp -= dmg
	f.flash = 1.0
	if f.kind != "boss":
		if not f.m.get("heavy", false):
			f.vel = Vector2(dirx * 210, -170)
			f.stun = maxf(f.stun, 0.28)
			f.st = 0
		elif f.st != 1: f.vel.x = dirx * 90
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
	burst(f.box().get_center(), ["#ffc83a", "#ffffff", f.tint()], 70 if b else 18, world)
	Snd.sfx("boom" if b else ("pop" if f.m.ai == "hop" else "growl"), 1.0 if b else randf_range(1.0, 1.4))
	for i in 12 if b else 3: coins.append(Vector2(clampf(f.position.x + (i - (5.5 if b else 1.0)) * 24, 40, length - 20), minf(f.position.y, GY) - 30))
	f.queue_free()
	if b:
		boss = null
		zones.clear(); waves.clear(); eshots.clear()
		shake = 20
		if region == "fortress" and not war: Game.award("boss")
		if not war:
			for q in foes: q.queue_free()
			foes.clear()
			_win()
	_hud()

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
	if war: Game.s.stats.waves = maxi(int(Game.s.stats.waves), wave)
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
	var bonus := int((130 if first else 45) * diff) + (150 if stage == 3 and first else 0) + (600 if region == "fortress" and first else 0)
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
	var nx := {"region": region, "stage": stage + 1}
	if region == "fortress": nx = {"region": region, "war": true}
	elif stage == 3: nx = {"region": Game.REGIONS[ri + 1].id, "stage": 1}
	var next := Nav.go.bind("adventure", nx, false)
	if stage == 3 and region != "fortress" and not Game.region_open(Game.REGIONS[ri + 1]): next = Nav.go.bind("world_map", {}, false)
	var lay := dialog("انتصار!", "\n\nعملات %d + مكافأة %d%s" % [got, bonus, "\nصعدت إلى المستوى %d!" % Game.s.lvl if up else ""], [["التالي", "gold", next], ["إعادة", "blue", func(): Nav.go("adventure", Nav.args, false)], ["المتجر", "green", func(): Nav.go("store", {"tab": 0}, false)], ["الخريطة", "navy", func(): Nav.go("world_map", {}, false)]])
	for i in 3:
		img_icon(lay.get_child(1), Rect2(230 + i * 62, 62, 54, 54), "star", "#ffc83a" if i < stars else "#4a5070")

func _lose() -> void:
	over = true
	pl.anim = "slip"
	Snd.sfx("lose")
	_keep_quiet()
	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree(): return
	if war:
		var pay := wave * 30
		Game.add_coins(pay)
		var rec := Game.best_score("war", wave)
		Game.save()
		dialog("رقم قياسي جديد!" if rec else "انتهت الحرب", "وصلت إلى الموجة %d وهزمت %d وحشاً.\nعملات %d + مكافأة %d" % [wave, kills, got, pay], [["حرب جديدة", "gold", func(): Nav.go("adventure", Nav.args, false)], ["الأسلحة", "blue", func(): Nav.go("store", {"tab": 0}, false)], ["القائمة", "navy", Nav.home]])
		return
	dialog("سقطت... لكن بأناقة!", "احتفظت بالعملات التي جمعتها. جرّب المراوغة والجرعات.", [["حاول مجدداً", "gold", func(): Nav.go("adventure", Nav.args, false)], ["المتجر", "blue", func(): Nav.go("store", {"tab": 5}, false)], ["القائمة", "navy", Nav.home]])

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
		if f.burn > 0:
			f.burn -= d
			f.hp -= Game.power() * 0.7 * d
			if f.hp <= 0:
				if f.kind != "boss" or not over: _kill(f)
				continue
		if f.kind == "boss": continue
		match f.m.ai:
			"hop": _slime(f, d)
			"fly", "gunfly": _fly(f, d)
			_: _walk(f, d)
	if war and not over: _war(d)
	if boss and not over: _boss(d)
	else: _waves(d)
	_shots(d)
	_eshots(d)
	cry = maxf(0, cry - d)
	if Mic.on:      # a shout is loud and clearly above the usual noise (music, room)
		if Mic.level > 0.35 and Mic.level > _noise * 2.0 and cry <= 0 and not over: battle_cry()
		_noise = lerpf(_noise, Mic.level, minf(1, d * 0.7))
		mic_btn.modulate = Color(1, 1, 1).lerp(Color(1.7, 1.7, 1.0), Mic.level)
	combo_t -= d
	if combo_t <= 0 and combo > 0:
		combo = 0
		ui_combo.text = ""
	ui_combo.scale = ui_combo.scale.lerp(Vector2.ONE, d * 9)
	cam = lerpf(cam, clampf(pos.x - 470 + pl.face * 50, -230 if not boss else -60, maxf(0, length - (980 if not war and need > 1 else 1220))), minf(1, d * 6))
	shake = maxf(0, shake - d * 26)
	world.position = Vector2(-cam, 0) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	var k := maxf(0, cam) / maxf(1, length)
	bgr.offset_left = -170 * k
	bgr.offset_right = 170 * (1 - k)
	fx.queue_redraw()
	layers.queue_redraw()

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
	if not war and stage != 3 and region != "fortress" and pos.x > length - 40:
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
			var chase := (war or absf(dx) < 420) and absf(pos.y - f.position.y) < 230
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

## Ground monsters: approach, wind up (visible warning), strike, rest.
func _walk(f: Foe, d: float) -> void:
	f.stun -= d
	f.cd -= d
	f.tm -= d
	f.vel.y += GRAV * d
	var dx := pos.x - f.position.x
	var dy := pos.y - f.position.y
	var gun: bool = f.m.ai == "shoot"
	if f.stun <= 0:
		match f.st:
			0:
				var chase := (war or absf(dx) < 560) and not over
				var dir := signf(dx) if chase else (1.0 if f.position.x < f.home - 60 else (-1.0 if f.position.x > f.home + 60 else f.face))
				f.face = dir
				var go := 1.0 if chase else 0.45
				if gun and chase:
					if absf(dx) < 170: go = -1.0
					elif absf(dx) < 400: go = 0.0
				elif chase and absf(dx) < f.m.reach * 0.62: go = 0.0
				f.vel.x = dir * f.m.spd * go
				if chase and f.cd <= 0 and ((gun and absf(dx) < 470) or (not gun and absf(dx) < f.m.reach and absf(dy) < 120)):
					f.st = 1
					f.tm = 0.62 if gun or f.m.get("heavy", false) else 0.45
			1:
				f.vel.x = 0
				if f.tm <= 0:
					f.st = 2
					f.tm = 0.24
					if gun: _eshoot(f)
					else:
						Snd.sfx("swing", 0.8)
						f.vel.x = f.face * f.m.get("lunge", 90)
						var r := Rect2(f.position.x if f.face > 0 else f.position.x - f.m.reach, f.position.y - f.h - 6, f.m.reach, f.h + 12)
						if not over and r.intersects(_me()): _hurt(f.dmg, f.position.x)
			2:
				if f.tm <= 0:
					f.st = 3
					f.tm = 0.4
			3:
				f.vel.x = 0
				if f.tm <= 0:
					f.st = 0
					f.cd = randf_range(0.5, 1.3) + (0.8 if gun else 0.0)
	_ground_move(f, d)

func _ground_move(f: Foe, d: float) -> void:
	var nx := clampf(f.position.x + f.vel.x * d, -260, length + 260)
	if _floor_at(nx, GY, GY) == INF:
		nx = f.position.x
		if f.st == 0: f.face = -f.face; f.home = f.position.x + f.face * 90
	f.position.x = nx
	var ny := f.position.y + f.vel.y * d
	f.on_floor = ny >= GY
	f.position.y = minf(ny, GY)
	if f.on_floor:
		f.vel.y = 0
		if f.stun > 0: f.vel.x *= 0.8

func _me() -> Rect2:
	return Rect2(pos.x - 17, pos.y - 110, 34, 108)

## Flying monsters hover over pits and platforms, then swoop or shoot.
func _fly(f: Foe, d: float) -> void:
	f.stun -= d
	f.cd -= d
	f.tm -= d
	var gun: bool = f.m.ai == "gunfly"
	var to := pos - f.position
	if f.stun > 0:
		f.vel = f.vel.lerp(Vector2.ZERO, d * 5)
	else:
		match f.st:
			0:
				var chase := (war or absf(to.x) < 620) and not over
				var side := -signf(to.x) if to.x != 0 else 1.0
				var tx := pos.x + side * (270 if gun else 130) if chase else f.home
				var ty := (pos.y - 105 if chase else GY - 140) + sin(clock * 2.6 + f.home) * 24
				f.face = signf(to.x) if chase else f.face
				f.vel = f.vel.lerp(Vector2(clampf((tx - f.position.x) * 2, -210, 210), clampf((ty - f.position.y) * 2.4, -190, 190)), minf(1, d * 4))
				if chase and f.cd <= 0 and absf(to.x) < (440 if gun else 230):
					f.st = 1
					f.tm = 0.5
			1:
				f.vel = f.vel.lerp(Vector2(-f.face * 30, -40), d * 6)
				if f.tm <= 0:
					f.st = 2
					f.tm = 0.25 if gun else 0.7
					if gun: _eshoot(f)
					else: f.vel = (to + Vector2(0, -14)).normalized() * 410
			2:
				if not gun and not over and f.box().grow(-4).intersects(_me()): _hurt(f.dmg, f.position.x)
				if f.tm <= 0:
					f.st = 0
					f.cd = randf_range(1.1, 2.2)
	f.position += f.vel * d
	f.position.y = clampf(f.position.y, 90, GY + 4)

func _eshoot(f: Foe) -> void:
	var from := f.position + Vector2(f.face * 34, -f.h * 0.62)
	var v := (pos + Vector2(0, -56) - from).normalized()
	if f.m.ai == "shoot": v = Vector2(f.face, clampf(v.y, -0.35, 0.2)).normalized()
	eshots.append({"p": from, "v": v * (430 if f.m.shot in ["arrow", "laser"] else 330), "dmg": f.dmg, "k": f.m.shot, "life": 2.4})
	Snd.sfx({"arrow": "shoot", "laser": "laser", "plasma": "laser", "fire": "magic"}[f.m.shot], 0.8)

func _eshots(d: float) -> void:
	for s in eshots.duplicate():
		s.p += s.v * d
		s.life -= d
		if not over and _me().grow(7).has_point(s.p):
			if inv <= 0: _hurt(s.dmg, s.p.x - s.v.x)
			s.life = 0
		if s.p.y > GY - 4: 
			s.life = 0
			burst(s.p, [SHOT[s.k], "#ffffff"], 5, world)
		if s.life <= 0: eshots.erase(s)
const SHOT := {"arrow": "#ffe0a0", "laser": "#ff3b5e", "plasma": "#ff4d9a", "fire": "#ff7a2a", "venom": "#8ae03a", "frost": "#8fe4ff", "orb": "#a06aff", "rock": "#9aa0c4"}

## War mode: endless waves from both sides, a boss every fifth wave.
func _war(d: float) -> void:
	if queue.is_empty() and foes.is_empty():
		rest_t -= d
		if rest_t <= 0:
			wave += 1
			rest_t = 3.2
			diff = 1.0 + ri * 0.13 + (wave - 1) * 0.09
			var all := MOB.keys()
			for i in mini(4 + wave, 18): queue.append(rd.mobs.pick_random() if randf() < 0.75 or wave < 4 else all.pick_random())
			if wave % 5 == 0: queue.append("boss")
			_banner("الموجة %d" % wave if wave % 5 else "الموجة %d: %s!" % [wave, rd.bn])
			Snd.sfx("horn")
			_hud()
		return
	spawn_t -= d
	if queue.is_empty() or spawn_t > 0 or foes.size() >= mini(3 + wave / 2, 7): return
	spawn_t = maxf(0.45, 1.1 - wave * 0.04)
	var k: String = queue.pop_front()
	var side := -1.0 if (randf() < 0.5 and pos.x > 200) or pos.x > length - 200 else 1.0
	var x := clampf(pos.x + side * 760, -200, length + 200)
	if k == "boss":
		_add_boss(600.0 + ri * 110 + wave * 100, clampf(x, 200, length - 200))
		Snd.sfx("roar")
	else: _foe(k, x)
	_hud()
	if queue.is_empty(): _wave_done()

## Runs once per wave: waits for the last monster, then rewards the player.
func _wave_done() -> void:
	var w := wave
	while is_inside_tree() and not over and not foes.is_empty(): await get_tree().process_frame
	if not is_inside_tree() or over: return
	var bonus := 15 + w * 5
	got += bonus
	hp = minf(mhp, hp + mhp * 0.22)
	Game.s.stats.waves = maxi(int(Game.s.stats.waves), w)
	Game.best_score("war", w)
	if w >= 10: Game.award("war")
	if Game.add_xp(16 + w * 4): _pop(pos + Vector2(0, -160), "المستوى %d!" % Game.s.lvl, "#8fe4ff")
	Snd.sfx("win", 1.2)
	_banner("صمدت!  +%d عملة" % bonus)
	_hud()

func _banner(t: String) -> void:
	var l := label(root, Rect2(290, 120, 700, 90), t, 52, "#ffd77a")
	l.pivot_offset = Vector2(350, 45)
	l.scale = Vector2(1.7, 1.7)
	l.modulate.a = 0
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.15)
	tw.parallel().tween_property(l, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.2)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)

## Shouting into the microphone pushes every nearby monster away.
func battle_cry() -> void:
	cry = 6.0
	Snd.sfx("roar", 1.3)
	Game.vibe(60)
	shake = 13
	pl.anim = "cheer"
	_emote_t = 0.5
	say(world, pos + Vector2(0, -150), "هااااا!", 0.8)
	for i in 3: waves.append({"x": pos.x, "v": 0.0, "life": 0.45 - i * 0.1, "ring": true})
	for f in foes.duplicate():
		if f.position.distance_to(pos) < 480:
			_hurt_foe(f, Game.power() * 1.5, signf(f.position.x - pos.x))
			if f.kind != "boss" and is_instance_valid(f):
				f.vel = Vector2(signf(f.position.x - pos.x) * 420, -220)
				f.stun = 0.9
				f.st = 0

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
		var mw: Dictionary = Game.ITEMS[a.weapon]
		var far: bool = mw.kind != "melee"
		var stand := (56.0 if tgt.kind != "boss" else 130.0) if tgt else 0.0
		if far and tgt: stand = 230.0 + i * 40
		if tgt: tx = tgt.position.x - signf(tgt.position.x - m.x) * stand
		var dx: float = tx - m.x
		var mv := clampf(dx * 5, -390, 390)
		m.x += mv * d
		if absf(pos.x - m.x) > 900: m.x = pos.x - 200
		var solid := _floor_at(m.x, GY, GY) < INF
		m.y = move_toward(m.y, GY if solid else GY - 70, 420 * d)
		a.position = Vector2(m.x, m.y)
		a.anim = "jump" if m.y < GY - 4 else ("run" if absf(mv) > 45 else "idle")
		a.face = (1 if tgt.position.x > m.x else -1) if tgt else (1 if mv > 0 else -1) if absf(mv) > 20 else pl.face
		if tgt and m.cd <= 0 and absf(dx) < (140 if far else 60):
			m.cd = 1.15
			a.atk = 1.0
			if far:
				var at: Vector2 = a.position + Vector2(a.face * 46, -66)
				var v: Vector2 = (tgt.box().get_center() - at).normalized()
				a.aim = clampf(atan2(v.y, absf(v.x)), -0.9, 0.7)
				shots.append({"p": at, "v": v * mw.spd, "dmg": Game.power() * 0.5, "me": false, "r": 16, "life": 0.6, "pierce": false, "hit": [], "k": mw.shot, "boom": 0})
				Snd.sfx(mw.get("snd", "shoot"), 1.3)
			elif absf(tgt.position.y - m.y) < 130: _hurt_foe(tgt, Game.power() * 0.55, a.face, false)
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
				boss_mode = ["slam", "rocks", "leap", "shoot"].pick_random()
				boss_t = 1.05 - ph * 0.15
				if boss_mode == "rocks":
					for i in 2 + ph: zones.append({"x": clampf(pos.x + (i - (1 + ph) / 2.0) * 165 + randf_range(-30, 30), 60, length - 40), "w": 58.0, "t": 1.15 - ph * 0.08, "max": 1.15 - ph * 0.08, "dmg": boss.dmg})
				elif boss_mode == "leap":
					boss.home = clampf(pos.x, 150, length - 140)
					zones.append({"x": boss.home, "w": 135.0, "t": boss_t + 0.45, "max": boss_t + 0.45, "dmg": boss.dmg * 1.35})
		"slam":
			boss.rise = 26.0 * (1.0 - boss_t)
			if boss_t <= 0:
				boss.rise = 0
				Snd.sfx("boom")
				Game.vibe(30)
				shake = 14
				for s in [-1, 1]: waves.append({"x": boss.position.x + s * 110, "v": s * (330 + ph * 60), "life": 2.6})
				_rest(ph)
		"shoot":
			if boss_t <= 0:
				var from := boss.position + Vector2(boss.face * 90, -150)
				var a := (pos + Vector2(0, -60) - from).angle()
				for i in 2 + ph: eshots.append({"p": from, "v": Vector2.from_angle(a + (i - (1 + ph) / 2.0) * 0.24) * (320 + ph * 40), "dmg": boss.dmg * 0.8, "k": rd.boss_shot, "life": 3.0})
				Snd.sfx("roar", 1.2)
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
		_foe(rd.mobs.pick_random(), 80.0 if randf() < 0.5 else length - 80)
	if boss_mode != "air" and boss.box().grow_individual(-34, -30, -34, 0).intersects(Rect2(pos.x - 17, pos.y - 104, 34, 104)): _hurt(boss.dmg * 0.7, boss.position.x)
	for z in zones.duplicate():
		z.t -= d
		if z.t <= 0:
			zones.erase(z)
			shake = maxf(shake, 7)
			Snd.sfx("hit", 0.6)
			burst(Vector2(z.x, GY - 10), ["#8d93c6", "#5a5f8f", "#ffb52e"], 12, world)
			if absf(pos.x - z.x) < z.w + 8 and pos.y > GY - 105: _hurt(z.dmg, z.x)
	_waves(d)

func _waves(d: float) -> void:
	for w in waves.duplicate():
		w.x += w.v * d
		w.life -= d
		if w.life <= 0: waves.erase(w)
		elif not w.has("ring") and absf(w.x - pos.x) < 30 and pos.y > GY - 34: _hurt(12 + ri * 1.5, w.x)

func _rest(ph: int) -> void:
	boss_mode = "wait"
	boss_t = 2.0 - ph * 0.4

func _shots(d: float) -> void:
	for s in shots.duplicate():
		for step in 2:       # two half steps, so fast bullets cannot skip a thin monster
			s.p += s.v * d * 0.5
			for f in foes.duplicate():
				if s.life > 0 and f.hp > 0 and not s.hit.has(f) and f.box().grow(s.r).has_point(s.p):
					s.hit.append(f)
					if s.get("boom", 0) == 0: _hurt_foe(f, s.dmg, signf(s.v.x), s.me)
					if not s.pierce: s.life = 0
		s.life -= d
		if s.p.y > GY: s.life = 0
		if s.life <= 0:
			shots.erase(s)
			if s.get("boom", 0) > 0: _explode(s.p, s.boom, s.dmg)

func _explode(at: Vector2, r: float, dmg: float) -> void:
	Snd.sfx("boom", 1.1)
	shake = maxf(shake, 12)
	burst(at, ["#ffd35a", "#ff7a2a", "#ffffff", "#5a4060"], 34, world)
	blasts.append({"p": at, "r": r, "t": 1.0})
	for f in foes.duplicate():
		if f.hp > 0 and f.box().grow(r * 0.8).has_point(at): _hurt_foe(f, dmg, signf(f.position.x - at.x))
var blasts := []

# --- drawing ---
func _draw_layers() -> void:
	for l in [[_far, 0.22], [_mid, 0.5]]:
		var x := fposmod(-cam * l[1], 1280.0)
		for i in range(-2, 3): layers.draw_texture_rect(l[0], Rect2(x + i * 1280.0, -72, 1281, 720), false)

func _draw_ground() -> void:
	ground.draw_rect(Rect2(-1200, GY + 22, length + 2600, 700), Color(0.05, 0.03, 0.14, 0.72))   # pits are dark
	for s in segs:
		var w: float = s[1] - s[0]
		ground.draw_rect(Rect2(s[0] - 4, GY + 2, w + 8, 700), Color("#17122e"))
		ground.draw_set_transform(Vector2(s[0], GY - 14), 0, Vector2(0.5, 0.5))
		ground.draw_texture_rect(_gnd, Rect2(0, 0, w * 2, 839), true)
		ground.draw_set_transform(Vector2.ZERO)
		for q in [[s[0], 1], [s[1], -1]]: ground.draw_rect(Rect2(q[0] - (0 if q[1] > 0 else 14), GY + 10, 14, 600), Color(0.05, 0.02, 0.15, 0.25))
	for p in plats:
		ground.draw_style_box(box("#17122e", "", 12, 0, 8), Rect2(p.position + Vector2(-4, 0), p.size + Vector2(8, 12)))
		ground.draw_texture_rect_region(_gnd, Rect2(p.position.x, p.position.y - 14, p.size.x, 44), Rect2(int(p.position.x) % 400, 0, p.size.x * 2, 88))
	if not war and stage != 3 and region != "fortress":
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
	for b in blasts.duplicate():
		b.t -= get_process_delta_time() * 4
		if b.t <= 0: blasts.erase(b); continue
		fx.draw_circle(b.p, b.r * (1.1 - b.t * 0.5), Color(1, 0.55, 0.15, b.t * 0.55))
		fx.draw_circle(b.p, b.r * (0.75 - b.t * 0.3), Color(1, 0.95, 0.7, b.t * 0.8))
	for s in eshots:
		var c := Color(SHOT[s.k])
		var dir: Vector2 = s.v.normalized()
		if s.k in ["arrow", "laser"]:
			fx.draw_line(s.p - dir * 30, s.p, Color("#17122e"), 9)
			fx.draw_line(s.p - dir * 28, s.p, c, 5 if s.k == "laser" else 3)
			fx.draw_circle(s.p, 5, Color.WHITE)
		else:
			for i in 4: fx.draw_circle(s.p - dir * i * 11, 14 - i * 3, Color(c, 0.75 - i * 0.18))
			fx.draw_circle(s.p, 12, Color("#17122e"))
			fx.draw_circle(s.p, 10, c)
			fx.draw_circle(s.p - Vector2(3, 3), 4.5, c.lerp(Color.WHITE, 0.75))
	for w in waves:
		if w.has("ring"):
			fx.draw_arc(pos + Vector2(0, -60), 480 * (1.0 - w.life / 0.45) + 40, 0, TAU, 48, Color(1, 0.85, 0.4, w.life * 1.8), 12, true)
			continue
		for i in 3:
			var h := 44.0 - i * 12
			var x: float = w.x - signf(w.v) * i * 22
			fx.draw_colored_polygon(PackedVector2Array([Vector2(x - 15, GY), Vector2(x, GY - h), Vector2(x + 15, GY)]), Color("#ffb52e") if i == 0 else Color("#ff7a3a"))
	for s in shots:
		var f := signf(s.v.x)
		var u: Vector2 = s.v.normalized()
		match s.k:
			"bullet":
				fx.draw_line(s.p - u * 34, s.p, Color(1, 0.75, 0.25, 0.45), 9)
				fx.draw_line(s.p - u * 20, s.p, Color("#fff3b0"), 5)
			"laser":
				fx.draw_line(s.p - u * 70, s.p, Color(0.2, 0.9, 1, 0.4), 16)
				fx.draw_line(s.p - u * 64, s.p, Color("#8ff4ff"), 8)
				fx.draw_line(s.p - u * 60, s.p, Color.WHITE, 3)
			"rocket":
				for i in 5: fx.draw_circle(s.p - u * (22 + i * 14), 10 - i, Color(1, 0.6 - i * 0.08, 0.2, 0.7 - i * 0.12))
				fx.draw_line(s.p - u * 20, s.p + u * 10, Color("#17122e"), 18)
				fx.draw_line(s.p - u * 18, s.p + u * 6, Color("#5d7a3c"), 12)
				fx.draw_circle(s.p + u * 9, 7, Color("#ff4a3a"))
			"arrow":
				fx.draw_line(s.p - u * 40, s.p, Color("#17122e"), 7)
				fx.draw_line(s.p - u * 40, s.p, Color("#ffe27a"), 3)
				var o := u.orthogonal()
				fx.draw_colored_polygon(PackedVector2Array([s.p + u * 14, s.p - u * 3 + o * 8, s.p - u * 3 - o * 8]), Color.WHITE)
			"orb":
				for i in 4: fx.draw_circle(s.p - Vector2(f * i * 13, sin(clock * 20 + i) * 4), 15 - i * 3, Color(0.72, 0.45, 1, 0.7 - i * 0.15))
				fx.draw_circle(s.p, 8, Color.WHITE)
			"wave":
				for i in 3: fx.draw_arc(s.p - Vector2(f * (30 + i * 9), 0), 58 - i * 5, -1.1 if f > 0 else PI - 1.1, 1.1 if f > 0 else PI + 1.1, 18, [Color.WHITE, Color("#8fe4ff"), Color("#6a5cff")][i], 13 - i * 3, true)
	var W: Dictionary = Game.ITEMS[wid]
	if pl.atk > 0.25 and W.kind == "melee":
		var col: Color = {"fire": Color(1, 0.55, 0.15), "ice": Color(0.55, 0.9, 1), "quake": Color(1, 0.8, 0.3), "wave": Color(0.9, 0.5, 1)}.get(W.get("fx", ""), Color(0.8, 0.94, 1))
		var a := lerpf(-1.9, 0.95, 1.0 - pow(pl.atk, 2.2))
		var pts := PackedVector2Array()
		for i in 15:
			var q := a - i * 0.13
			pts.append(pos + Vector2(0, -62) + Vector2(cos(q) * pl.face, sin(q)) * (W.reach * 0.86))
		for i in 14:
			fx.draw_line(pts[i], pts[i + 1], Color(col, pl.atk * (1 - i / 14.0) * 0.75), 24 - i * 1.5)
			fx.draw_line(pts[i], pts[i + 1], Color(1, 1, 1, pl.atk * (1 - i / 14.0)), 7 - i * 0.45)


class Foe extends Node2D:
	var kind := "green"
	var m := {}               # row of MOB
	var sheet := ""           # boss art
	var w := 72.0
	var h := 64.0
	var hp := 40.0
	var mhp := 40.0
	var dmg := 9.0
	var vel := Vector2.ZERO
	var on_floor := true
	var cd := randf() * 1.5
	var st := 0               # 0 move, 1 wind-up, 2 strike, 3 rest
	var tm := 0.0
	var stun := 0.0
	var cold := 0.0
	var burn := 0.0
	var home := 0.0
	var start := 0.0
	var face := -1.0
	var flash := 0.0
	var rise := 0.0
	var _t := randf() * 9.0
	var _tex: Texture2D
	func _ready() -> void:
		if kind == "boss": _tex = load("res://assets/art/golem.png") if sheet == "golem" else load("res://assets/mobs/b_%s.webp" % sheet)
		elif m.ai == "hop": _tex = load("res://assets/art/slime_%s.png" % kind)
		else: _tex = load("res://assets/mobs/m_%s.webp" % kind)
	func tint() -> String:
		return m.get("tint", "#8d93c6")
	func fly() -> bool:
		return m.get("ai", "").contains("fly")
	func box() -> Rect2:
		return Rect2(position.x - w / 2, position.y - h - (12 if fly() else 0), w, h)
	func _process(d: float) -> void:
		_t += d
		flash = maxf(0, flash - d * 6)
		cold = maxf(0, cold - d)
		queue_redraw()
	func _draw() -> void:
		var tone := Color.WHITE.lerp(Color(2.4, 2.4, 2.4), flash)
		if cold > 0: tone *= Color(0.5, 0.85, 1.5)
		elif burn > 0: tone *= Color(1.5, 0.75, 0.55)
		var par := get_parent().get_parent().get_parent()
		draw_set_transform(Vector2(0, 0 if kind == "boss" or not fly() else 392 - position.y), 0, Vector2(1, 0.2))
		draw_circle(Vector2.ZERO, w * 0.52, Color(0, 0, 0, 0.26))
		if kind == "boss" and sheet == "golem":
			draw_set_transform(Vector2(0, -rise), 0, Vector2((1 if face <= 0 else -1), 1.0 + sin(_t * 2.2) * 0.015))
			draw_texture_rect(_tex, Rect2(-168, -274, 336, 288), false, tone)
		elif kind != "boss" and m.ai == "hop":
			var k := clampf(-vel.y / 1500.0, -0.22, 0.25) if not on_floor else sin(_t * 5) * 0.05
			draw_set_transform(Vector2.ZERO, 0, Vector2((1 - k), 1 + k))
			draw_texture_rect(_tex, Rect2(-48, -76, 96, 83), false, tone)
		else:
			var u := _tex.get_width() / 640.0        # art pixels per unit
			var fr := 0
			var sc := 1.0
			if kind == "boss":
				sc = 1.95
				var mode: String = par.boss_mode if "boss_mode" in par else "wait"
				fr = int(_t * 7) % 6 if mode == "wait" else (7 if mode == "air" or par.boss_t < 0.18 else 6)
			elif st == 1: fr = 6
			elif st == 2: fr = 7
			elif fly() or absf(vel.x) > 8: fr = int(_t * (11 if fly() else 4.0 + m.get("spd", 90) / 22.0)) % 6
			var sq := 1.0 + sin(_t * 3) * 0.012
			draw_set_transform(Vector2(randf_range(-1.5, 1.5) if st == 1 else 0.0, -rise), 0, Vector2(sc if face >= 0 else -sc, sc * sq))
			var ox := -17.0 if fr == 7 else 0.0       # strike frames are drawn shifted to fit
			draw_texture_rect_region(_tex, Rect2(-80 - ox, -150, 160, 160), Rect2((fr % 4) * 160 * u, (fr / 4) * 160 * u, 160 * u, 160 * u), tone)
		draw_set_transform(Vector2.ZERO)
		if st == 1:
			draw_circle(Vector2(0, -h - 34), 13, Color("#17122e"))
			draw_circle(Vector2(0, -h - 34), 11, Color("#ff3b4e"))
			draw_line(Vector2(0, -h - 41), Vector2(0, -h - 33), Color.WHITE, 4)
			draw_circle(Vector2(0, -h - 28), 2.4, Color.WHITE)
		if hp < mhp and kind != "boss":
			draw_rect(Rect2(-32, -h - 20, 64, 9), Color("#17122e"))
			draw_rect(Rect2(-30, -h - 18, 60 * maxf(0, hp / mhp), 5), Color("#ff4d5e"))
