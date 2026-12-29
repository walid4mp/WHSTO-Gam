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
	var a := panel(root, Rect2(30, 352, 594, 112), "#143a3cf0", "#5cffc0")
	label(a, Rect2(0, 2, 594, 32), "شاهد إعلاناً واربح (اختياري)", 21, "#ffd77a")
	for i in 2:
		var k: String = ["gold", "gem"][i]
		var on := Ads.can(k)
		btn(a, Rect2(304 - i * 288, 38, 274, 44), Ads.OFFERS[k][1], ["gold", "blue"][i] if on else "gray", _ad.bind(k), "play", 20)
		label(a, Rect2(304 - i * 288, 83, 274, 26), "بقي اليوم %d" % Ads.left(k) if on or Ads.left(k) == 0 else "لا يوجد إعلان جاهز الآن", 15, "#cdd6ff")
	if not Ads.changed.is_connected(_ads_changed): Ads.changed.connect(_ads_changed)
	var s := panel(root, Rect2(30, 472, 594, 88), "#2a1658f0", "#a77bff")
	label(s, Rect2(16, 2, 562, 82), "شحن الجواهر بمال حقيقي غير مفعّل بعد: يحتاج نشر اللعبة في Google Play. لن تطلب منك هذه النسخة أي دفع.", 17, "#ffffff", HORIZONTAL_ALIGNMENT_CENTER, true)

func _ads_changed() -> void:
	if is_inside_tree() and not Nav._busy: rebuild()

func _ad(k: String) -> void:
	if Ads.left(k) == 0:
		toast("وصلت إلى حد اليوم. عد غداً", "info")
	elif not Ads.can(k):
		toast("لا يوجد إعلان جاهز. تأكد من الإنترنت وحاول بعد قليل", "info")
	elif await Ads.watch(k):
		if not is_inside_tree(): return
		Snd.sfx("jackpot")
		burst(Vector2(330, 400))
		toast("ربحت %s" % Ads.OFFERS[k][1], "check")
	elif is_inside_tree(): toast("لم يكتمل الإعلان فلم تُحسب المكافأة", "info")

func _done(ok: bool, why: String) -> void:
	if not ok:
		toast(why, "triangle-alert")
		return
	Snd.sfx("gem")
	rebuild()
	toast("تم التحويل", "check")
