extends Screen

var _tab := 0
var _sel := ""
const CATS := [["outfit", "أزياء"], ["hat", "إضافات"], ["dance", "رقصات"], ["gift", "هدايا"], ["use", "جرعات"]]

func build() -> void:
	bg("castle", 0.4)
	header("الحقيبة")
	tabs(CATS.map(func(c): return c[1]), _tab, Rect2(330, 74, 920, 48), func(i): _tab = i; _sel = ""; rebuild())
	var ids := []
	for id in Game.ITEMS:
		if Game.ITEMS[id].cat == CATS[_tab][0] and Game.count(id) > 0:
			ids.append(id)
	if _sel == "" and not ids.is_empty():
		_sel = ids[0]
	var g := panel(root, Rect2(640, 136, 610, 422))
	for i in 12:
		var r := Rect2(466 - (i % 4) * 146, 14 + (i / 4) * 134, 130, 124)
		if i >= ids.size():
			panel(g, r, "#0a103080", "#33427f", 14)
			continue
		var id: String = ids[i]
		var it: Dictionary = Game.ITEMS[id]
		var p := panel(g, r, "#24307a", "#ffc83a" if id == _sel else PAL[it.col][0], 14)
		if it.has("art"): img(p, Rect2(20, 10, 90, 74), "art/%s.png" % it.art)
		else: img_icon(p, Rect2(35, 14, 60, 60), it.icon, PAL[it.col][0])
		label(p, Rect2(2, 88, 126, 32), it.name, 16)
		if Game.s.outfit == id or Game.s.hat == id: img_icon(p, Rect2(6, 6, 26, 26), "check", "#35e06f")
		if it.cat in ["gift", "use"]: label(p, Rect2(4, 2, 44, 28), "×%d" % Game.count(id), 17, "#ffd77a")
		var hit := Button.new(); hit.flat = true; hit.focus_mode = FOCUS_NONE
		add_to(hit, Rect2(0, 0, 130, 124), p)
		hit.pressed.connect(func(): _sel = id; Snd.sfx("pop"); rebuild())
	if ids.is_empty():
		label(g, Rect2(30, 160, 550, 60), "لا شيء هنا بعد. زر المتجر!", 24, "#ffd77a")
	var c := panel(root, Rect2(30, 74, 280, 484))
	var a := actor_at(c, Actor.player(true), Vector2(140, 300), 1.9)
	label(c, Rect2(0, 316, 280, 34), Game.s.name, 24)
	label(c, Rect2(0, 352, 280, 30), "الصحة %d   القوة %d" % [Game.max_hp(), Game.atk()], 19, "#cdd6ff")
	btn(c, Rect2(30, 404, 220, 58), "المتجر", "gold", Nav.go.bind("store"), "store", 22)
	var d := panel(root, Rect2(330, 136, 296, 422))
	if _sel != "":
		var it: Dictionary = Game.ITEMS[_sel]
		tile(d, Rect2(93, 24, 110, 110), it.icon, it.col)
		label(d, Rect2(10, 148, 276, 40), it.name, 26, "#ffd77a")
		label(d, Rect2(16, 190, 264, 90), it.desc, 19, "#ffffff", HORIZONTAL_ALIGNMENT_CENTER, true)
		match it.cat:
			"outfit", "hat":
				a.dress(_sel if it.cat == "outfit" else Game.s.outfit, _sel if it.cat == "hat" else Game.s.hat)
				btn(d, Rect2(38, 330, 220, 66), "تجهيز", "gold", func(): Game.s[it.cat] = _sel; Game.save(); Snd.sfx("win", 1.4); rebuild(), "check", 26)
			"dance":
				a.anim = _sel
				label(d, Rect2(10, 330, 276, 60), "تظهر في الحركات التعبيرية", 18, "#cdd6ff")
			"gift":
				btn(d, Rect2(38, 330, 220, 66), "إهداء صديق", "pink", Nav.go.bind("friends"), "gift", 23)
			"use":
				label(d, Rect2(10, 320, 276, 70), "استخدمها من زر القلب أثناء المغامرة", 18, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
