extends Screen

const DIRS := ["arrow-big-left", "arrow-big-down", "arrow-big-up", "arrow-big-right"]
const COLS := ["#ff5fa8", "#3aa0ff", "#35c96f", "#ffae2e"]
const BEAT := 60.0 / 128.0
const HIT_Y := 420.0
var notes := []         # {t, l, hit}
var t := -2.0
var score := 0
var combo := 0
var top := 0
var lay: Control
var me: Actor
var pal: Actor
var info: Label
var fb: Label
var press := [0.0, 0.0, 0.0, 0.0]
var tex := []
var ended := false

func build() -> void:
	Snd.music("party")
	bg("party")
	header("تحدي الرقص", false)
	for d in DIRS: tex.append(load("res://assets/icons/%s.svg" % d))
	me = actor_at(root, Actor.player(), Vector2(215, 500), 2.1)
	var ids: Array = Game.NPC.keys().filter(func(k): return not Game.s.blocked.has(k))
	pal = actor_at(root, Actor.make(Game.s.best if Game.s.best != "" else (ids.pick_random() if not ids.is_empty() else "warrior")), Vector2(1075, 500), 2.1)
	pal.face = -1
	pal.anim = "dance"
	var b := BEAT * 4
	while b < 38.0:
		notes.append({"t": b, "l": randi() % 4, "hit": false})
		if b > 18 and randf() < 0.3: notes.append({"t": b + BEAT / 2, "l": randi() % 4, "hit": false})
		b += BEAT * (2 if b < 10 else 1)
	lay = Control.new(); lay.mouse_filter = MOUSE_FILTER_IGNORE
	add_to(lay, Rect2(390, 70, 500, 500), root)
	lay.draw.connect(_dn)
	info = label(root, Rect2(20, 14, 380, 44), "", 25, "#ffd77a", HORIZONTAL_ALIGNMENT_LEFT)
	fb = label(root, Rect2(390, 220, 500, 80), "", 52, "#ffc83a")

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed:
		var p: Vector2 = e.position - root.global_position
		if p.x > 380 and p.x < 900 and p.y > 330: _hit(clampi(int((p.x - 390) / 125), 0, 3))
	elif e is InputEventKey and e.pressed and not e.echo:
		var i := [KEY_LEFT, KEY_DOWN, KEY_UP, KEY_RIGHT].find(e.physical_keycode)
		if i >= 0: _hit(i)

func _hit(l: int) -> void:
	press[l] = 1.0
	var best = null
	for n in notes:
		if not n.hit and n.l == l and absf(n.t - t) < 0.2 and (best == null or absf(n.t - t) < absf(best.t - t)): best = n
	if best == null:
		combo = 0
		return
	best.hit = true
	combo += 1
	top = maxi(top, combo)
	var perfect := absf(best.t - t) < 0.085
	score += (30 if perfect else 15) + mini(combo, 20) / 2
	_say("ممتاز!" if perfect else "جيد", "#ffc83a" if perfect else "#7fe0ff")
	Snd.sfx("coin", 1.0 + mini(combo, 12) * 0.04)
	me.anim = ["d_wave", "dance", "cheer", "d_robot"][l]
	if combo % 10 == 0: burst(Vector2(215, 330))

func _say(s: String, c: String) -> void:
	fb.text = s + ("  x%d" % combo if combo > 2 else "")
	fb.add_theme_color_override("font_color", Color(c))
	fb.modulate.a = 1.0

func _process(d: float) -> void:
	if lay == null or ended: return
	t += d
	for i in 4: press[i] = maxf(0, press[i] - d * 5)
	fb.modulate.a = maxf(0, fb.modulate.a - d * 1.6)
	for n in notes:
		if not n.hit and t - n.t > 0.2:
			n.hit = true
			combo = 0
			me.anim = "slip" if randf() < 0.4 else "idle"
			_say("فاتتك!", "#ff6b6b")
	info.text = "النتيجة %d" % score
	lay.queue_redraw()
	if t > 40.0:
		ended = true
		if score >= 1500: Game.award("dance")
		result("dance", score, 10 + score / 25, "أطول سلسلة: %d" % top)

func _dn() -> void:
	lay.draw_style_box(box("#0d0a2acc", "#a77bff", 18, 3), Rect2(0, 0, 500, 500))
	for i in 4:
		var c := Vector2(62.5 + i * 125, HIT_Y)
		lay.draw_rect(Rect2(i * 125 + 4, 4, 117, 492), Color(COLS[i], 0.06 + press[i] * 0.2))
		lay.draw_circle(c, 52, Color(COLS[i], 0.25 + press[i] * 0.5))
		lay.draw_arc(c, 52, 0, TAU, 40, Color.WHITE, 4, true)
		lay.draw_texture_rect(tex[i], Rect2(c - Vector2(30, 30), Vector2(60, 60)), false, Color(1, 1, 1, 0.8))
	for n in notes:
		var y: float = HIT_Y - (n.t - t) * 300
		if n.hit or y < 30 or y > 490: continue
		var c := Vector2(62.5 + n.l * 125, y)
		lay.draw_circle(c, 44, Color("#17122e"))
		lay.draw_circle(c, 40, Color(COLS[n.l]))
		lay.draw_texture_rect(tex[n.l], Rect2(c - Vector2(27, 27), Vector2(54, 54)), false)
