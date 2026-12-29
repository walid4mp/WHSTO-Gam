extends Screen

var _tab := 0
var _sel := ""
const CATS := [["weapon", "أسلحة"], ["outfit", "سكنات"], ["hat", "إضافات"], ["dance", "رقصات"], ["duo", "ثنائية"], ["gift", "هدايا"], ["use", "جرعات"]]

func build() -> void:
	bg("castle", 0.4)
	header("الحقيبة")
	tabs(CATS.map(func(c): return c[1]), _tab, Rect2(330, 74, 920, 48), func(i): _tab = i; _sel = ""; rebuild())
	var cat: String = CATS[_tab][0]
	var ids: Array = Game.weapons() if cat == "weapon" else Game.ITEMS.keys().filter(func(id): return (Game.ITEMS[id].cat == cat or (cat == "duo" and Game.ITEMS[id].cat == "love" and Game.romance_on())) and Game.count(id) > 0)
	var now: String = Game.weapon() if cat == "weapon" else str(Game.s.get(cat, "")) if cat in ["outfit", "hat"] else ""
	if _sel == "" and not ids.is_empty():
		_sel = now if ids.has(now) else ids[0]
	var g := grid(root, Rect2(640, 136, 610, 422), 4)
	for id in ids:
		var it: Dictionary = Game.ITEMS[id]
		var p := row(g, Vector2(142, 130), false, "#3a4cb0" if id == _sel else "#1c2866")
		p.clip_contents = true
		match cat:
			"weapon": img(p, Rect2(8, 22, 126, 60), "weapons/%s.webp" % id)
			"outfit": actor_at(p, Actor.player(), Vector2(71, 98), 0.62).dress(id, "h_none")
			_:
				if it.has("art"): img(p, Rect2(26, 12, 90, 74), "art/%s.png" % it.art)
				else: img_icon(p, Rect2(41, 18, 60, 60), it.icon, PAL[it.col][0])
		label(p, Rect2(2, 98, 138, 30), it.name, 15)
		if id == now: img_icon(p, Rect2(8, 8, 26, 26), "check", "#35e06f")
		if cat in ["gift", "use"]: label(p, Rect2(4, 2, 48, 28), "×%d" % Game.count(id), 17, "#ffd77a")
		var hit := Button.new(); hit.flat = true; hit.focus_mode = FOCUS_NONE; hit.mouse_filter = MOUSE_FILTER_PASS
		add_to(hit, Rect2(0, 0, 142, 130), p)
		hit.pressed.connect(func(): _sel = id; Snd.sfx("pop"); rebuild())
	if ids.is_empty():
		label(root, Rect2(660, 290, 570, 60), "لا شيء هنا بعد. زر المتجر!", 24, "#ffd77a")
	var c := panel(root, Rect2(30, 74, 280, 484))
	var a := actor_at(c, Actor.player(true), Vector2(118, 300), 1.8)
	label(c, Rect2(0, 316, 280, 34), Game.s.name, 24)
	label(c, Rect2(0, 352, 280, 30), "الصحة %d   الضربة %d" % [Game.max_hp(), Game.atk()], 19, "#cdd6ff")
	btn(c, Rect2(30, 404, 220, 58), "المتجر", "gold", Nav.go.bind("store"), "store", 22)
	var d := panel(root, Rect2(330, 136, 296, 422))
	if _sel == "": return
	var it: Dictionary = Game.ITEMS[_sel]
	if cat == "weapon": img(panel(d, Rect2(18, 20, 260, 114), "#26337f", PAL[it.col][0], 14), Rect2(10, 10, 240, 94), "weapons/%s.webp" % _sel)
	else: tile(d, Rect2(93, 24, 110, 110), it.icon, it.col)
	label(d, Rect2(10, 144, 276, 40), it.name, 25, "#ffd77a")
	label(d, Rect2(16, 184, 264, 60), it.desc, 18, "#ffffff", HORIZONTAL_ALIGNMENT_CENTER, true)
	match cat:
		"weapon":
			a.weapon = _sel
			label(d, Rect2(16, 248, 264, 30), "الضربة %d   كل %.2f ثانية" % [Game.atk(_sel), it.cd], 17, "#cdd6ff")
			label(d, Rect2(16, 278, 264, 30), "بدّل السلاح أثناء القتال بزر التبديل", 14, "#9fe8ff")
			_use(d, cat)
		"outfit", "hat":
			a.dress(_sel if cat == "outfit" else Game.s.outfit, _sel if cat == "hat" else Game.s.hat)
			_use(d, cat)
		"dance":
			a.weapon = ""
			a.anim = _sel
			label(d, Rect2(10, 330, 276, 60), "تظهر في الحركات التعبيرية", 18, "#cdd6ff")
		"duo":
			label(d, Rect2(10, 260, 276, 60), "ارقصها مع صديق في الساحات" if it.cat == "duo" else "ارقصها مع شريكك في الموعد", 17, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
			btn(d, Rect2(38, 330, 220, 66), "إلى الساحة", "pink", Nav.go.bind("place", {"id": "party"}), "party-popper", 22)
		"gift":
			btn(d, Rect2(38, 330, 220, 66), "إهداء صديق", "pink", Nav.go.bind("friends"), "gift", 23)
		"use":
			label(d, Rect2(10, 320, 276, 70), "استخدمها من زر القلب أثناء القتال", 18, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)

func _use(d: Control, cat: String) -> void:
	btn(d, Rect2(38, 330, 220, 66), "تجهيز", "gold", func(): Game.s[cat] = _sel; Game.save(); Snd.sfx("win", 1.4); rebuild(), "check", 26)
