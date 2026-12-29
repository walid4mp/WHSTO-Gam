extends Screen

var _tab := -1
const CATS := [["outfit", "أزياء"], ["gift", "هدايا"], ["dance", "رقصات"], ["hat", "إضافات"], ["use", "جرعات"]]

func build() -> void:
	if _tab < 0:
		_tab = Nav.args.get("tab", 0)
	bg("cafe", 0.3)
	header("المتجر")
	tabs(CATS.map(func(c): return c[1]), _tab, Rect2(330, 74, 920, 48), func(i): _tab = i; rebuild())
	var keeper := panel(root, Rect2(30, 74, 280, 484))
	actor_at(keeper, Actor.make("khaled"), Vector2(140, 250), 1.6).anim = "thumb"
	label(keeper, Rect2(16, 270, 248, 90), "خالد: كل الأسعار بعملات تربحها من اللعب. لا دفع حقيقي!", 19, "#ffffff", HORIZONTAL_ALIGNMENT_CENTER, true)
	btn(keeper, Rect2(30, 400, 220, 58), "حقيبتي", "green", Nav.go.bind("inventory"), "backpack", 22)
	var i := 0
	for id in Game.ITEMS:
		var it: Dictionary = Game.ITEMS[id]
		if it.cat != CATS[_tab][0] or it.price == 0:
			continue
		var p := panel(root, Rect2(950 - i * 310, 140, 296, 418))
		var pv := panel(p, Rect2(48, 16, 200, 180), "#24307a", PAL[it.col][0], 16)
		if it.cat == "outfit" or it.cat == "dance" or it.cat == "hat":
			var a := actor_at(pv, Actor.player(), Vector2(100, 164), 1.15)
			if it.cat == "outfit": a.dress(id, Game.s.hat)
			elif it.cat == "hat": a.dress(Game.s.outfit, id)
			else: a.anim = id
		else:
			img_icon(pv, Rect2(50, 40, 100, 100), it.icon, PAL[it.col][0])
		label(p, Rect2(8, 204, 280, 36), it.name, 24, "#ffd77a")
		label(p, Rect2(14, 240, 268, 58), it.desc, 17, "#dbe6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
		coin(p, Vector2(110, 318), 14)
		label(p, Rect2(126, 298, 90, 40), str(it.price), 25)
		var own: bool = Game.count(id) > 0 and not it.cat in ["gift", "use"]
		btn(p, Rect2(38, 346, 220, 58), "مملوك" if own else "شراء", "gray" if own else "gold", _buy.bind(id, own), "check" if own else "shopping-cart", 24)
		i += 1

func _buy(id: String, own: bool) -> void:
	if own:
		toast("تجده في حقيبتك", "backpack")
	elif Game.buy(id):
		Snd.sfx("coin")
		rebuild()
		toast("تم شراء %s" % Game.ITEMS[id].name, "check")
	else:
		toast("تحتاج %d عملة إضافية" % (Game.ITEMS[id].price - Game.s.coins), "triangle-alert")
