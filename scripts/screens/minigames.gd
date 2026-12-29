extends Screen

const G := [["race", "السباق المجنون", "flag", "blue", "اضغط بسرعة واقفز فوق الموز", "forest"], ["dance", "تحدي الرقص", "music", "pink", "اتبع الأسهم مع الإيقاع", "party"], ["jump", "برج القفز", "chevrons-up", "green", "اقفز لأعلى ولا تسقط", "castle"], ["pie", "معركة الكعك", "cake-slice", "gold", "مقلب آمن: كعكة في الوجه!", "cafe"]]

func build() -> void:
	Snd.music("party")
	bg("arcade", 0.35)
	header("الألعاب المصغرة")
	for i in 4:
		var g: Array = G[i]
		var p := panel(root, Rect2(950 - i * 306, 84, 292, 390), "#141d49", PAL[g[3]][0], 20)
		var a := panel(p, Rect2(10, 10, 272, 170), "#24307a", "#ffffff60", 14)
		a.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		img(a, Rect2(0, 0, 272, 170), "bg/%s.jpg" % g[5], true)
		var c := actor_at(a, Actor.make(["zaki", "sara", "nini", "khaled"][i]), Vector2(136, 156), 1.05)
		c.anim = ["run", "dance", "jump", "laugh"][i]
		if i == 3:
			c.pie = 9999.0
		label(p, Rect2(6, 186, 280, 42), g[1], 27, "#ffd77a")
		label(p, Rect2(14, 228, 264, 50), g[4], 18, "#dbe6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
		label(p, Rect2(10, 280, 272, 30), "أفضل نتيجة: %d" % int(Game.s.score.get(g[0], 0)), 18, "#9fe8ff")
		btn(p, Rect2(46, 318, 200, 58), "العب", g[3], Nav.go.bind(g[0]), g[2], 26)
	btn(root, Rect2(470, 490, 340, 66), "لعبة عشوائية", "purple", func(): Nav.go(G.pick_random()[0]), "dices", 26)
	btn(root, Rect2(32, 490, 292, 66), "الترتيب", "navy", Nav.go.bind("events"), "trophy", 24)
