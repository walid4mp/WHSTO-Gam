extends Screen

var spots := []         # {a, base, up, t, id, state, love}
var pies := []          # {p, q, t, i}
var t := 35.0
var hits := 0
var combo := 0
var info: Label
var fx: Control
var over := false

func build() -> void:
	Snd.music("party")
	bg("cafe")
	for i in 5:
		var hold := Control.new()
		hold.clip_contents = true
		hold.mouse_filter = MOUSE_FILTER_IGNORE
		var front := i % 2 == 0
		add_to(hold, Rect2(60 + i * 236, 120 if not front else 200, 210, 214), root)
		spots.append({"hold": hold, "a": null, "up": 0.0, "t": randf_range(0.2, 1.8), "love": false, "hit": false})
		var tb := panel(root, Rect2(50 + i * 236, 332 if not front else 412, 230, 74), ["#8f3ff0", "#2f86f5", "#f55a9f", "#22bd57", "#ea4354"][i], "#ffffff", 16)
		tb.mouse_filter = MOUSE_FILTER_IGNORE
		img_icon(tb, Rect2(95, 17, 40, 40), "cake-slice")
	header("معركة الكعك", false)
	info = label(root, Rect2(20, 14, 400, 44), "", 25, "#ffd77a", HORIZONTAL_ALIGNMENT_LEFT)
	label(root, Rect2(240, 520, 800, 40), "المس من يظهر لترميه بالكعكة. لا ترمِ من يحمل قلباً!", 21)
	fx = Control.new(); fx.mouse_filter = MOUSE_FILTER_IGNORE
	add_to(fx, Rect2(0, 0, 1280, 576), root)
	fx.draw.connect(_df)

func _input(e: InputEvent) -> void:
	if over or not (e is InputEventScreenTouch and e.pressed) or fx == null: return
	var p: Vector2 = e.position - root.global_position
	if p.y < 70: return
	Snd.sfx("swing", 1.2)
	var idx := -1
	for i in spots.size():
		var s: Dictionary = spots[i]
		if s.a and not s.hit and s.up > 0.35 and Rect2(s.hold.position, s.hold.size).has_point(p): idx = i
	pies.append({"p": Vector2(640, 600), "q": p, "t": 0.0, "i": idx})
	if idx >= 0: spots[idx].hit = true

func _process(d: float) -> void:
	if fx == null or over: return
	t -= d
	for i in spots.size():
		var s: Dictionary = spots[i]
		s.t -= d
		if s.a == null:
			if s.t <= 0:
				var ids: Array = Game.NPC.keys() + ["warrior", "archer", "mage", "rogue"]
				s.a = Actor.make(ids.filter(func(k): return not Game.s.blocked.has(k)).pick_random())
				s.love = randf() < 0.17
				s.a.anim = "heart" if s.love else ["laugh", "wave", "cheer", "dance"].pick_random()
				s.a.scale = Vector2(1.5, 1.5)
				s.hold.add_child(s.a)
				s.hit = false
				s.up = 0.0
				s.t = randf_range(1.0, 1.7) * (0.65 + t / 90.0)
		else:
			var goal := 1.0 if s.t > 0 or s.a.pie > 0 else 0.0
			s.up = move_toward(s.up, goal, d * 6)
			s.a.position = Vector2(105, 420 - s.up * 200)
			if goal == 0.0 and s.up <= 0:
				s.a.queue_free()
				s.a = null
				s.t = randf_range(0.2, 1.1)
	for q in pies.duplicate():
		q.t += d * 5.5
		if q.t >= 1:
			pies.erase(q)
			if q.i >= 0 and spots[q.i].a: _land(q.i, q.q)
			else: combo = 0
	info.text = "أصبت %d     %d ث" % [hits, maxi(0, ceili(t))]
	fx.queue_redraw()
	if t <= 0:
		over = true
		Game.s.stats.pie += hits
		if Game.s.stats.pie >= 25: Game.award("prank")
		result("pie", hits, 10 + maxi(0, hits) * 3, "الجميع ملطخ بالكريمة ويضحك!")

func _land(i: int, at: Vector2) -> void:
	var s: Dictionary = spots[i]
	s.a.pie = 0.9
	Game.vibe(20)
	burst(at, ["#fff6e0", "#ffffff", "#ff5fa8"], 16)
	if s.love:
		hits = maxi(0, hits - 2)
		combo = 0
		Snd.sfx("hurt")
		toast("أوه! كان يحمل قلباً  -2", "heart-crack")
	else:
		combo += 1
		hits += 1 + int(combo % 5 == 0)
		s.a.anim = "laugh"
		Snd.sfx("hit", 0.7)
		Snd.sfx("laugh", randf_range(0.9, 1.3))

func _df() -> void:
	for q in pies:
		var p: Vector2 = q.p.lerp(q.q, q.t) - Vector2(0, sin(q.t * PI) * 120)
		var r := lerpf(46, 26, q.t)
		fx.draw_circle(p, r + 4, Color("#17122e"))
		fx.draw_circle(p, r, Color("#c98a4a"))
		fx.draw_circle(p, r * 0.78, Color("#fff6e0"))
		fx.draw_circle(p, r * 0.25, Color("#e8324a"))
