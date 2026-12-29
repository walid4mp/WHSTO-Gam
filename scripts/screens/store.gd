extends Screen

var _tab := -1
var _pos := 0
const CATS := [["weapon", "أسلحة"], ["outfit", "سكنات"], ["hat", "إضافات"], ["dance", "رقصات"], ["duo", "ثنائية"], ["gift", "هدايا"], ["use", "جرعات"]]

var _pairs := []

func _process(d: float) -> void:
	super(d)
	for q in _pairs:
		if is_instance_valid(q[0]): Duo.pose(q[0], q[1], q[2], Vector2(103, 128), 0.8, Time.get_ticks_msec() / 1000.0)

func build() -> void:
	if _tab < 0:
		_tab = Nav.args.get("tab", 0)
	_pairs.clear()
	bg("cafe", 0.35)
	header("المتجر")
	tabs(CATS.map(func(c): return c[1]), _tab, Rect2(300, 74, 950, 48), func(i): _tab = i; _pos = 0; rebuild())
	var keeper := panel(root, Rect2(30, 74, 250, 484))
	var k := actor_at(keeper, Actor.make("khaled", CATS[_tab][0] == "weapon"), Vector2(118, 250), 1.55)
	k.anim = "idle" if k.weapon != "" else "thumb"
	label(keeper, Rect2(14, 270, 222, 96), "الذهب والجواهر تربحهما من اللعب. لا دفع حقيقي!", 18, "#ffffff", HORIZONTAL_ALIGNMENT_CENTER, true)
	btn(keeper, Rect2(20, 370, 210, 54), "عجلات الحظ", "purple", Nav.go.bind("wheel"), "ferris-wheel", 20)
	btn(keeper, Rect2(20, 432, 210, 46), "حقيبتي", "green", Nav.go.bind("inventory"), "backpack", 22)
	var g := grid(root, Rect2(300, 132, 950, 432), 4)
	for id in Game.ITEMS:
		var it: Dictionary = Game.ITEMS[id]
		if (it.cat == CATS[_tab][0] or (CATS[_tab][0] == "duo" and it.cat == "love" and Game.romance_on())) and it.price > 0: _card(g, id, it)
	var sc: ScrollContainer = g.get_parent()
	await get_tree().process_frame
	if is_instance_valid(sc): sc.scroll_vertical = _pos

func _card(g: Control, id: String, it: Dictionary) -> void:
	var own: bool = Game.count(id) > 0 and not it.cat in ["gift", "use"]
	var gem: bool = it.get("cur", "") == "gem"
	var p := row(g, Vector2(226, 290), false, "#141d49f5")
	var pv := panel(p, Rect2(10, 10, 206, 136), "#26337f", PAL[it.col][0], 12)
	pv.mouse_filter = MOUSE_FILTER_IGNORE
	pv.clip_contents = true
	match it.cat:
		"weapon":
			img(pv, Rect2(3, 28, 200, 80), "weapons/%s.webp" % id)
		"outfit", "dance", "hat":
			var a := actor_at(pv, Actor.player(), Vector2(103, 130), 0.84)
			if it.cat == "outfit": a.dress(id, "h_none")
			elif it.cat == "hat": a.dress(Game.s.outfit, id)
			else: a.anim = id
		"duo", "love":
			var a := actor_at(pv, Actor.player(), Vector2(70, 128), 0.8)
			var b := actor_at(pv, Actor.make(Game.s.love.partner if it.cat == "love" and Game.s.love.partner != "" else "khaled" if it.cat == "duo" else "sara"), Vector2(136, 128), 0.8)
			_pairs.append([a, b, id])
		_:
			img_icon(pv, Rect2(63, 28, 80, 80), it.icon, PAL[it.col][0])
	label(p, Rect2(4, 148, 218, 32), it.name, 20, "#ffd77a")
	if it.cat == "weapon":
		label(p, Rect2(4, 176, 218, 24), it.desc, 14, "#dbe6ff")
		rlabel(p, Rect2(150, 200, 66, 22), "القوة", 13, "#cdd6ff")
		bar(p, Rect2(14, 205, 132, 13), clampf(it.dmg * it.get("n", 1) / it.cd / 190.0, 0.1, 1.0), "#ff5a5a")
	else: label(p, Rect2(8, 178, 210, 46), it.desc, 15, "#dbe6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
	var b := btn(p, Rect2(12, 230, 202, 50), "مملوك" if own else str(int(it.price)), "gray" if own else "blue" if gem else "gold", _buy.bind(id, own), "check" if own else "gem" if gem else "shopping-cart", 21)
	b.mouse_filter = MOUSE_FILTER_PASS

func _buy(id: String, own: bool) -> void:
	_pos = _scroll_now()
	if own:
		toast("تجده في حقيبتك", "backpack")
	elif Game.buy(id):
		Snd.sfx("coin")
		var it: Dictionary = Game.ITEMS[id]
		rebuild()
		if it.cat in ["weapon", "outfit", "hat"]:
			dialog("تم الشراء", "%s أصبح لك. هل تستخدمه الآن؟" % it.name, [["لاحقاً", "navy", Callable()], ["استخدمه", "gold", func(): Game.s[it.cat] = id; Game.save(); Snd.sfx("win", 1.4); toast("تم التجهيز", "check")]])
		else: toast("تم شراء %s" % it.name, "check")
	else:
		if Game.ITEMS[id].get("cur", "") == "gem": toast("تحتاج %d جوهرة إضافية. اربحها من المهام" % (Game.ITEMS[id].price - Game.s.gems), "gem")
		else: toast("تحتاج %d عملة إضافية. العب الحرب لتربح!" % (Game.ITEMS[id].price - Game.s.coins), "triangle-alert")

func _scroll_now() -> int:
	for c in root.get_children():
		if c is ScrollContainer: return c.scroll_vertical
	return 0
