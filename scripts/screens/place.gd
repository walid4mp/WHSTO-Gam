extends Screen
## Walkable social area without combat: talk, emote, harmless pranks, photos, random funny moments.

const P := {"plaza": "ساحة اللقاء", "cafe": "المقهى", "restaurant": "المطعم", "beach": "الشاطئ", "garden": "الحديقة", "arcade": "قاعة الألعاب", "party": "ساحة الاحتفالات", "house": "غرفة المجموعة"}
const LINES := {"plaza": ["سمعت أن السباق اليوم مجنون!", "هل رأيت المنطاد؟"], "cafe": ["قهوتي هربت مني", "الكعك هنا أسطوري"], "restaurant": ["الطباخ خالد... احذر الفلفل!", "المنظر من هنا رائع"], "beach": ["الماء بارد جداااً", "بنيت قلعة رمل فسكنها سلطعون"], "garden": ["هذه الزهرة تشبهك", "أستمع إلى العصافير"], "arcade": ["كسرت الرقم القياسي... وكسرت الزر", "جولة رقص؟"], "party": ["ارقصوا!", "أين الكعكة؟"], "house": ["هذه غرفتنا السرية", "من ترك جواربه هنا؟"]}
const FUN := [["انزلق %s على موزة!", "slip"], ["%s يرقص فجأة بلا سبب!", "dance"], ["نكتة قديمة أضحكت %s", "laugh"], ["%s يقلّد الروبوت", "d_robot"]]

var id := "plaza"
var pad: Pad
var me: Actor
var x := 420.0
var npc := []
var near := -1
var acts: Control
var top: Control
var emo: Control
var _emo_t := 0.0
var _ev := 6.0
var gy := 512.0

func build() -> void:
	npc.clear()
	near = -1
	id = Nav.args.get("id", "plaza")
	Snd.music("party" if id in ["party", "arcade"] else "menu")
	bg("night" if id == "house" else id)
	header(P[id])
	top = Control.new(); top.mouse_filter = MOUSE_FILTER_IGNORE
	root.add_child(top)
	btn(top, Rect2(186, 14, 116, 42), "الأماكن", "blue", Nav.go.bind("world_map"), "map", 17)
	btn(top, Rect2(310, 14, 116, 42), "صورة", "pink", _photo, "camera", 17)
	if id == "arcade": btn(top, Rect2(500, 74, 280, 62), "العب الآن", "gold", Nav.go.bind("minigames"), "gamepad-2", 26)
	elif id == "party": btn(top, Rect2(500, 74, 280, 62), "الفعاليات", "gold", Nav.go.bind("events"), "trophy", 26)
	elif id == "house": btn(top, Rect2(500, 74, 280, 62), "محادثة المجموعة", "purple", Nav.go.bind("chat", {"id": "group"}), "messages-square", 23)
	elif id in ["beach", "restaurant", "garden"] and Game.romance_on() and Game.s.love.partner != "":
		btn(top, Rect2(500, 74, 280, 62), "ابدأ موعداً", "pink", Nav.go.bind("date", {"id": id}), "heart", 25)
	if id in ["plaza", "party", "house"]: _pavement()
	var ids := []
	for k in Game.NPC:
		if not Game.s.blocked.has(k) and (id != "house" or Game.is_friend(k)): ids.append(k)
	ids.shuffle()
	for i in mini(4 if id in ["plaza", "party", "house"] else 3, ids.size()):
		var a := actor_at(root, Actor.make(ids[i]), Vector2(240 + i * 250 + randf_range(-40, 40), gy - (i % 2) * 34), 1.15)
		a.anim = "dance" if id == "party" else "idle"
		a.face = [-1, 1].pick_random()
		npc.append({"a": a, "id": ids[i], "t": randf_range(1, 4), "to": a.position.x, "busy": 0.0})
	if id == "house" and npc.is_empty(): label(root, Rect2(290, 250, 700, 60), "أضف أصدقاء ليجتمعوا هنا", 28, "#ffd77a")
	if id == "restaurant":
		img(root, Rect2(560, 380, 200, 134), "art/table.png")
	me = actor_at(root, Actor.player(), Vector2(x, gy + 14), 1.2)
	pad = Pad.new()
	pad.stick_at = Vector2(120, 470)
	root.add_child(pad)
	emo = Control.new(); emo.mouse_filter = MOUSE_FILTER_IGNORE
	root.add_child(emo)
	var em := [["wave", "hand"], ["laugh", "smile"], ["dance", "music"], ["heart", "heart"], ["thumb", "check"]]
	if Game.count("d_wave") > 0: em.append(["d_wave", "waves"])
	if Game.count("d_robot") > 0: em.append(["d_robot", "zap"])
	for i in em.size():
		icon_btn(emo, Vector2(1212 - (i % 4) * 62, 506 - (i / 4) * 62), em[i][1], ["purple", "pink", "blue", "red"][i % 4], _emote.bind(em[i][0]), 54)
	acts = Control.new(); acts.mouse_filter = MOUSE_FILTER_IGNORE
	root.add_child(acts)

func _pavement() -> void:
	var g := Node2D.new()
	root.add_child(g)
	var c: Array = {"plaza": ["#d9c7a4", "#b79f78"], "party": ["#7c62b8", "#5f489c"], "house": ["#a8714a", "#855536"]}[id]
	g.draw.connect(func():
		g.draw_rect(Rect2(-600, 424, 2500, 500), Color("#17122e"))
		g.draw_rect(Rect2(-600, 430, 2500, 500), Color(c[0]))
		for r in 5:
			var y := 430.0 + r * 34
			g.draw_line(Vector2(-600, y), Vector2(1900, y), Color(c[1]), 4)
			for i in 26: g.draw_line(Vector2(-560 + i * 96 + (r % 2) * 48, y), Vector2(-564 + i * 96 + (r % 2) * 48, y + 34), Color(c[1]), 4))

func _emote(k: String) -> void:
	me.anim = k
	_emo_t = 2.6
	Game.task("emote")
	Game.s.stats.emotes += 1
	Snd.sfx({"laugh": "laugh", "heart": "heart"}.get(k, "pop"))
	for n in npc:
		if absf(n.a.position.x - x) < 260 and n.busy <= 0:
			n.a.anim = k if k != "thumb" else "cheer"
			n.a.face = 1 if x > n.a.position.x else -1
			n.busy = 2.4

func _process(d: float) -> void:
	if me == null: return
	_emo_t -= d
	x = clampf(x + pad.dir * 270 * d, 40, 1240)
	me.position.x = x
	if pad.dir != 0:
		me.anim = "run"
		me.face = 1 if pad.dir > 0 else -1
		_emo_t = 0
	elif _emo_t <= 0: me.anim = "idle"
	var bi := -1
	for i in npc.size():
		var n: Dictionary = npc[i]
		n.t -= d
		n.busy -= d
		if n.busy <= 0:
			if n.t <= 0:
				n.t = randf_range(3, 7)
				if randf() < 0.55: n.to = clampf(n.a.position.x + randf_range(-200, 200), 200, 1130)
				elif randf() < 0.6: say(root, n.a.position + Vector2(0, -165), LINES[id].pick_random())
			var dx: float = n.to - n.a.position.x
			if absf(dx) > 6 and i != near:
				n.a.position.x += signf(dx) * 80 * d
				n.a.face = 1 if dx > 0 else -1
				n.a.anim = "run"
				n.a.speed = 0.6
			else:
				n.a.anim = "dance" if id == "party" else "idle"
				n.a.speed = 1.0
		if absf(n.a.position.x - x) < 95 and (bi < 0 or absf(n.a.position.x - x) < absf(npc[bi].a.position.x - x)): bi = i
	if bi != near:
		near = bi
		_near_ui()
	if near >= 0: acts.position.x = clampf(npc[near].a.position.x, 230, 1050)
	_ev -= d
	if _ev <= 0 and not npc.is_empty():
		_ev = randf_range(9, 16)
		var n: Dictionary = npc.pick_random()
		var f: Array = FUN.pick_random()
		n.a.anim = f[1]
		n.busy = 2.6
		Snd.sfx("laugh")
		toast(f[0] % npc_name(n.id), "party-popper")

func _near_ui() -> void:
	for c in acts.get_children(): c.queue_free()
	if near < 0: return
	var k: String = npc[near].id
	npc[near].a.face = 1 if x > npc[near].a.position.x else -1
	label(acts, Rect2(-150, 212, 300, 34), npc_name(k), 22, "#ffd77a")
	btn(acts, Rect2(76, 250, 130, 48), "تحدث", "blue", _talk.bind(k), "message-circle", 19)
	btn(acts, Rect2(-65, 250, 134, 48), "مقلب", "gold", _prank.bind(near), "cake-slice", 19)
	if Game.is_friend(k): btn(acts, Rect2(-206, 250, 134, 48), "الأصدقاء", "green", Nav.go.bind("friends"), "users", 17)
	else: btn(acts, Rect2(-206, 250, 134, 48), "إضافة", "green", func(): Game.add_friend(k); Snd.sfx("heart"); say(root, npc[near].a.position + Vector2(0, -165), "أهلاً بك صديقاً!"); _near_ui(), "user-plus", 19)

func _talk(k: String) -> void:
	if Game.is_friend(k): Nav.go("chat", {"id": k})
	else: say(root, npc[near].a.position + Vector2(0, -165), "أنا %s! %s. لنصبح أصدقاء؟" % [npc_name(k), Game.NPC[k].bio], 3.0)

func _prank(i: int) -> void:
	var n: Dictionary = npc[i]
	if not Game.is_friend(n.id):
		say(root, n.a.position + Vector2(0, -165), "المقالب للأصدقاء فقط!"); return
	n.busy = 3.0
	n.a.pie = 3.0
	n.a.anim = "laugh"
	me.anim = "laugh"
	_emo_t = 2.5
	Snd.sfx("hit", 0.7); Snd.sfx("laugh")
	burst(n.a.position + Vector2(0, -110), ["#fff6e0", "#ff5fa8", "#ffffff"], 20)
	say(root, n.a.position + Vector2(0, -175), ["لذيذة! دوري قادم...", "ههههه أمسكتني!", "كعكة مجانية؟ شكراً!"].pick_random())

func _photo() -> void:
	photo([pad, acts, emo, top])
