extends Screen

const LEN := 5200.0
var run := []           # {a, x, v, lane, slip, y, vy, me, base}
var peel := []          # {x, lane}
var world: Node2D
var gnd: Node2D
var pad: Pad
var t := -3.0
var done := false
var info: Label
var big: Label
var fin := []

func build() -> void:
	Snd.music("party")
	bg("forest")
	world = Node2D.new(); root.add_child(world)
	gnd = Node2D.new(); world.add_child(gnd); gnd.draw.connect(_dg)
	var ids: Array = Game.NPC.keys().filter(func(k): return not Game.s.blocked.has(k))
	ids.shuffle()
	for i in mini(3, ids.size()):
		run.append({"a": actor_at(world, Actor.make(ids[i]), Vector2(100, _ly(i))), "x": 100.0, "v": 0.0, "lane": i, "slip": 0.0, "y": 0.0, "vy": 0.0, "me": false, "base": randf_range(255, 315)})
	run.append({"a": actor_at(world, Actor.player(), Vector2(100, _ly(3)), 1.1), "x": 100.0, "v": 0.0, "lane": 3, "slip": 0.0, "y": 0.0, "vy": 0.0, "me": true, "base": 0.0})
	for l in 4:
		var x := 700.0 + l * 90
		while x < LEN - 200:
			peel.append({"x": x, "lane": l})
			x += randf_range(480, 820)
	header("السباق المجنون", false)
	info = label(root, Rect2(20, 14, 380, 44), "", 24, "#ffd77a", HORIZONTAL_ALIGNMENT_LEFT)
	big = label(root, Rect2(340, 180, 600, 140), "", 100, "#ffc83a")
	label(root, Rect2(390, 520, 500, 40), "اضغط زر الركض بسرعة، واقفز فوق الموز", 20)
	pad = Pad.new(); pad.stick = false
	root.add_child(pad)
	pad.add("attack", Vector2(1150, 470), 70, "footprints", "#c98a10")
	pad.add("jump", Vector2(130, 470), 70, "arrow-up", "#2f6bff")
	pad.hit.connect(_tap)

func _ly(l: int) -> float:
	return 330.0 + l * 50

func _me() -> Dictionary:
	return run[-1]

func _tap(id: String) -> void:
	var m := _me()
	if t < 0 or done or m.slip > 0: return
	if id == "attack": m.v = minf(m.v + 52, 480)
	elif m.y == 0.0:
		m.vy = -520.0
		Snd.sfx("jump")

func _process(d: float) -> void:
	if world == null or run.is_empty(): return
	d = minf(d, 0.05)
	var was := t
	t += d
	if t < 0:
		big.text = str(ceili(-t))
		if ceili(-was) != ceili(-t): Snd.sfx("click")
		return
	big.text = "انطلق!" if t < 0.8 else ""
	for r in run:
		var a: Actor = r.a
		if r.x >= LEN:
			a.anim = "dance"
			continue
		r.slip -= d
		if r.me: r.v = maxf(0, r.v - (190 + r.v * 0.35) * d)
		else: r.v = move_toward(r.v, r.base + sin(t * 1.3 + r.lane * 2) * 45, 400 * d)
		if r.slip > 0: r.v = 40.0
		r.vy += 1500 * d
		r.y = minf(0, r.y + r.vy * d)
		if r.y == 0.0: r.vy = 0.0
		r.x += r.v * d
		for p in peel:
			if p.lane == r.lane and not r.me and r.y == 0.0 and p.x - r.x > 20 and p.x - r.x < 60 and randf() < d * 9: r.vy = -480.0
			if p.lane == r.lane and absf(p.x - r.x) < 16 and r.y > -26 and r.slip <= -0.5:
				r.slip = 0.9
				Snd.sfx("laugh")
				if r.me: Game.vibe(40)
				say(world, Vector2(r.x, _ly(r.lane) - 130), ["آآآه!", "موزة؟!", "من رماها؟"].pick_random(), 0.8)
		a.position = Vector2(r.x, _ly(r.lane) + r.y)
		a.anim = "slip" if r.slip > 0 else ("jump" if r.y < 0 else ("run" if r.v > 25 else "idle"))
		a.speed = 0.5 + r.v / 300.0
		if r.x >= LEN:
			fin.append(r)
			if r.me: _end()
	var m := _me()
	world.position.x = -clampf(m.x - 420, -330, LEN - 900)
	bgr.offset_left = -150 * m.x / LEN; bgr.offset_right = 150 * (1 - m.x / LEN)
	var rank := 1
	for r in run:
		if not r.me and (r.x > m.x or fin.has(r)) and not (done and fin.find(r) > fin.find(m)): rank += 1
	if not done: info.text = "المركز %d     %.1f ث" % [rank, t]

func _end() -> void:
	done = true
	var rank := fin.size()
	var sc := maxi(50, int(1500 - t * 40))
	await get_tree().create_timer(1.3).timeout
	if is_inside_tree(): result("race", sc, [80, 50, 30, 15][rank - 1], ["المركز الأول! أسطورة!", "المركز الثاني، كدت تفوز!", "المركز الثالث، أداء جيد", "الأخير... لكن الأكثر إضحاكاً"][rank - 1])

func _dg() -> void:
	gnd.draw_rect(Rect2(-800, 290, LEN + 2300, 420), Color("#c9854b"))
	gnd.draw_rect(Rect2(-800, 278, LEN + 2300, 16), Color("#4fae4a"))
	for l in 5: gnd.draw_line(Vector2(-800, 296 + l * 50), Vector2(LEN + 1200, 296 + l * 50), Color(1, 1, 1, 0.55), 4)
	for i in 16:
		for j in 2: gnd.draw_rect(Rect2(LEN + j * 14, 294 + i * 13, 14, 13), Color.WHITE if (i + j) % 2 == 0 else Color("#17122e"))
	for p in peel:
		var c := Vector2(p.x, _ly(p.lane))
		for q in [-0.5, 0.35, 1.15]:
			gnd.draw_line(c + Vector2(0, -12), c + Vector2(cos(q + 1.2) * 17, -2 + absf(sin(q)) * 4), Color("#7a5a00"), 10)
			gnd.draw_line(c + Vector2(0, -12), c + Vector2(cos(q + 1.2) * 17, -2 + absf(sin(q)) * 4), Color("#ffe03a"), 6)
