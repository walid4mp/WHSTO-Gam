extends Screen
## Seven welcome gifts, one a day. Missing a day keeps your place.

const LOOK := {"coin": ["عملة", "coins"], "gem": ["جواهر", "gem"], "potion": ["جرعات", "heart"], "cake": ["كعكة", "cake-slice"]}

func build() -> void:
	bg("party", 0.35)
	header("الهدية اليومية")
	var n := int(Game.s.gift.n)
	var open := Game.gift_ready()
	var at := n % 7 if open else posmod(n - 1, 7)
	label(root, Rect2(140, 74, 1000, 40), "هدية كل يوم تفتح فيه اللعبة. إن غبت يوماً تبقى في مكانك ولا تخسر شيئاً.", 20, "#ffe9a8")
	for i in 7:
		var g: Array = Game.GIFTS[i]
		var had: bool = i < at or (i == at and not open)
		var big := i == 6
		var p := panel(root, Rect2(1000 - i * 160 if not big else 40, 134, 150 if not big else 150, 260), "#24602ff0" if had else "#4a1fa0f5" if i == at else "#1c2858f0", "#ffc83a" if i == at else "#5870cf")
		label(p, Rect2(0, 6, 150, 34), "اليوم %d" % (i + 1), 20, "#ffd77a")
		if g[0] == "gem": img(p, Rect2(25, 48, 100, 100), "props/p_gem.webp")
		elif g[0] == "coin": coin(p, Vector2(75, 98), 38)
		else: tile(p, Rect2(35, 58, 80, 80), LOOK[g[0]][1], "pink")
		label(p, Rect2(0, 156, 150, 40), "%d" % g[1], 28)
		label(p, Rect2(0, 194, 150, 30), LOOK[g[0]][0], 18, "#cdd6ff")
		if had: img_icon(p, Rect2(59, 224, 32, 32), "check", "#5cff9a")
	btn(root, Rect2(440, 424, 400, 88), "استلم هدية اليوم" if open else "عد غداً لهدية جديدة", "gold" if open else "gray", _take, "gift", 29)

func _take() -> void:
	var g := Game.take_gift()
	if g.is_empty():
		toast("استلمت هدية اليوم. نراك غداً", "check")
		return
	rebuild()
	Snd.sfx("jackpot")
	burst(Vector2(640, 260), ["#ffc83a", "#ff5fa8", "#3aa0ff", "#35e06f"], 50)
	toast("ربحت %d %s" % [g[1], LOOK[g[0]][0]], "gift")
