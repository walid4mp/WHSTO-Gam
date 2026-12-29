extends Screen
## Everything about gems: how to earn them, exchange, and an honest note about real top-up.

const WAYS := [["المهام الطويلة", "2 إلى 15 جوهرة لكل خطوة", "list-checks", "missions", {}], ["هزيمة الزعماء أول مرة", "10 جواهر", "skull", "world_map", {}], ["الصناديق في الطريق", "جوهرة من كل صندوق", "key", "world_map", {}], ["كل 5 موجات في الحرب", "3 جواهر", "swords", "world_map", {"tab": 1}], ["الإنجازات", "5 جواهر لكل إنجاز", "trophy", "profile", {}], ["عجلة الذهب", "حتى 8 جواهر", "ferris-wheel", "wheel", {}]]

func build() -> void:
	bg("night", 0.2)
	header("الجواهر والذهب")
	var l := panel(root, Rect2(640, 74, 610, 484))
	label(l, Rect2(0, 6, 610, 38), "كيف تربح الجواهر؟", 24, "#ffd77a")
	for i in WAYS.size():
		var w: Array = WAYS[i]
		var r := panel(l, Rect2(14, 50 + i * 71, 582, 64), "#1c2858f0", "#3b4f9c", 12)
		tile(r, Rect2(522, 6, 52, 52), w[2], "blue")
		rlabel(r, Rect2(140, 2, 372, 32), w[0], 20)
		rlabel(r, Rect2(140, 32, 372, 26), w[1], 16, "#7fe8ff")
		btn(r, Rect2(12, 10, 116, 44), "اذهب", "green", Nav.go.bind(w[3], w[4]), "", 18)
	var e := panel(root, Rect2(30, 74, 594, 270))
	label(e, Rect2(0, 6, 594, 38), "الصرف", 24, "#ffd77a")
	img(e, Rect2(20, 52, 90, 90), "props/p_gem.webp")
	rlabel(e, Rect2(250, 56, 324, 40), "10 جواهر مقابل 400 ذهب", 21)
	btn(e, Rect2(330, 100, 244, 50), "حوّل إلى ذهب", "gold", func(): _done(Game.swap_gems(), "تحتاج 10 جواهر"), "coins", 20)
	rlabel(e, Rect2(150, 160, 424, 40), "1000 ذهب مقابل 5 جواهر  (بقي اليوم %d)" % Game.swaps_left(), 21)
	btn(e, Rect2(330, 204, 244, 50), "حوّل إلى جواهر", "blue", func(): _done(Game.swap_coins(), "تحتاج 1000 ذهب، والحد مرتان في اليوم"), "gem", 20)
	img(e, Rect2(20, 150, 120, 104), "props/p_chest.webp")
	var s := panel(root, Rect2(30, 358, 594, 200), "#2a1658f0", "#a77bff")
	label(s, Rect2(0, 6, 594, 38), "شحن الجواهر", 24, "#ffd77a")
	label(s, Rect2(24, 44, 546, 90), "الشحن بمال حقيقي غير مفعّل بعد: يحتاج نشر اللعبة في متجر Google Play وربط الدفع الرسمي. لن تطلب منك هذه النسخة أي دفع.", 18, "#ffffff", HORIZONTAL_ALIGNMENT_CENTER, true)
	btn(s, Rect2(177, 138, 240, 50), "اربح مجاناً", "green", Nav.go.bind("missions"), "list-checks", 20)

func _done(ok: bool, why: String) -> void:
	if not ok:
		toast(why, "triangle-alert")
		return
	Snd.sfx("gem")
	rebuild()
	toast("تم التحويل", "check")
