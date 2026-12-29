extends Screen

var _social := false
const PLACES := [["plaza", "ساحة اللقاء", "tent"], ["cafe", "المقهى", "coffee"], ["restaurant", "المطعم", "utensils"], ["beach", "الشاطئ", "waves"], ["garden", "الحديقة", "trees"], ["arcade", "قاعة الألعاب", "gamepad-2"], ["party", "ساحة الاحتفالات", "party-popper"], ["house", "غرفة المجموعة", "house"]]

func build() -> void:
	bg("map", 0.45 if _social else 0.0)
	bgr.stretch_mode = TextureRect.STRETCH_SCALE
	header("خريطة العالم")
	btn(root, Rect2(186, 14, 118, 42), "مغامرات", "gold" if not _social else "navy", func(): _social = false; rebuild(), "", 18)
	btn(root, Rect2(310, 14, 118, 42), "اجتماعي", "gold" if _social else "navy", func(): _social = true; rebuild(), "", 18)
	if _social:
		for i in PLACES.size():
			var q: Array = PLACES[i]
			var r := Rect2(960 - (i % 4) * 300, 90 + (i / 4) * 236, 280, 216)
			var p := panel(root, r, "#141d49", "#8fb0ff", 18)
			p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
			img(p, Rect2(0, 0, 280, 216), "bg/%s.jpg" % ("night" if q[0] == "house" else q[0]), true)
			btn(p, Rect2(26, 150, 228, 52), q[1], "blue", Nav.go.bind("place", {"id": q[0]}), q[2], 21)
		return
	var spot := {"forest": Vector2(190, 190), "desert": Vector2(210, 420), "ice": Vector2(1040, 420), "cave": Vector2(640, 440), "fortress": Vector2(1040, 180)}
	btn(root, Rect2(540, 226, 200, 52), "ساحة اللقاء", "green", Nav.go.bind("place", {"id": "plaza"}), "tent", 21)
	for i in Game.REGIONS.size():
		var g: Dictionary = Game.REGIONS[i]
		var at: Vector2 = spot[g.id]
		var open: bool = Game.stages_done() >= g.need
		if open:
			var cnt := 0
			for k in Game.s.done:
				if k.begins_with(g.id):
					cnt += 1
			btn(root, Rect2(at.x - 110, at.y, 220, 54), g.name, "gold" if g.id == "fortress" else "blue", _region.bind(g), "crown" if g.id == "fortress" else "swords", 21)
			label(root, Rect2(at.x - 100, at.y + 56, 200, 28), "%d / %d" % [cnt, 1 if g.id == "fortress" else 2], 18, "#ffe3a0")
		else:
			btn(root, Rect2(at.x - 110, at.y, 220, 54), g.name, "gray", func(): toast("أكمل %d مراحل لفتح %s" % [g.need, g.name], "lock"), "lock", 21)

func _region(g: Dictionary) -> void:
	if g.id == "fortress":
		dialog(g.name, "حارس القلعة ينتظرك. اقفز فوق موجات الأرض وابتعد عن المناطق الحمراء.", [["رجوع", "navy", Callable()], ["واجه الزعيم", "gold", func(): Nav.go("adventure", {"region": "fortress", "stage": 1})]])
		return
	dialog(g.name, "اختر المرحلة. الثانية أطول وأصعب.", [["المرحلة 1", "blue", func(): Nav.go("adventure", {"region": g.id, "stage": 1})], ["المرحلة 2", "gold" if Game.s.done.has(g.id + "1") else "gray", func():
		if Game.s.done.has(g.id + "1"):
			Nav.go("adventure", {"region": g.id, "stage": 2})
		else:
			toast("أكمل المرحلة 1 أولاً", "lock")]])
