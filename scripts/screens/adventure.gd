extends Screen
## Side-scrolling battle: stages, long roads to a boss, and the endless war mode.

const GY := 392.0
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
	"monkey": {"ai": "walk", "hp": 46, "dmg": 11, "spd": 165, "reach": 84, "w": 52, "h": 84, "tint": "#a86a3a"}, "plant": {"ai": "shoot", "hp": 54, "dmg": 12, "spd": 0, "shot": "venom", "w": 56, "h": 106, "tint": "#e0406e"},
	"parrot": {"ai": "fly", "hp": 36, "dmg": 11, "w": 62, "h": 56, "tint": "#f0483a"}, "crab": {"ai": "walk", "hp": 66, "dmg": 13, "spd": 112, "reach": 92, "w": 92, "h": 58, "tint": "#f0583a"},
	"piranha": {"ai": "fly", "hp": 38, "dmg": 11, "w": 70, "h": 50, "tint": "#4ab8e8"}, "jelly": {"ai": "gunfly", "hp": 46, "dmg": 11, "shot": "plasma", "w": 60, "h": 84, "tint": "#e07af0"},
	"pirate": {"ai": "walk", "hp": 62, "dmg": 13, "spd": 135, "reach": 98, "w": 52, "h": 104, "tint": "#d8322f"}, "gunner": {"ai": "shoot", "hp": 58, "dmg": 13, "spd": 70, "shot": "arrow", "w": 54, "h": 104, "tint": "#2f7a6a"},
	"ginger": {"ai": "walk", "hp": 56, "dmg": 12, "spd": 130, "reach": 92, "w": 52, "h": 88, "tint": "#d8904a"}, "lolly": {"ai": "shoot", "hp": 48, "dmg": 12, "spd": 80, "shot": "plasma", "w": 50, "h": 104, "tint": "#ff4a7a"},
	"cupcake": {"ai": "gunfly", "hp": 50, "dmg": 12, "shot": "orb", "w": 56, "h": 74, "tint": "#ff9ad0"}, "mole": {"ai": "walk", "hp": 70, "dmg": 14, "spd": 112, "reach": 100, "w": 58, "h": 88, "tint": "#8a6a5a"},
	"rocky": {"ai": "walk", "hp": 112, "dmg": 18, "spd": 80, "reach": 96, "w": 80, "h": 108, "heavy": true, "tint": "#9a7a5c"}, "alien": {"ai": "shoot", "hp": 52, "dmg": 11, "spd": 90, "shot": "laser", "w": 48, "h": 106, "tint": "#6ad87a"},
	"brute": {"ai": "walk", "hp": 100, "dmg": 16, "spd": 100, "reach": 104, "w": 74, "h": 116, "heavy": true, "tint": "#b86ae0"}, "ufo": {"ai": "gunfly", "hp": 48, "dmg": 11, "shot": "laser", "w": 80, "h": 46, "tint": "#a0a8d8"},
}
const QUIPS := ["من سرق سيفي؟ آه... في يدي", "هل يمكننا أكل الجيلاتين؟", "أنا لا أهرب، أنا أتقدم للخلف!", "بطلي! انتبه خلفك", "رائحة كعك... أم وحش؟", "أسرع! العشاء يبرد", "هذه الضربة كانت مقصودة... أقسم"]

const VOICE := {"green": "v_slime", "purple": "v_slime", "ice": "v_slime", "fire": "v_slime", "goblin": "v_goblin", "imp": "v_goblin", "zombie": "v_zombie", "mummy": "v_zombie", "bones": "v_bones", "skeleton": "v_bones",
	"orc": "v_beast", "yeti": "v_beast", "knight": "clang", "spider": "v_bug", "scorpion": "v_bug", "robot": "v_robot", "drone": "v_robot", "bat": "v_bat", "ghost": "v_ghost",
	"monkey": "v_goblin", "plant": "v_bug", "parrot": "v_bat", "crab": "v_bug", "piranha": "v_slime", "jelly": "v_slime", "pirate": "v_goblin", "gunner": "v_goblin", "ginger": "v_bones", "lolly": "v_slime", "cupcake": "v_slime", "mole": "v_goblin", "rocky": "v_beast", "alien": "v_robot", "brute": "v_beast", "ufo": "v_robot"}
## What the road is made of in every region, besides one cave and the mazes.
const ROAD := {"forest": ["spikes", "crates", "rough", "rock", "spring"], "desert": ["rough", "spikes", "rock", "saw", "spring"], "swamp": ["rough", "spikes", "crates", "vent", "spring"], "ice": ["rough", "stal", "spikes", "crates", "spring"],
	"cave": ["stal", "saw", "spikes", "spring", "rock"], "city": ["saw", "crates", "vent", "spikes", "spring"], "grave": ["spikes", "rough", "saw", "stal", "spring"], "volcano": ["vent", "rock", "spikes", "rough", "spring"],
	"sky": ["spikes", "saw", "crates", "spring", "rock"], "fortress": ["saw", "vent", "spikes", "stal", "crates"],
	"jungle": ["gun", "spikes", "rough", "rock", "spring"], "sea": ["bubble", "spikes", "rough", "crates", "spring"], "pirate": ["gun", "crates", "saw", "spikes", "spring"],
	"candy": ["spring", "rough", "saw", "spikes", "rock"], "mine": ["cart", "rock", "stal", "spikes", "spring"], "space": ["gun", "vent", "saw", "crates", "spring"]}
## Maze riddles: the clue and the sign over the right door.
const RIDDLES := [["يظهر في الليل ويصير هلالاً", "moon"], ["تشرق كل صباح", "sun"], ["ينبض داخل صدرك", "heart"], ["لها خمسة رؤوس وتلمع", "star"], ["تنزل من الغيوم", "droplet"], ["تحرق الخشب", "flame"], ["يلبسه الملك", "crown"], ["يفتح الأقفال", "key"]]
const MOTE := {"forest": ["#d8ff9a", 1], "desert": ["#ffe0a0", 0], "swamp": ["#9aff8a", -1], "ice": ["#ffffff", 1], "cave": ["#c89aff", -1], "city": ["#c8d4ff", 0], "grave": ["#a8d8ff", -1], "volcano": ["#ff9a4a", -1], "sky": ["#ffffff", 0], "fortress": ["#ffb86a", -1],
	"jungle": ["#c8ff8a", 1], "sea": ["#d8ffff", -1], "pirate": ["#fff0c0", 0], "candy": ["#ff9ad8", 1], "mine": ["#ffd86a", -1], "space": ["#a8c8ff", 0]}

var grav := 1750.0
var auto := false         # the game plays by itself
var loop := false         # random play goes on after every round
var mod := ""
var journey := false      # the road ends in a boss arena
var lo := 0.0             # left end of the arena
var traps := []           # {k, x, ...}
var pk := []              # style of every platform: "", "crate", "move", "crumble"
var caves := []           # [x0, x1]
var mud := []             # [x0, x1, slippery]
var gates := []           # maze rooms: {x0, doors, wall, right, signs, clue, open}
var dyn: Node2D
var auto_btn: Button
var door_btn: Button
var ui_road: Bar
var items := []           # things to gather for a request: {p, what}
var goals := []           # side goals of this stage
var falls := 0
var potions := 0
var stars_used := 0
var opened := 0
var total := 1            # monsters on the road
var revived := false
var _t0 := 0.0
var _saved: Actor
var _glow := _radial(Color.WHITE, Color(1, 1, 1, 0), 0.0)
var _pr := {}             # props textures
var _step := 0.0
var jump_x := 0.0         # where the player last stood
var _met := false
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
var tier := 0.0         # difficulty of the region; climbs slowly in the far lands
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
	tier = ri if ri < 10 else 7.4 + (ri - 9) * 0.3
	diff = 1.0 + tier * 0.2 + (stage - 1) * 0.1
	journey = not war and (stage == 3 or region == "fortress")
	auto = Nav.args.get("auto", false)
	loop = Nav.args.get("loop", false)
	mod = Nav.args.get("mod", "")
	grav = rd.get("grav", 1750.0)
	if mod == "moon": grav = minf(grav, 1150.0)
	if not war: goals = Quests.goals(region, stage)
	for k in ["spikes", "saw", "boulder", "stal", "portal", "torch", "crate", "spring", "chest", "vent", "pillar", "gem", "cannon", "idol", "cart", "cage"] + Quests.ITEM.keys(): _pr[k] = load("res://assets/props/p_%s.webp" % k)
	for q in RIDDLES: _pr[q[1]] = load("res://assets/icons/%s.svg" % q[1])
	Snd.music("war" if war else rd.get("music", "cave" if region in ["cave", "grave"] else "battle"))
	Snd.ambient(region)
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
	dyn = Node2D.new()
	world.add_child(dyn)
	dyn.draw.connect(_draw_dyn)
	if war: _make_war()
	else: _make_stage()
	for id in Game.s.party:
		var a := actor_at(world, Actor.make(id, true), Vector2(60, GY))
		mates.append({"a": a, "x": pos.x - 60 - mates.size() * 50, "y": GY, "cd": 1.0, "slip": 0.0, "talk": randf_range(5, 11)})
	pl = actor_at(world, Actor.player(true), pos)
	wid = Game.weapon()
	if mod == "arms": wid = Game.ITEMS.keys().filter(func(k): return Game.ITEMS[k].cat == "weapon").pick_random()
	fx = Node2D.new()
	fx.z_index = 5
	world.add_child(fx)
	fx.draw.connect(_draw_fx)
	var vg := TextureRect.new()       # darker corners give the scene depth
	vg.texture = _radial(Color(0, 0, 0, 0), Color(0.03, 0.01, 0.08, 0.62), 0.55)
	vg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vg.mouse_filter = MOUSE_FILTER_IGNORE
	add_to(vg, Rect2(-200, -160, 1680, 896), root)
	_make_hud()

static func _radial(a: Color, b: Color, start: float) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, a)
	g.set_color(1, b)
	g.set_offset(0, start)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0) if start == 0.0 else Vector2(0.98, 0.98)
	t.width = 256
	t.height = 256
	return t

func _exit_tree() -> void:
	Mic.stop()
	Snd.ambient("")

func _make_stage() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash(region) + stage * 77
	length = 3300.0 + ri * 130 if journey else 4700.0 + stage * 1300 + ri * 200
	var x := -900.0
	var n := 0
	var road: Array = ROAD[region].duplicate()
	var plan := []
	while plan.size() < 14: plan += road
	plan.insert(1, "cave")                       # every road has a cave and a maze
	plan.insert(3, "maze")
	if not journey: plan.insert(7, "cave")
	if not journey and ri > 3: plan.insert(9, "maze")
	while x < length:
		var k: String = "" if n == 0 else plan[(n - 1) % plan.size()]
		var w := r.randf_range(520, 860)
		if n == 0: w = 1800.0
		elif k == "cave": w = 1050.0
		elif k == "maze": w = 1150.0
		elif k == "spring": w = maxf(w, 640)
		var x1 := x + w
		if k != "maze" and not journey: x1 = minf(x1, length + 700)
		if length - x1 < 500:
			length = maxf(length, x1 + 60)
			x1 = length + 900
		segs.append([x, x1])
		if n > 0:
			var many := 1 + int(r.randf() < 0.45 + minf(tier, 8) * 0.05) + int(r.randf() < minf(tier, 7) * 0.05)
			for q in many: _foe(rd.mobs[r.randi() % rd.mobs.size()], clampf(r.randf_range(x + 220, x1 - 90), x + 120, length - 150))
			_feature(k, x, minf(x1, length), r)
			for i in 3: coins.append(Vector2(x + 40 + i * 36, GY - 34))
		if not k in ["cave", "maze", "spring", "crates"] and r.randf() < 0.8:
			var px := r.randf_range(x + 90, maxf(x + 100, x1 - 320))
			if px > 350 and px < length - 300:
				var pw := r.randf_range(150, 240)
				_plat(Rect2(px, GY - 112, pw, 22))
				for i in 4: coins.append(Vector2(px + 26 + i * (pw - 52) / 3.0, GY - 142))
				if r.randf() < 0.55:
					var p2 := Rect2(px + pw * 0.6 + 40, GY - 212, 140, 22)
					_plat(p2)
					for i in 3: coins.append(Vector2(p2.position.x + 30 + i * 40, GY - 244))
		x = x1
		if x >= length: break
		if n > 0 and n % 2 == 1:                  # a wide gap with a moving or crumbling step
			var gap := r.randf_range(300, 350)
			var mid := x1 + gap / 2
			var style := "move" if r.randf() < 0.5 else "crumble"
			_plat(Rect2(mid - 62, GY - 26, 124, 22), style)
			for i in 3: coins.append(Vector2(mid - 40 + i * 40, GY - 90))
			x += gap
		else:
			var gap := r.randf_range(105, 165)
			for i in 3: coins.append(Vector2(x1 + gap * (i + 0.5) / 3.0, GY - 120 - (24 if i == 1 else 0)))
			x += gap
		n += 1
	need = int(ceil(foes.size() * 0.6))
	total = maxi(1, foes.size())
	_requests(r)
	if journey:
		segs[-1][1] = length + 2600
		lo = length + 120
		length = lo + 1240
		_plat(Rect2(lo + 150, GY - 118, 190, 22))
		_plat(Rect2(lo + 940, GY - 118, 190, 22))
		need = 1
		if Nav.args.get("cp", false):             # beaten by the boss: start next to the arena
			pos.x = lo - 160
			safe_x = pos.x

## Puts the things that open requests ask for on this road.
func _requests(r: RandomNumberGenerator) -> void:
	for who in Quests.CHAIN:
		var c := Game.contract(who)
		if c.is_empty() or c.ready or c.q[2] != region or not c.q[0] in ["gather", "rescue"]: continue
		var spots := []
		for s in segs:
			var x: float = s[0] + 90
			while x < minf(s[1], length) - 90:
				if x > 420 and not traps.any(func(t): return absf(t.x - x) < 110) and not gates.any(func(g): return x > g.x0 and x < g.wall + 120) and not (c.q[0] == "rescue" and plats.any(func(q): return (q.r if q is Dictionary else q).grow(90).has_point(Vector2(x, GY - 200)))): spots.append(x)
				x += 70
		if spots.is_empty(): continue
		if c.q[0] == "rescue": traps.append({"k": "cage", "x": spots[int(spots.size() * 0.7)], "who": c.q[1], "face": load("res://assets/heads/%s.png" % Actor.head_id(c.q[1])), "hits": 0, "open": false})
		else:
			for i in mini(4, c.q[3] - c.n):
				var x: float = spots.pop_at(int(spots.size() * (i + r.randf()) / 4.0) % spots.size())
				items.append({"p": Vector2(x, GY - (46 if r.randf() < 0.6 else 150)), "what": c.q[1]})

func _strike_cage() -> void:
	for t in traps:
		if t.k == "cage" and not t.open and absf(t.x - pos.x) < 130 and absf(pos.y - GY) < 90:
			t.hits += 1
			t.shake = 1.0
			Snd.sfx("clang", 0.8 + t.hits * 0.1)
			burst(Vector2(t.x, GY - 70), ["#ffc83a", "#ffffff"], 8, world)
			if t.hits < 4: return
			t.open = true
			Snd.sfx("win")
			Game.s.stats.rescue += 1
			Game.contract_hit("rescue", t.who, region)
			_saved = actor_at(world, Actor.make(t.who), Vector2(t.x, GY))
			_saved.anim = "cheer"
			burst(Vector2(t.x, GY - 90), ["#ffc83a", "#ff5fa8", "#3aa0ff", "#35e06f"], 50, world)
			say(world, Vector2(t.x, GY - 150), ["أنقذتني! شكراً يا بطل", "أخيراً! كنت أعد القضبان", "كنت أعرف أنك ستأتي!"].pick_random(), 3.5)
			_banner("أنقذت %s!" % npc_name(t.who))

func _plat(r: Rect2, style := "") -> void:
	plats.append(r)
	pk.append({"k": style, "x": r.position.x, "y": r.position.y, "t": 0.0, "ph": plats.size() * 1.3})

func _feature(k: String, x: float, x1: float, r: RandomNumberGenerator) -> void:
	var w := x1 - x
	match k:
		"spikes":
			traps.append({"k": "spikes", "x": x + w * 0.42})
			if w > 700: traps.append({"k": "spikes", "x": x + w * 0.42 + 270})
		"cart": traps.append({"k": "saw", "art": "cart", "x": x + w * 0.5, "a": x + 160, "b": x1 - 140, "v": 150.0 + tier * 6})
		"gun": traps.append({"k": "gun", "x": x1 - 70, "t": 1.6, "art": "idol" if region == "jungle" else "cannon"})
		"bubble":
			traps.append({"k": "bubble", "x": x + 240})
			_plat(Rect2(x + 310, GY - 250, 210, 22))
			traps.append({"k": "chest", "x": x + 450, "y": GY - 250, "open": false})
			for i in 4: coins.append(Vector2(x + 240, GY - 80 - i * 48))
		"saw": traps.append({"k": "saw", "x": x + w * 0.5, "a": x + 150, "b": x1 - 130, "v": 105.0 + tier * 7})
		"rock", "stal":
			for i in 2 + int(ri > 4): traps.append({"k": k, "x": x + 190 + i * (w - 330) / 2.0, "y": -120.0, "v": 0.0, "st": 0, "t": 0.0})
		"vent":
			for i in 1 + int(w > 660): traps.append({"k": "vent", "x": x + w * 0.4 + i * 260, "ph": r.randf() * 3})
		"crates":
			var cx := x + w * 0.3
			for q in [[0, 1], [60, 2], [120, 3], [180, 2]]:
				_plat(Rect2(cx + q[0], GY - 60 * q[1], 60, 20), "crate")
			traps.append({"k": "chest", "x": cx + 150, "y": GY - 180, "open": false})
		"rough":
			mud.append([x + 110, x1 - 150, region == "ice"])
			for i in int(w / 190): _plat(Rect2(x + 130 + i * 170, GY - 38 - (i % 2) * 34, 84, 20), "stone")
		"spring":
			traps.append({"k": "spring", "x": x + 230, "t": 0.0})
			_plat(Rect2(x + 300, GY - 238, 200, 22))
			traps.append({"k": "chest", "x": x + 430, "y": GY - 238, "open": false})
			for i in 3: coins.append(Vector2(x + 230, GY - 120 - i * 46))
		"cave":
			caves.append([x + 50, x1 - 60])
			for i in 3: traps.append({"k": "stal", "x": x + 270 + i * 230, "y": -120.0, "v": 0.0, "st": 0, "t": 0.0})
			if ri > 1: traps.append({"k": "spikes", "x": x + 385})
			_plat(Rect2(x + 560, GY - 120, 170, 22))
			traps.append({"k": "chest", "x": x + 645, "y": GY - 120, "open": false})
			_foe("bat", x + 700)
		"maze":
			var g := {"x0": x, "doors": [x + 370, x + 560, x + 750], "wall": x + 900, "right": 0, "signs": [], "clue": "", "open": false}
			gates.append(g)
			_shuffle(g)

func _shuffle(g: Dictionary) -> void:
	var q := RIDDLES.duplicate()
	q.shuffle()
	g.right = randi() % 3
	g.clue = q[0][0]
	g.signs = [q[1][1], q[2][1], q[2][1]]
	g.signs[2] = q[3][1]
	g.signs[g.right] = q[0][1]

## True when a closed maze wall stands between two points.
func walled(a: float, b: float) -> bool:
	for g in gates:
		if not g.open and (a < g.wall) != (b < g.wall): return true
	return false

func enter_door(g: Dictionary, i: int) -> void:
	if g.open or over: return
	Snd.sfx("portal")
	burst(pos + Vector2(0, -60), ["#b98aff", "#8fe4ff", "#ffffff"], 26, world)
	vel = Vector2.ZERO
	if i == g.right:
		g.open = true
		pos.x = g.wall + 80
		Game.s.stats.door += 1
		Game.task("door")
		_banner("خرجت من المتاهة!")
		got += 10
	else:
		pos.x = g.x0 + 90
		_foe(rd.mobs.pick_random(), g.x0 + 560)
		_shuffle(g)
		toast("باب خاطئ! اقرأ اللغز من جديد", "door-open")
	safe_x = pos.x
	for m in mates: m.x = pos.x - 50
	burst(pos + Vector2(0, -60), ["#b98aff", "#8fe4ff", "#ffffff"], 26, world)
	_hud()

func flame_on(t: Dictionary) -> bool:
	return fmod(clock + t.ph, 3.2) < 1.3

## Seconds until this vent burns again.
func flame_left(t: Dictionary) -> float:
	return 3.2 - fmod(clock + t.ph, 3.2)

func _traps(d: float) -> void:
	var me := _me()
	var hit := 8.0 + tier * 1.2
	for t in traps.duplicate():
		if absf(t.x - pos.x) > 900: continue
		if not t.has("seen") and not t.k in ["chest", "spring", "bubble", "cage"] and pos.x > t.x + 60:
			t.seen = true
			Game.task("trap")
			Game.s.stats.trap += 1
		match t.k:
			"spikes":
				if pos.y > GY - 16 and absf(t.x - pos.x) < 46 and inv <= 0:
					_hurt(hit, t.x)
					if not over: vel.y = -470
					Snd.sfx("spike")
			"saw":
				t.x += t.v * d
				if t.x > t.b: t.v = -absf(t.v)
				elif t.x < t.a: t.v = absf(t.v)
				if me.grow(-2).intersects(Rect2(t.x - 32, GY - 62, 64, 60)):
					if inv <= 0: Snd.sfx("saw")
					_hurt(hit * 1.2, t.x)
			"rock", "stal":
				match t.st:
					0:
						if absf(t.x - pos.x) < 135:
							t.st = 1
							t.t = 0.7
							Snd.sfx("rock", 1.7)
					1:
						t.t -= d
						if t.t <= 0:
							t.st = 2
							t.y = -40.0
							t.v = 380.0
					2:
						t.v += 1500 * d
						t.y += t.v * d
						if me.intersects(Rect2(t.x - 30, t.y - 32, 60, 64)): _hurt(hit * 1.4, t.x)
						if t.y > GY - 34:
							t.st = 3
							t.t = 2.6
							Snd.sfx("rock")
							shake = maxf(shake, 7)
							burst(Vector2(t.x, GY - 14), ["#b8a894", "#6d6058", "#ffffff"], 14, world)
					3:
						t.t -= d
						if t.t <= 0: t.st = 0
			"vent":
				var on := flame_on(t)
				if on and not t.get("on", false) and absf(t.x - pos.x) < 500: Snd.sfx("flame", 0.8)
				t.on = on
				if on and absf(t.x - pos.x) < 30 and pos.y > GY - 160: _hurt(hit * 1.2, t.x)
			"gun":
				if pos.x < t.x - 60 and t.x - pos.x < 760 and not walled(pos.x, t.x):
					t.t -= d
					if t.t <= 0:
						t.t = 2.5
						eshots.append({"p": Vector2(t.x - 50, GY - 42), "v": Vector2(-330, 0), "dmg": hit * 0.9, "k": "dart" if t.art == "idol" else "ball", "life": 2.1})
						Snd.sfx("shoot" if t.art == "idol" else "boom", 0.9 if t.art == "idol" else 1.7)
			"bubble":
				if absf(t.x - pos.x) < 48 and pos.y > GY - 300 and (not auto or fmod(clock, 9) < 1.5):
					vel.y = move_toward(vel.y, -380.0, 4200 * d)
					on_floor = false
					jumps = 1
			"cage": t.shake = maxf(0, t.get("shake", 0.0) - d * 4)
			"spring":
				t.t = maxf(0, t.t - d * 3)
				if on_floor and pos.y > GY - 6 and absf(t.x - pos.x) < 26 and (not auto or fmod(clock, 9) < 0.1):
					vel.y = -1010
					on_floor = false
					jumps = 1
					t.t = 1.0
					Snd.sfx("spring")
			"chest":
				if not t.open and absf(t.x - pos.x) < 42 and absf(t.y - pos.y) < 66:
					t.open = true
					got += 12 + ri * 2
					gems += 1
					opened += 1
					Game.s.stats.chest += 1
					Game.task("chest")
					Snd.sfx("chest")
					_pop(Vector2(t.x, t.y - 90), "+1", "#7fe8ff")
					burst(Vector2(t.x, t.y - 40), ["#ffc83a", "#7fe8ff", "#ffffff"], 24, world)
					_hud()
	for i in plats.size():
		var q: Dictionary = pk[i]
		if q.k == "move":
			var nx: float = q.x + sin(clock * 1.1 + q.ph) * 70
			if on_floor and absf(pos.y - plats[i].position.y) < 3 and pos.x > plats[i].position.x - 14 and pos.x < plats[i].end.x + 14: pos.x += nx - plats[i].position.x
			plats[i].position.x = nx
		elif q.k == "crumble":
			if q.t > 0:
				q.t += d
				if q.t > 0.75 and plats[i].position.y < 2000:
					plats[i].position.y = 3000.0
					burst(Vector2(q.x + 62, q.y), ["#8a7c70", "#5a4e48"], 12, world)
				if q.t > 3.2:
					q.t = 0.0
					plats[i].position.y = q.y
			elif on_floor and absf(pos.y - q.y) < 3 and pos.x > q.x - 14 and pos.x < q.x + plats[i].size.x + 14:
				q.t = 0.01
				Snd.sfx("rock", 2.0)
	var show := false
	for g in gates:
		if g.open or pos.x < g.x0 or pos.x > g.wall: continue
		for i in 3:
			if absf(pos.x - g.doors[i]) < 48 and on_floor: show = true
	door_btn.visible = show and not over

func _door() -> void:
	for g in gates:
		for i in 3:
			if not g.open and absf(pos.x - g.doors[i]) < 48:
				enter_door(g, i)
				return
var gems := 0

## The road ends here: the way back closes and the boss appears.
func _meet_boss() -> void:
	_met = true
	Nav.args["cp"] = true
	for f in foes: f.queue_free()
	foes.clear()
	hp = minf(mhp, hp + mhp * 0.5)
	_add_boss(850.0 + tier * 390.0, lo + 960)
	Snd.music("boss")
	Snd.sfx("roar")
	Snd.sfx("door")
	shake = 14
	_banner(rd.bn)
	_hud()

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
	for x in [330, 760, 1330, 1770]: _plat(Rect2(x, GY - 116, 210, 22))
	_plat(Rect2(1040, GY - 214, 230, 22))
	for x in ([640, 1640] if region != "sea" else []): traps.append({"k": "vent", "x": float(x), "ph": x / 640.0})
	traps.append({"k": "spring", "x": 1155.0, "t": 0.0})

func _foe(k: String, x: float) -> Foe:
	var f := Foe.new()
	f.kind = k
	f.position = Vector2(x, GY)
	f.home = x
	if k == "boss":
		f.sheet = rd.boss
		f.dmg = 12 + tier * 1.3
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
	if journey or war:
		ui_boss = bar(root, Rect2(370, 38, 540, 30), 1.0, "#e0308a")
		ui_bl = label(root, Rect2(370, 4, 540, 34), "", 22, "#ffd77a")
		for x in [0.66, 0.33]:
			var m := ColorRect.new()
			m.color = Color.WHITE
			add_to(m, Rect2(540 * x, 3, 3, 24), ui_boss)
		ui_boss.visible = boss != null
		ui_bl.visible = boss != null
	if not war: ui_road = bar(q, Rect2(130, 48, 130, 16), 0.0, "#35c9ff")
	door_btn = btn(root, Rect2(540, 470, 200, 64), "ادخل الباب", "purple", _door, "door-open", 24)
	door_btn.visible = false
	auto_btn = btn(root, Rect2(850, 12, 74, 46), "تلقائي", "navy", func(): _set_auto(not auto), "", 15)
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
	_set_auto(auto)
	if not war and not Nav.args.get("cp", false): _show_goals()
	if mod != "": toast("مفاجأة الجولة: %s" % Game.MODS[mod][0], Game.MODS[mod][1])
	_hud()

## A card with the side goals, shown for the first seconds.
func _show_goals() -> void:
	var p := panel(root, Rect2(400, 100, 480, 176), "#0f1840d0", "#ffc83a", 18)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	label(p, Rect2(0, 4, 480, 36), rd.name + ("  •  الطريق إلى الزعيم" if journey else "  •  المرحلة %d" % stage), 21, "#ffd77a")
	var had := int(Game.s.goals.get(region + str(stage), 0))
	for i in 3:
		var got_it: bool = (had >> i) & 1
		img_icon(p, Rect2(436, 46 + i * 42, 28, 28), "check" if got_it else "target", "#5cff9a" if got_it else "#ffd77a")
		rlabel(p, Rect2(20, 42 + i * 42, 404, 36), Quests.goal_text(goals[i]), 20, "#a8b4d8" if got_it else "#ffffff")
	var tw := p.create_tween()
	tw.tween_interval(3.6)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)

func goal_met(g: Array) -> bool:
	match g[0]:
		"coins": return got >= g[1]
		"combo": return best_combo >= g[1]
		"nofall": return falls == 0
		"chests": return opened >= g[1]
		"fast": return clock - _t0 <= g[1]
		"nopotion": return potions == 0
		"hp": return hp >= mhp * g[1] / 100.0
		"star": return stars_used >= g[1]
	return kills * 100 >= total * int(g[1])

func _set_auto(on: bool) -> void:
	auto = on
	pad.auto = on
	if not on: pad.dir = 0.0
	_btn_style(auto_btn, "green" if on else "navy", 14)
	auto_btn.text = "تلقائي" if not on else "يعمل"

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
	elif journey: ui_q.text = "الطريق إلى %s" % rd.bn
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
			if all.size() < 2 and mod != "arms": return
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
			stars_used += 1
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
				potions += 1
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
	_strike_cage()
	if w.kind == "melee":
		Snd.sfx(w.get("snd", "slash"), randf_range(0.9, 1.15) * (0.75 if w.cd > 0.5 else 1.0))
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
	if w.get("snd", "") in ["shotgun", "rocket", "sniper"]: shake = maxf(shake, 5)
	for i in int(w.get("n", 1)):
		var a: float = pl.aim + randf_range(-1, 1) * w.get("spread", 0.0)
		var v := Vector2(cos(a) * pl.face, sin(a))
		shots.append({"p": pos + Vector2(pl.face * 7, -78) + v * (w.get("tip", 26) + 16), "v": v * w.spd * randf_range(0.94, 1.0), "dmg": Game.atk(wid), "me": true, "r": 22 if w.shot != "bullet" else 13,
			"life": w.get("life", 0.8), "pierce": w.get("pierce", false), "hit": [], "k": w.shot, "boom": w.get("boom", 0), "fx": w.get("fx", "")})
		if w.shot == "grenade": shots[-1].v.y -= 260

## Points ranged weapons at the closest monster in front of the player.
func _aim() -> float:
	var best := 0.0
	var bd := 680.0
	for f in foes:
		var v: Vector2 = f.box().get_center() - (pos + Vector2(0, -76))
		if signf(v.x) == pl.face and v.length() < bd and absf(v.y) < absf(v.x) * 1.4 + 30:
			bd = v.length()
			best = clampf(atan2(v.y, absf(v.x)), -0.95, 0.7)
	return best

func _emote() -> void:
	if over: return
	Game.task("emote")
	Game.s.stats.emotes += 1
	_dance = (["dance"] + Game.owned("dance")).pick_random()
	pl.anim = _dance
	_emote_t = 2.2
	say(world, pos + Vector2(0, -150), ["رقصة النصر!", "هكذا يرقص الأبطال", "تيرا لا لا!"].pick_random(), 1.2)
	for m in mates: m.slip = -1.6
var _emote_t := 0.0
var _dance := "dance"

func _pause() -> void:
	if over: return
	get_tree().paused = true
	dialog("استراحة", "خذ نفساً، الوحوش تنتظرك بأدب." if war else "أهداف المرحلة:\n" + "\n".join(goals.map(func(q): return Quests.goal_text(q))), [["متابعة", "green", func(): get_tree().paused = false], ["إعادة", "blue", func(): _keep(); Nav.go("adventure", Nav.args, false)], ["خروج", "red", func(): _keep(); Nav.back()]])

func _keep() -> void:
	get_tree().paused = false
	Game.add_coins(got)
	Game.add_gems(gems)
	got = 0
	gems = 0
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
	if mod == "fury": dmg *= 1.5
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
	Game.task("kill2")
	if f.kind != "boss": Game.contract_hit("hunt", f.kind, region)
	if Game.s.stats.kill >= 50: Game.award("k50")
	var b := f.kind == "boss"
	if b:
		Game.s.stats.boss += 1
		Game.contract_hit("boss", "", region)
		Game.task("boss")
	burst(f.box().get_center(), ["#ffc83a", "#ffffff", f.tint()], 70 if b else 18, world)
	Snd.sfx("boom" if b else VOICE[f.kind], 1.0 if b else randf_range(0.9, 1.25))
	for i in 12 if b else 3: coins.append(Vector2(clampf(f.position.x + (i - (5.5 if b else 1.0)) * 24, 40, length - 20), minf(f.position.y, GY) - 30))
	var fall := Fallen.new()
	fall.tex = f._tex
	fall.fly = f.fly()
	fall.big = f.size()
	fall.face = f.face
	fall.position = f.position
	fall.vel = Vector2(-f.face * (60.0 if b else 150.0), -90.0 if b else -200.0)
	fall.floor_y = maxf(GY, f.position.y) if fall.fly else f.position.y
	f.get_parent().add_child(fall)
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
	if mod == "fury": d *= 1.4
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
	var jewel := gems + ((10 if journey else 3) if first else 0)
	Nav.args.erase("cp")
	Game.add_coins(got + bonus)
	Game.add_gems(jewel)
	var up := Game.add_xp(int(50 * diff))
	Game.best_score("combo", best_combo)
	Game.task("stage"); Game.task("coin", got)
	if first: Game.task("far")
	if ri > 9: Game.award("far")
	if region == "space" and stage == 3: Game.award("space")
	var met := goals.map(goal_met)
	var fresh := Game.finish_goals(key, met)
	for id in Game.s.party: Game.add_bond(id, 4)
	Game.award("first")
	Game.save()
	Snd.sfx("win")
	burst(pos + Vector2(0, -120), ["#ffc83a", "#ff5fa8", "#3aa0ff", "#35e06f"], 60, world)
	await get_tree().create_timer(1.5).timeout
	if not is_inside_tree(): return
	await Ads.round_over(auto or loop)
	if not is_inside_tree(): return
	var last: bool = ri == Game.REGIONS.size() - 1
	var nx := {"region": region, "stage": stage + 1}
	if last and stage == 3: nx = {"region": region, "war": true}
	elif journey: nx = {"region": Game.REGIONS[ri + 1].id, "stage": 1}
	var next := Nav.go.bind("adventure", nx, false)
	if journey and not last and not Game.region_open(Game.REGIONS[ri + 1]): next = Nav.go.bind("world_map", {}, false)
	var lay := dialog("انتصار!", "\n\nعملات %d + مكافأة %d   •   جواهر %d%s%s" % [got, bonus, jewel + fresh * 2, "\nجولة عشوائية جديدة بعد لحظات..." if loop else "", "\nصعدت إلى المستوى %d!" % Game.s.lvl if up else ""], [["التالي", "gold", next], ["إعادة", "blue", func(): Nav.go("adventure", Nav.args, false)], ["إعلان ×2", "green", _double.bind(got + bonus, next)] if Ads.can("double") and not loop else ["المتجر", "green", func(): Nav.go("store", {"tab": 0}, false)], ["الخريطة", "navy", func(): Nav.go("world_map", {}, false)]])
	for i in 3:
		img_icon(lay.get_child(1), Rect2(230 + i * 62, 62, 54, 54), "star", "#ffc83a" if i < stars else "#4a5070")
	var box_p: Panel = lay.get_child(1)
	for i in 3:
		var c := panel(lay, Rect2(box_p.position.x + 430 - i * 215, box_p.position.y + 332, 210, 58), "#1a1150fa", "#5cff9a" if met[i] else "#5a6088", 14)
		img_icon(c, Rect2(178, 17, 24, 24), "check" if met[i] else "x", "#5cff9a" if met[i] else "#8a90b8")
		var gl := rlabel(c, Rect2(8, 0, 166, 56), Quests.goal_text(goals[i]), 15, "#ffffff" if met[i] else "#a8b0d0", true)
		gl.clip_text = false
	_again()

func _double(n: int, next: Callable) -> void:
	if await Ads.watch("double"):
		Game.add_coins(n)
		Game.save()
		Snd.sfx("jackpot")
		dialog("ضعف العملات!", "أضيفت %d عملة أخرى." % n, [["التالي", "gold", next], ["الخريطة", "navy", func(): Nav.go("world_map", {}, false)]])
	else:
		dialog("لم يكتمل الإعلان", "لم تُحسب المكافأة، وعملاتك الأصلية محفوظة.", [["التالي", "gold", next], ["الخريطة", "navy", func(): Nav.go("world_map", {}, false)]])

## Random play starts the next round by itself unless the player presses something first.
func _again() -> void:
	if not loop: return
	await get_tree().create_timer(4.0).timeout
	if is_inside_tree() and not Nav._busy: Nav.go("adventure", Game.random_args(auto, true), false)

func _lose() -> void:
	over = true
	pl.anim = "slip"
	Snd.sfx("lose")
	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree(): return
	if not revived and not loop and Ads.can("revive"):
		dialog("فرصة ثانية؟", "شاهد إعلاناً قصيراً لتقف من جديد في مكانك بصحة كاملة. هذا اختياري.", [["لا، شكراً", "navy", _lost], ["شاهد وأكمل", "green", _revive]])
		return
	_lost()

func _revive() -> void:
	if not await Ads.watch("revive"):
		_lost()
		return
	revived = true
	over = false
	hp = mhp
	inv = 3.0
	pos = Vector2(clampf(safe_x, lo + 60 if _met else 40.0, length - 40), GY)
	vel = Vector2.ZERO
	zones.clear(); waves.clear(); eshots.clear()
	burst(pos + Vector2(0, -60), ["#5cff9a", "#ffffff", "#ffc83a"], 40, world)
	Snd.sfx("win")
	_hud()

func _lost() -> void:
	_keep_quiet()
	await Ads.round_over(auto or loop)
	if not is_inside_tree(): return
	if war:
		var pay := wave * 30
		Game.add_coins(pay)
		var rec := Game.best_score("war", wave)
		Game.save()
		dialog("رقم قياسي جديد!" if rec else "انتهت الحرب", "وصلت إلى الموجة %d وهزمت %d وحشاً.\nعملات %d + مكافأة %d" % [wave, kills, got, pay], [["حرب جديدة", "gold", func(): Nav.go("adventure", Nav.args, false)], ["الأسلحة", "blue", func(): Nav.go("store", {"tab": 0}, false)], ["القائمة", "navy", Nav.home]])
		_again()
		return
	dialog("سقطت... لكن بأناقة!", "احتفظت بالعملات التي جمعتها. جرّب المراوغة والجرعات." + ("\nستبدأ من أمام الزعيم مباشرة." if _met else ""), [["حاول مجدداً", "gold", func(): Nav.go("adventure", Nav.args, false)], ["المتجر", "blue", func(): Nav.go("store", {"tab": 6}, false)], ["القائمة", "navy", Nav.home]])
	_again()

func _keep_quiet() -> void:
	Game.add_coins(got)
	Game.add_gems(gems)
	gems = 0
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
	if auto and not over and pad._sf < 0: Autopilot.drive(self, pad)
	if not over:
		_player(d)
		if not over: _traps(d)
	else:
		vel.x = 0
		vel.y += grav * d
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
	pl.talk = Mic.level if Mic.on else 0.0
	if Mic.on:      # a shout is loud and clearly above the usual noise (music, room)
		if Mic.level > 0.35 and Mic.level > _noise * 2.0 and cry <= 0 and not over: battle_cry()
		_noise = lerpf(_noise, Mic.level, minf(1, d * 0.7))
		mic_btn.modulate = Color(1, 1, 1).lerp(Color(1.7, 1.7, 1.0), Mic.level)
	combo_t -= d
	if combo_t <= 0 and combo > 0:
		combo = 0
		ui_combo.text = ""
	ui_combo.scale = ui_combo.scale.lerp(Vector2.ONE, d * 9)
	cam = lerpf(cam, clampf(pos.x - 470 + pl.face * 50, -230 if not boss else lo - 60, maxf(0, length - (980 if not war and not journey else 1220))), minf(1, d * 6))
	shake = maxf(0, shake - d * 26)
	world.position = Vector2(-cam, 0) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	var k := maxf(0, cam) / maxf(1, length)
	bgr.offset_left = -170 * k
	bgr.offset_right = 170 * (1 - k)
	fx.queue_redraw()
	dyn.queue_redraw()
	if ui_road: ui_road.v = clampf(pos.x / maxf(1, lo if journey else length), 0, 1)
	layers.queue_redraw()

func _player(d: float) -> void:
	inv = maxf(0, inv - d)
	_emote_t -= d
	var spd: float = Game.CLASSES[Game.s.cls].spd * (1.3 if mod == "fast" else 1.0)
	var grip := 2600.0
	for m in mud:
		if on_floor and pos.y > GY - 4 and pos.x > m[0] and pos.x < m[1]:
			if m[2]: grip = 420.0
			else: spd *= 0.62
	if dash > 0:
		dash -= d
		vel = Vector2(pl.face * 860, 0)
	else:
		vel.x = move_toward(vel.x, pad.dir * spd, grip * d)
		vel.y += grav * d
		if vel.y < -200 and jumps == 1 and not pad.held("jump") and not Input.is_physical_key_pressed(KEY_SPACE): vel.y += grav * d * 0.9
	if pad.dir != 0: pl.face = 1 if pad.dir > 0 else -1
	var nx := clampf(pos.x + vel.x * d, lo + 30 if _met else 20.0, length + 60)
	for g in gates:
		if not g.open and pos.x < g.wall and nx > g.wall - 34: nx = g.wall - 34
	pos.x = nx
	if journey and not _met and pos.x > lo + 130: _meet_boss()
	var ny := pos.y + vel.y * d
	var fy := _floor_at(pos.x, pos.y, ny) if vel.y >= 0 else INF
	if fy < INF:
		pos.y = fy
		if not on_floor and vel.y > 520: Snd.sfx("land", randf_range(0.9, 1.1))
		vel.y = 0
		on_floor = true
		jumps = 0
		jump_x = pos.x
		if fy == GY: safe_x = pos.x
	else:
		pos.y = ny
		if on_floor: jumps = 1
		on_floor = false
	if pos.y > 700:
		falls += 1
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
	if _emote_t > 0 and pad.dir == 0 and on_floor: pl.anim = _dance
	else: pl.anim = "jump" if not on_floor else ("run" if absf(vel.x) > 40 else "idle")
	if pl.anim == "run":
		_step -= d
		if _step <= 0:
			_step = 0.26
			Snd.sfx("step%d" % (randi() % 2), randf_range(0.85, 1.15) * (0.6 if spd < 230 else 1.0))
	pl.speed = 1.25 if pl.anim == "run" else 1.0
	for c in coins.duplicate():
		if c.distance_to(pos + Vector2(0, -50)) < 62:
			coins.erase(c)
			got += 2 if mod == "gold2" else 1
			Snd.sfx("coin", 1.0 + (got % 5) * 0.06)
			_hud()
	for q in items.duplicate():
		if q.p.distance_to(pos + Vector2(0, -50)) < 66:
			items.erase(q)
			Snd.sfx("gem", 1.2)
			Game.s.stats.gather += 1
			Game.task("gather")
			Game.contract_hit("gather", q.what, region)
			burst(q.p, ["#ffffff", "#8affc8", "#ffd77a"], 14, world)
			_pop(q.p + Vector2(0, -30), Quests.ITEM[q.what], "#8affc8")
	if not war and not journey and pos.x > length - 40:
		if kills >= need: _win()
		elif _nag <= 0:
			_nag = 3.0
			toast("اهزم %d وحوش أخرى أولاً" % (need - kills), "swords")
	_nag -= d
var _nag := 0.0

func _slime(f: Foe, d: float) -> void:
	f.stun -= d
	f.cd -= d
	f.vel.y += grav * d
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
	if walled(f.position.x, nx): nx = f.position.x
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
	f.vel.y += grav * d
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
					if randf() < 0.4: Snd.sfx(VOICE[f.kind], randf_range(0.9, 1.1))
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
	if _floor_at(nx, GY, GY) == INF or walled(f.position.x, nx):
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
					if randf() < 0.5: Snd.sfx(VOICE[f.kind], randf_range(0.9, 1.1))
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
	Snd.sfx({"arrow": "shoot" if f.kind != "gunner" else "gun", "laser": "laser", "plasma": "plasma"}.get(f.m.shot, "magic"), 0.8)

func _eshots(d: float) -> void:
	for s in eshots.duplicate():
		if walled(s.p.x, s.p.x + s.v.x * d): s.life = 0
		s.p += s.v * d
		s.life -= d
		if not over and _me().grow(7).has_point(s.p):
			if inv <= 0: _hurt(s.dmg, s.p.x - s.v.x)
			s.life = 0
		if s.p.y > GY - 4: 
			s.life = 0
			burst(s.p, [SHOT[s.k], "#ffffff"], 5, world)
		if s.life <= 0: eshots.erase(s)
const SHOT := {"arrow": "#ffe0a0", "laser": "#ff3b5e", "plasma": "#ff4d9a", "fire": "#ff7a2a", "venom": "#8ae03a", "frost": "#8fe4ff", "orb": "#a06aff", "rock": "#9aa0c4", "ball": "#5a6488", "dart": "#e8ff9a"}

## War mode: endless waves from both sides, a boss every fifth wave.
func _war(d: float) -> void:
	if queue.is_empty() and foes.is_empty():
		rest_t -= d
		if rest_t <= 0:
			wave += 1
			rest_t = 3.2
			diff = 1.0 + tier * 0.13 + (wave - 1) * 0.09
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
		_add_boss(600.0 + tier * 110 + wave * 100, clampf(x, 200, length - 200))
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
	Game.task("wave")
	Game.contract_hit("war", "", region, w)
	if w % 5 == 0: gems += 3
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
	Game.task("voice")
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
					for i in 2 + ph: zones.append({"x": clampf(pos.x + (i - (1 + ph) / 2.0) * 165 + randf_range(-30, 30), lo + 60, length - 40), "w": 58.0, "t": 1.15 - ph * 0.08, "max": 1.15 - ph * 0.08, "dmg": boss.dmg})
				elif boss_mode == "leap":
					boss.home = clampf(pos.x, lo + 150, length - 140)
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
		_foe(rd.mobs.pick_random(), lo + 80.0 if randf() < 0.5 else length - 80)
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
		elif not w.has("ring") and absf(w.x - pos.x) < 30 and pos.y > GY - 34: _hurt(12 + tier * 1.5, w.x)

func _rest(ph: int) -> void:
	boss_mode = "wait"
	boss_t = 2.0 - ph * 0.4

func _shots(d: float) -> void:
	for s in shots.duplicate():
		if s.k == "grenade": s.v.y += 1100 * d
		if walled(s.p.x, s.p.x + s.v.x * d): s.life = 0
		for step in 2:       # two half steps, so fast bullets cannot skip a thin monster
			s.p += s.v * d * 0.5
			for f in foes.duplicate():
				if s.life > 0 and f.hp > 0 and not s.hit.has(f) and f.box().grow(s.r).has_point(s.p):
					s.hit.append(f)
					if s.get("fx", "") == "fire": f.burn = 2.0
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
	ground.draw_rect(Rect2(-1200, GY + 22, length + 2600, 700), Color(0.05, 0.03, 0.14, 0.86))   # pits are dark
	for s in segs:
		var w: float = s[1] - s[0]
		ground.draw_rect(Rect2(s[0] - 4, GY + 2, w + 8, 700), Color("#17122e"))
		ground.draw_set_transform(Vector2(s[0], GY - 14), 0, Vector2(0.5, 0.5))
		ground.draw_texture_rect(_gnd, Rect2(0, 0, w * 2, 839), true)
		ground.draw_set_transform(Vector2.ZERO)
		for q in [[s[0], 1], [s[1], -1]]: ground.draw_rect(Rect2(q[0] - (0 if q[1] > 0 else 14), GY + 10, 14, 600), Color(0.05, 0.02, 0.15, 0.25))
	for c in caves: _draw_cave(c)
	for m in mud:
		ground.draw_texture_rect_region(_gnd, Rect2(m[0], GY - 5, m[1] - m[0], 26), Rect2(0, 120, (m[1] - m[0]) * 2, 52), Color(0.8, 1.15, 1.5) if m[2] else Color(0.55, 0.42, 0.34))
		for i in int((m[1] - m[0]) / 46): ground.draw_circle(Vector2(m[0] + 20 + i * 46, GY + 4 + (i % 3) * 5), 5 + i % 4, Color(1, 1, 1, 0.35) if m[2] else Color(0.16, 0.09, 0.05, 0.45))
	for i in plats.size():
		var p: Rect2 = plats[i]
		if pk[i].k in ["move", "crumble"]: continue
		if pk[i].k == "crate":
			for y in range(int(p.position.y), int(GY), 60): ground.draw_texture_rect(_pr.crate, Rect2(p.position.x, y, 60, 60), false)
			continue
		if pk[i].k == "stone":
			ground.draw_texture_rect(_pr.pillar, Rect2(p.position.x - 4, p.position.y - 2, p.size.x + 8, GY - p.position.y + 8), false)
			continue
		ground.draw_style_box(box("#17122e", "", 12, 0, 8), Rect2(p.position + Vector2(-4, 0), p.size + Vector2(8, 12)))
		ground.draw_texture_rect_region(_gnd, Rect2(p.position.x, p.position.y - 14, p.size.x, 44), Rect2(int(p.position.x) % 400, 0, p.size.x * 2, 88))
	if not war and not journey:
		var fxp := length + 10
		ground.draw_line(Vector2(fxp, GY), Vector2(fxp, GY - 190), Color("#17122e"), 13)
		ground.draw_line(Vector2(fxp, GY), Vector2(fxp, GY - 188), Color("#e8ddff"), 7)
		ground.draw_colored_polygon(PackedVector2Array([Vector2(fxp + 4, GY - 190), Vector2(fxp + 96, GY - 160), Vector2(fxp + 4, GY - 128)]), Color("#ffc02e"))
		ground.draw_circle(Vector2(fxp, GY - 194), 9, Color("#ff5fa8"))

## A rock hall behind the road: dark walls, a jagged ceiling and torches.
func _draw_cave(c: Array) -> void:
	var w: float = c[1] - c[0]
	ground.draw_rect(Rect2(c[0], -400, w, GY + 402), Color("#17121f"))
	for r in 3:
		ground.draw_texture_rect_region(_gnd, Rect2(c[0], -320 + r * 240, w, 240), Rect2(r * 170, 170, w * 1.6, 384), Color(0.42, 0.38, 0.5))
	for i in int(w / 74) + 1:
		var h := 70.0 + fmod(i * 47.0, 62.0)
		ground.draw_texture_rect(_pr.stal, Rect2(c[0] - 10 + i * 74, -30, 84, h + 60), false, Color(0.72, 0.68, 0.8))
	for x in [c[0] - 30, c[1] - 40]: ground.draw_texture_rect(_pr.pillar, Rect2(x, -60, 74, GY + 64), false, Color(0.8, 0.78, 0.86))

func _draw_dyn() -> void:
	var D := dyn
	for c in caves:
		for i in int((c[1] - c[0]) / 240):
			var at := Vector2(c[0] + 130 + i * 240, GY - 190)
			if absf(at.x - cam - 640) > 900: continue
			var k := 1.0 + sin(clock * 9 + i * 2) * 0.08
			if region == "sea":          # no fire under water: glowing pearls instead
				D.draw_texture_rect(_glow, Rect2(at - Vector2(200, 200) * k, Vector2(400, 400) * k), false, Color(0.3, 0.9, 1, 0.5))
				D.draw_texture_rect(_pr.pearl, Rect2(at.x - 25, at.y - 22, 50, 44), false)
				continue
			D.draw_texture_rect(_glow, Rect2(at - Vector2(230, 230) * k, Vector2(460, 460) * k), false, Color(1, 0.6, 0.25, 0.55))
			D.draw_texture_rect(_pr.torch, Rect2(at.x - 14, at.y - 26, 28, 64), false)
			_fire(D, at + Vector2(0, -2), 15 * k, 34 * k)
	for g in gates:
		if absf(g.x0 + 450 - cam - 640) > 1500: continue
		D.draw_texture_rect(_pr.crate, Rect2(g.x0 + 95, GY - 282, 240, 104), false, Color(1.05, 1, 0.95))
		for x in [115, 315]: D.draw_line(Vector2(g.x0 + x, GY - 180), Vector2(g.x0 + x, GY), Color("#5a3a20"), 10)
		var f := get_theme_default_font()
		D.draw_multiline_string(f, Vector2(g.x0 + 105, GY - 236), g.clue, HORIZONTAL_ALIGNMENT_CENTER, 220, 24, 2, Color("#fff3d0"))
		D.draw_string(f, Vector2(g.x0 + 105, GY - 258), "أي باب؟", HORIZONTAL_ALIGNMENT_CENTER, 220, 15, Color("#ffd77a"))
		for i in 3:
			var x: float = g.doors[i]
			D.draw_texture_rect(_pr.portal, Rect2(x - 58, GY - 150, 116, 152), false)
			for q in 3: D.draw_arc(Vector2(x, GY - 62), 14 + q * 9, clock * (2.0 + q) + q, clock * (2.0 + q) + q + 4.2, 20, Color(0.7, 0.5 + q * 0.15, 1, 0.75), 4, true)
			D.draw_circle(Vector2(x, GY - 172), 23, Color("#17122e"))
			D.draw_circle(Vector2(x, GY - 172), 20, Color("#6a35d0"))
			D.draw_texture_rect(_pr[g.signs[i]], Rect2(x - 13, GY - 185, 26, 26), false, Color("#ffe27a"))
		var up: float = 0.0 if not g.open else 330.0
		for y in 3: D.draw_texture_rect(_pr.pillar, Rect2(g.wall - 34, GY - 130 * (y + 1) - up, 68, 132), false)
	if journey:
		for y in 3: D.draw_texture_rect(_pr.pillar, Rect2(lo - 34, GY - 130 * (y + 1) - (0.0 if _met else 330.0), 68, 132), false)
	for i in plats.size():
		if not pk[i].k in ["move", "crumble"]: continue
		var r: Rect2 = plats[i]
		var sh := Vector2(randf_range(-2, 2), 0) if pk[i].t > 0 else Vector2.ZERO
		D.draw_style_box(box("#17122e", "", 10, 0, 6), Rect2(r.position + sh + Vector2(-3, -3), r.size + Vector2(6, 14)))
		D.draw_texture_rect_region(_pr.pillar if pk[i].k == "crumble" else _pr.crate, Rect2(r.position + sh, r.size + Vector2(0, 8)), Rect2(30, 190, 220, 60) if pk[i].k == "crumble" else Rect2(20, 60, 200, 50))
	for t in traps:
		if absf(t.x - cam - 640) > 860: continue
		match t.k:
			"spikes": D.draw_texture_rect(_pr.spikes, Rect2(t.x - 50, GY - 34, 100, 42), false)
			"saw":
				D.draw_line(Vector2(t.a - 30, GY - 1), Vector2(t.b + 30, GY - 1), Color("#2a2433"), 7)
				if t.has("art"):
					D.draw_set_transform(Vector2(t.x, GY - 36 + sin(clock * 30) * 1.2), 0, Vector2(signf(t.v), 1))
					D.draw_texture_rect(_pr.cart, Rect2(-50, -36, 100, 70), false)
					D.draw_set_transform(Vector2.ZERO)
					continue
				D.draw_set_transform(Vector2(t.x, GY - 28), clock * 9 * signf(t.v))
				D.draw_texture_rect(_pr.saw, Rect2(-42, -42, 84, 84), false)
				D.draw_set_transform(Vector2.ZERO)
			"rock", "stal":
				if t.st == 1:
					D.draw_set_transform(Vector2(t.x, GY), 0, Vector2(1, 0.22))
					D.draw_circle(Vector2.ZERO, 44, Color(1, 0.2, 0.1, 0.35 + 0.25 * sin(clock * 24)))
					D.draw_set_transform(Vector2.ZERO)
					for i in 4: D.draw_circle(Vector2(t.x + sin(i * 9.0) * 24, fmod(clock * 420 + i * 90, 380)), 3.5, Color("#c8b8a4"))
				elif t.st == 2 or (t.st == 3 and t.k == "rock" and t.t > 1.9):
					D.draw_set_transform(Vector2(t.x, minf(t.y, GY - 34)), t.y * 0.01 if t.k == "rock" else 0.0)
					D.draw_texture_rect(_pr.boulder if t.k == "rock" else _pr.stal, Rect2(-37, -37, 74, 74) if t.k == "rock" else Rect2(-24, -60, 48, 96), false)
					D.draw_set_transform(Vector2.ZERO)
			"vent":
				D.draw_texture_rect(_pr.vent, Rect2(t.x - 38, GY - 20, 76, 26), false)
				if flame_on(t):
					D.draw_texture_rect(_glow, Rect2(t.x - 190, GY - 270, 380, 380), false, Color(1, 0.45, 0.12, 0.6))
					_fire(D, Vector2(t.x, GY - 12), 34, 175)
				elif flame_left(t) < 0.5: _fire(D, Vector2(t.x, GY - 14), 14, 30)
			"gun":
				var hot: bool = t.t < 0.5 and pos.x < t.x - 60 and t.x - pos.x < 760
				var kick := maxf(0, t.t - 2.3) * 60
				if hot: D.draw_texture_rect(_glow, Rect2(t.x - 125, GY - 125, 160, 160), false, Color(1, 0.4, 0.1, 0.9))
				if t.art == "idol": D.draw_texture_rect(_pr.idol, Rect2(t.x - 38 + kick * 0.4, GY - 122, 76, 126), false)
				else:
					D.draw_set_transform(Vector2(t.x + kick, GY - 32), 0, Vector2(-1, 1))
					D.draw_texture_rect(_pr.cannon, Rect2(-54, -36, 108, 72), false)
					D.draw_set_transform(Vector2.ZERO)
			"bubble":
				D.draw_texture_rect(_glow, Rect2(t.x - 90, GY - 330, 180, 350), false, Color(0.6, 1, 1, 0.35))
				for i in 14:
					var by := fmod(clock * 170 + i * 47.0, 320.0)
					var bp := Vector2(t.x + sin(clock * 3 + i * 2.1) * 26, GY - by)
					D.draw_circle(bp, 5 + i % 5 * 2, Color(0.8, 1, 1, 0.28))
					D.draw_arc(bp, 5 + i % 5 * 2, 0, TAU, 16, Color(1, 1, 1, 0.75), 1.6, true)
			"cage":
				if not t.open:
					D.draw_texture_rect(_glow, Rect2(t.x - 150, GY - 220, 300, 300), false, Color(1, 0.85, 0.4, 0.45))
					var face: Texture2D = t.face
					var fh := 112.0
					var fw := fh * face.get_width() / face.get_height()
					var sx: float = sin(clock * 50) * 4 * t.get("shake", 0.0)
					D.draw_texture_rect(face, Rect2(t.x - fw / 2 + sx, GY - 128 + sin(clock * 4) * 3, fw, fh), false)
					D.draw_texture_rect(_pr.cage, Rect2(t.x - 52 + sx, GY - 132, 104, 136), false)
					D.draw_string_outline(get_theme_default_font(), Vector2(t.x - 90, GY - 146), "اضرب القفص!", HORIZONTAL_ALIGNMENT_CENTER, 180, 19, 7, Color("#17122e"))
					D.draw_string(get_theme_default_font(), Vector2(t.x - 90, GY - 146), "اضرب القفص!", HORIZONTAL_ALIGNMENT_CENTER, 180, 19, Color("#ffd77a"))
			"spring": D.draw_texture_rect(_pr.spring, Rect2(t.x - 36, GY - 34 - t.t * 18, 72, 38 + t.t * 18), false)
			"chest":
				D.draw_texture_rect(_pr.chest, Rect2(t.x - 36, t.y - 56, 72, 58), false, Color(0.5, 0.5, 0.55) if t.open else Color.WHITE)
				if not t.open: D.draw_texture_rect(_glow, Rect2(t.x - 85, t.y - 115, 170, 170), false, Color(1, 0.85, 0.3, 0.45 + 0.15 * sin(clock * 4)))

func _fire(n: Node2D, at: Vector2, w: float, h: float) -> void:
	for q in 3:
		var pts := PackedVector2Array()
		var k := 1.0 - q * 0.28
		var top := h * k * (0.86 + 0.14 * sin(clock * 17 + at.x + q))
		for i in 13:            # up the left side, over the tip and down the right side
			var u := i / 12.0
			var y := 1.0 - absf(u * 2 - 1)
			var side := -1.0 if u < 0.5 else 1.0
			var wide := w * k * pow(1.0 - y, 0.62) * (0.8 + 0.9 * y * (1.0 - y)) if i != 6 else 0.0
			pts.append(at + Vector2(side * wide + sin(clock * 13 + y * 5 + q) * w * 0.14 * y, -top * y))
		n.draw_colored_polygon(pts, [Color(1, 0.35, 0.08, 0.8), Color(1, 0.68, 0.15, 0.9), Color(1, 0.96, 0.7, 0.95)][q])

func _draw_fx() -> void:
	var mt: Array = MOTE[region]
	for i in 26:
		var mx := fposmod(i * 173.0 + sin(clock * 0.6 + i) * 40 - cam * 0.3 + clock * (14 + i % 5 * 5), 1500.0) - 110 + cam
		var my := fposmod(i * 97.0 + clock * (22 + i % 4 * 9) * mt[1], 420.0)
		fx.draw_circle(Vector2(mx, my), 1.6 + i % 3, Color(Color(mt[0]), 0.35 + 0.3 * sin(clock * 2 + i)))
	for q in items:
		if absf(q.p.x - cam - 640) > 760: continue
		var iy: float = q.p.y + sin(clock * 2.6 + q.p.x) * 5
		fx.draw_texture_rect(_glow, Rect2(q.p.x - 62, iy - 62, 124, 124), false, Color(0.6, 1, 0.8, 0.75))
		var it: Texture2D = _pr[q.what]
		var iw := 46.0
		fx.draw_texture_rect(it, Rect2(q.p.x - iw / 2, iy - iw / 2, iw, iw * it.get_height() / it.get_width()), false)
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
		if s.k in ["arrow", "laser", "dart"]:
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
			"flame":
				var q: float = clampf(1.0 - s.life / 0.42, 0, 1)
				fx.draw_circle(s.p, 9 + q * 22, Color(1, 0.75 - q * 0.5, 0.2, 0.55 - q * 0.4))
				fx.draw_circle(s.p, 5 + q * 9, Color(1, 0.95, 0.6, 0.7 - q * 0.6))
			"grenade":
				fx.draw_circle(s.p, 11, Color("#17122e"))
				fx.draw_circle(s.p, 9, Color("#5d7a3c"))
				fx.draw_circle(s.p + Vector2(-3, -3), 3, Color("#d8f0a0"))
			"plasma":
				for i in 4: fx.draw_circle(s.p - u * i * 12, 17 - i * 3, Color(1, 0.3, 0.88, 0.5 - i * 0.1))
				fx.draw_circle(s.p, 9, Color("#ffe0fb"))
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
			pts.append(pos + Vector2(0, -74) + Vector2(cos(q) * pl.face, sin(q)) * (W.reach * 0.86))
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
	var _walk := randf() * 10.0   # frames of the step, driven by the distance covered
	var _last := ""
	var _since := 9.0             # time in the present state
	var _after := 0.0             # a boss holds the end of a blow for a moment
	func _ready() -> void:
		_tex = load("res://assets/mobs/%s_%s.webp" % ["b", sheet] if kind == "boss" else "res://assets/mobs/m_%s.webp" % kind)
	func tint() -> String:
		return m.get("tint", "#8d93c6")
	## How much bigger than its picture each monster is drawn, so that it fills its hit box.
	const SIZE := {"yeti": 1.42, "rocky": 1.42, "robot": 1.36, "orc": 1.32, "goblin": 1.3, "monkey": 1.3, "ginger": 1.3, "brute": 1.28, "knight": 1.14, "alien": 1.1, "spider": 1.0, "scorpion": 1.0, "crab": 1.05, "green": 1.0, "purple": 1.0, "ice": 1.0, "fire": 1.0, "ghost": 1.05, "imp": 1.15, "cupcake": 1.1, "ufo": 1.25}
	## Flying monsters are drawn a little lower, on the middle of the hit box.
	const SINK := {"bat": 35.0, "imp": 17.0, "drone": 34.0, "parrot": 32.0, "piranha": 37.0, "jelly": 0.0, "cupcake": 14.0, "ufo": 42.0}
	const BIG := {"dragon": 1.95, "ice": 1.95, "scorpion": 2.0, "kraken": 2.1, "ghost": 2.1, "bones": 2.1, "alien": 2.1}
	func size() -> float:
		if kind == "boss": return BIG.get(sheet, 2.25)
		return SIZE.get(kind, 1.2)
	func fly() -> bool:
		return m.get("ai", "").contains("fly")
	func box() -> Rect2:
		return Rect2(position.x - w / 2, position.y - h - (12 if fly() else 0), w, h)
	func _process(d: float) -> void:
		_t += d
		flash = maxf(0, flash - d * 6)
		cold = maxf(0, cold - d)
		var now := _mode()
		if now != _last:
			if kind == "boss" and now == "wait" and _last != "": _after = 0.28
			_last = now
			_since = 0.0
		_since += d
		_after = maxf(0, _after - d)
		_walk = fmod(_walk + (d * (20.0 if kind == "bat" else 14.0) if fly() else d * 7.0 if m.get("ai", "") == "hop" or m.get("spd", 1) == 0 else d * 8.0 if kind == "boss" else absf(vel.x) * d / 5.4), 10.0)
		queue_redraw()
	func _mode() -> String:
		if kind != "boss": return str(st)
		var par := get_parent().get_parent().get_parent()
		return par.boss_mode if "boss_mode" in par else "wait"
	## 0-9 move, 10-11 wind-up, 12-13 strike, 14 hit, 15 calm
	func frame() -> int:
		if kind == "boss":
			if _last == "wait": return 13 if _after > 0 else int(_walk)
			if _last == "air": return 12 if _since < 0.1 else 13
			var par := get_parent().get_parent().get_parent()
			return 12 if par.boss_t < 0.09 else 10 if _since < 0.14 else 11
		if m.ai == "hop":
			if not on_floor: return 13 if vel.y < 0 else 12
			return 14 if flash > 0.35 else int(_walk)
		match st:
			1: return 10 if _since < 0.12 else 11
			2: return 12 if _since < 0.06 else 13
		if flash > 0.3: return 14
		if st == 3 and _since < 0.14: return 13
		return int(_walk) if fly() or absf(vel.x) > 8 or m.get("spd", 1) == 0 else 15
	func _draw() -> void:
		var tone := Color.WHITE.lerp(Color(1.9, 1.9, 1.9), flash)
		if cold > 0: tone *= Color(0.5, 0.85, 1.5)
		elif burn > 0: tone *= Color(1.5, 0.75, 0.55)
		draw_set_transform(Vector2(0, 0 if kind == "boss" or not fly() else 392 - position.y), 0, Vector2(1, 0.2))
		draw_circle(Vector2.ZERO, w * 0.52, Color(0, 0, 0, 0.26))
		draw_circle(Vector2.ZERO, w * 0.36, Color(0, 0, 0, 0.2))
		var fr := frame()
		var sc := size()
		var sq := 1.0 + sin(_t * 2.6) * (0.012 if fr == 15 or kind == "boss" else 0.0)
		draw_set_transform(Vector2(randf_range(-1.2, 1.2) if st == 1 else 0.0, SINK.get(kind, 0.0) - rise), 0, Vector2(sc if face >= 0 else -sc, sc * sq))
		draw_texture_rect_region(_tex, Rect2(-100, -167, 200, 180), Fallen.cell(_tex, fr), tone)
		draw_set_transform(Vector2.ZERO)
		if st == 1:
			draw_circle(Vector2(0, -h - 34), 13, Color("#17122e"))
			draw_circle(Vector2(0, -h - 34), 11, Color("#ff3b4e"))
			draw_line(Vector2(0, -h - 41), Vector2(0, -h - 33), Color.WHITE, 4)
			draw_circle(Vector2(0, -h - 28), 2.4, Color.WHITE)
		if hp < mhp and kind != "boss":
			draw_rect(Rect2(-32, -h - 20, 64, 9), Color("#17122e"))
			draw_rect(Rect2(-30, -h - 18, 60 * maxf(0, hp / mhp), 5), Color("#ff4d5e"))


## A beaten monster topples over and fades.
class Fallen extends Node2D:
	## The picture of a creature: 4 x 4 frames, each 200 x 180 units with the feet at (100, 167).
	static func cell(t: Texture2D, i: int) -> Rect2:
		var u := t.get_size() / 4.0
		return Rect2(Vector2(i % 4, i / 4) * u, u)
	var tex: Texture2D
	var face := 1.0
	var big := 1.0
	var fly := false
	var vel := Vector2.ZERO
	var floor_y := 0.0
	var _t := 0.0
	var _a := 0.0
	func _process(d: float) -> void:
		_t += d
		vel.y += 1100.0 * d
		position += vel * d
		if position.y >= floor_y:
			position.y = floor_y
			vel = Vector2(vel.x * 0.8, -vel.y * 0.25)
		_a = minf(_a + d * (2.6 if big > 1.5 else 4.2), 1.45)
		if _t > (1.5 if big > 1.5 else 0.8): queue_free()
		queue_redraw()
	func _draw() -> void:
		var life := 1.5 if big > 1.5 else 0.8
		var c := Color(0.8, 0.8, 0.85, clampf((life - _t) / 0.35, 0, 1))
		draw_set_transform(Vector2(0, -14.0 * big * sin(_a)), -signf(face) * _a, Vector2(big if face >= 0 else -big, big))
		draw_texture_rect_region(tex, Rect2(-100, -167, 200, 180), cell(tex, 14), c)
