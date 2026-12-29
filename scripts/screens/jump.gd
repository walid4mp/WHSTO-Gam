extends Screen

var pad: Pad
var world: Node2D
var gfx: Node2D
var me: Actor
var p := Vector2(640, 440)
var v := Vector2(0, -900)
var plats := []         # {x, y, w, k, dx, dead}
var stars := []
var next_y := 520.0
var cam := 0.0
var bonus := 0
var info: Label
var over := false
var clock := 0.0

func build() -> void:
	Snd.music("party")
	bg("castle")
	header("برج القفز", false)
	world = Node2D.new(); root.add_child(world); root.move_child(world, 0)
	gfx = Node2D.new(); world.add_child(gfx); gfx.draw.connect(_dg)
	plats.append({"x": 640.0, "y": 520.0, "w": 400.0, "k": 0, "dx": 0.0, "dead": false})
	me = actor_at(world, Actor.player(), p, 0.85)
	me.anim = "jump"
	info = label(root, Rect2(20, 14, 380, 44), "", 25, "#ffd77a", HORIZONTAL_ALIGNMENT_LEFT)
	pad = Pad.new()
	root.add_child(pad)
	label(root, Rect2(850, 520, 410, 36), "حرّك العصا يميناً ويساراً", 20)
	_fill()

func _fill() -> void:
	while next_y > cam - 200:
		var h := maxf(0, 520 - next_y)
		next_y -= randf_range(95, 130 + minf(55, h / 90))
		var k := 0
		if h > 700 and randf() < 0.3: k = 1
		elif h > 1500 and randf() < 0.22: k = 2
		elif randf() < 0.08: k = 3
		var q := {"x": randf_range(390, 890), "y": next_y, "w": maxf(90, 165 - h / 90), "k": k, "dx": [-1, 1].pick_random() * randf_range(70, 150) if k == 1 else 0.0, "dead": false}
		plats.append(q)
		if randf() < 0.3: stars.append(Vector2(q.x, q.y - 50))

func _process(d: float) -> void:
	if world == null or me == null or over: return
	d = minf(d, 0.033)
	clock += d
	v.y += 1650 * d
	v.x = move_toward(v.x, pad.dir * 430, 2600 * d)
	var old := p
	p += v * d
	if p.x < 330: p.x = 950
	elif p.x > 950: p.x = 330
	for q in plats:
		q.x += q.dx * d
		if q.x < 390 or q.x > 890: q.dx = -q.dx; q.x = clampf(q.x, 390, 890)
		if v.y > 0 and not q.dead and old.y <= q.y + 1 and p.y >= q.y and absf(p.x - q.x) < q.w / 2 + 14:
			p.y = q.y
			v.y = -1250 if q.k == 3 else -820
			Snd.sfx("jump", 1.5 if q.k == 3 else randf_range(0.95, 1.1))
			if q.k == 2: q.dead = true
	for s in stars.duplicate():
		if s.distance_to(p + Vector2(0, -45)) < 52:
			stars.erase(s)
			bonus += 1
			Snd.sfx("coin")
	if v.x != 0: me.face = 1 if v.x > 0 else -1
	me.position = p
	cam = minf(cam, p.y - 270)
	world.position.y = -cam
	plats = plats.filter(func(q): return q.y < cam + 700)
	_fill()
	info.text = "الارتفاع %d م     نجوم %d" % [int(-cam / 10), bonus]
	gfx.queue_redraw()
	if p.y > cam + 640:
		over = true
		Snd.sfx("lose")
		var sc := int(-cam / 10) + bonus * 5
		result("jump", sc, 10 + sc / 6 + bonus, "هبوط أنيق من ارتفاع %d متر!" % int(-cam / 10))

func _dg() -> void:
	gfx.draw_rect(Rect2(326, cam - 80, 628, 760), Color(0.05, 0.04, 0.2, 0.38))
	for x in [326, 950]: gfx.draw_rect(Rect2(x, cam - 80, 5, 760), Color("#a77bff"))
	for q in plats:
		if q.dead: continue
		var r := Rect2(q.x - q.w / 2, q.y, q.w, 20)
		gfx.draw_style_box(box("#17122e", "", 12, 0, 0), r.grow(4))
		gfx.draw_style_box(box(["#35c96f", "#3aa0ff", "#c98a5a", "#ff5fa8"][q.k], "", 9, 0, 0), r)
		gfx.draw_style_box(box("#ffffff55", "", 5, 0, 0), Rect2(r.position + Vector2(6, 3), Vector2(r.size.x - 12, 5)))
		if q.k == 2: gfx.draw_line(Vector2(q.x - 12, q.y), Vector2(q.x + 8, q.y + 20), Color("#17122e"), 3)
	for s in stars:
		var pts := PackedVector2Array()
		for i in 10: pts.append(s + Vector2.from_angle(-PI / 2 + i * TAU / 10 + sin(clock * 3) * 0.2) * (19 if i % 2 == 0 else 8))
		gfx.draw_colored_polygon(pts, Color("#ffc83a"))
