extends Screen

var _tab := -1       # 0 adventure, 1 war, 2 social
const PLACES := [["plaza", "ساحة اللقاء", "tent"], ["cafe", "المقهى", "coffee"], ["restaurant", "المطعم", "utensils"], ["beach", "الشاطئ", "waves"], ["garden", "الحديقة", "trees"], ["arcade", "قاعة الألعاب", "gamepad-2"], ["party", "ساحة الاحتفالات", "party-popper"], ["house", "غرفة المجموعة", "house"]]

func build() -> void:
	if _tab < 0: _tab = Nav.args.get("tab", 0)
	bg("map", 0.5)
	bgr.stretch_mode = TextureRect.STRETCH_SCALE
	header(["خريطة العالم", "حرب الوحوش", "العالم الاجتماعي"][_tab])
	for i in 3:
		btn(root, Rect2([850, 966, 1082][i], 14, 112, 42), ["مغامرات", "حرب", "اجتماعي"][i], "gold" if _tab == i else "navy", func(): _tab = i; rebuild(), "", 18)
	if _tab == 2:
		for i in PLACES.size():
			var q: Array = PLACES[i]
			var p := _pic(Rect2(960 - (i % 4) * 300, 80 + (i / 4) * 242, 280, 224), "bg/%s.jpg" % ("night" if q[0] == "house" else q[0]), "#8fb0ff")
			btn(p, Rect2(26, 158, 228, 52), q[1], "blue", Nav.go.bind("place", {"id": q[0]}), q[2], 21)
		return
	for i in Game.REGIONS.size():
		var g: Dictionary = Game.REGIONS[i]
		var open: bool = Game.region_open(g)
		var p := _pic(Rect2(1014 - (i % 5) * 246, 74 + (i / 5) * 248, 234, 236), "stage/sky_%s.webp" % g.id, "#ffc83a" if open else "#5f6890")
		for l in ["far", "mid"]:
			var t := img(p, Rect2(-60, 6, 368, 207), "stage/%s_%s.webp" % [l, g.id])
			t.stretch_mode = TextureRect.STRETCH_SCALE
			if not open: t.modulate = Color(0.4, 0.4, 0.5)
		var dark := ColorRect.new()
		dark.color = Color("#141d49")
		add_to(dark, Rect2(0, 160, 234, 80), p)
		var m := Mob.new()
		m.tex = load("res://assets/art/golem.png") if g.boss == "golem" else load("res://assets/mobs/b_%s.webp" % g.boss)
		m.whole = g.boss == "golem"
		m.modulate = Color.WHITE if open else Color(0.12, 0.1, 0.25)
		m.position = Vector2(150, 148)
		p.add_child(m)
		if not open: img_icon(p, Rect2(88, 62, 58, 58), "lock", "#ffd77a")
		var total := 1 if g.id == "fortress" else 3
		if _tab == 0:
			for s in total:
				var got: bool = Game.s.done.has(g.id + str(s + 1))
				img_icon(p, Rect2(18 + s * 28, 14, 26, 26), "star", "#ffc83a" if got else "#2a3360")
		btn(p, Rect2(8, 168, 218, 58), g.name, "gray" if not open else "red" if _tab == 1 else "gold" if g.id == "fortress" else "blue", _region.bind(g, open, total), "lock" if not open else "swords", 19)

func _pic(r: Rect2, art: String, ring: String) -> Panel:
	var p := panel(root, r, "#141d49", ring, 18)
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	img(p, Rect2(Vector2.ZERO, r.size), art, true)
	return p

func _region(g: Dictionary, open: bool, total: int) -> void:
	if not open:
		toast("أكمل %d مراحل لفتح %s" % [g.need, g.name], "lock")
		return
	if _tab == 1:
		dialog("حرب: %s" % g.name, "الموجات: وحوش بلا نهاية وزعيم كل 5 موجات (أفضل نتيجة %d).\nطريق الوحش: طرقات وعرة وكهوف ومتاهة وفخاخ حتى تصل إلى %s." % [int(Game.s.score.get("war", 0)), g.bn], [["رجوع", "navy", Callable()], ["الموجات", "red", func(): Nav.go("adventure", {"region": g.id, "war": true})], ["طريق الوحش", "gold", func(): Nav.go("adventure", {"region": g.id, "stage": 1 if g.id == "fortress" else 3, "raid": true})]])
		return
	if total == 1:
		dialog(g.name, "%s ينتظرك في نهاية الطريق. تجاوز الفخاخ والمتاهة أولاً." % g.bn, [["رجوع", "navy", Callable()], ["واجه الزعيم", "gold", func(): Nav.go("adventure", {"region": g.id, "stage": 1})]])
		return
	var acts := []
	for s in [1, 2, 3]:
		var ok: bool = s == 1 or Game.s.done.has(g.id + str(s - 1))
		acts.append(["المرحلة %d" % s if s < 3 else "الزعيم", ["blue", "gold", "red"][s - 1] if ok else "gray", func():
			if ok: Nav.go("adventure", {"region": g.id, "stage": s})
			else: toast("أكمل المرحلة السابقة أولاً", "lock")])
	acts.append(["رجوع", "navy", Callable()])
	dialog(g.name, "مرحلتان ثم طريق طويل إلى %s." % g.bn, acts)

class Mob extends Node2D:
	var tex: Texture2D
	var whole := false
	var _t := randf() * 5
	func _process(d: float) -> void:
		_t += d
		queue_redraw()
	func _draw() -> void:
		if whole:
			draw_texture_rect(tex, Rect2(-70, -110, 140, 120), false)
			return
		var f := int(_t * 6) % 6
		draw_texture_rect_region(tex, Rect2(-70, -128, 140, 140), Rect2((f % 4) * 640, (f / 4) * 640, 640, 640))
