extends Screen

func build() -> void:
	Snd.music("menu")
	Ads.start()
	bg("menu")
	var top := panel(root, Rect2(930, 12, 330, 70), "#0f1840e0")
	avatar(top, Vector2(260, 5), Game.s.cls, 60)
	rlabel(top, Rect2(70, 4, 180, 32), Game.s.name, 21)
	bar(top, Rect2(70, 40, 130, 16), Game.s.xp / float(Game.xp_need()), "#35c9ff")
	rlabel(top, Rect2(190, 34, 62, 28), "م %d" % Game.s.lvl, 17, "#ffd77a")
	var hit := Button.new(); hit.flat = true; hit.focus_mode = FOCUS_NONE
	add_to(hit, Rect2(0, 0, 330, 70), top)
	hit.pressed.connect(func(): Snd.sfx("click"); Nav.go("profile"))
	coin_box()
	icon_btn(root, Vector2(316, 11), "settings", "navy", Nav.go.bind("settings"), 48)
	img(root, Rect2(520, 4, 250, 130), "art/logo.png")
	var items := [["المهام والفعاليات", "calendar-days", "events", "purple"], ["الأصدقاء", "users", "friends", "blue"], ["الحقيبة", "backpack", "inventory", "green"], ["المتجر", "store", "store", "red"], ["الألعاب المصغرة", "gamepad-2", "minigames", "pink"]]
	for i in items.size():
		var it: Array = items[i]
		var b := btn(root, Rect2(1010, 102 + i * 88, 250, 72), it[0], it[3], Nav.go.bind(it[2]), it[1], 23)
		if it[2] == "friends" and not Game.s.requests.is_empty():
			badge_dot(b, Vector2(-8, -8), Game.s.requests.size())
	btn(root, Rect2(24, 464, 330, 88), "العب الآن", "gold", Nav.go.bind("world_map"), "map", 36)
	btn(root, Rect2(24, 366, 330, 86), "حرب الوحوش", "red", Nav.go.bind("world_map", {"tab": 1}), "swords", 34)
	btn(root, Rect2(192, 292, 162, 62), "لعب عشوائي", "purple", Nav.go.bind("random"), "", 21)
	btn(root, Rect2(24, 292, 162, 62), "مع الأصدقاء", "blue", Nav.go.bind("lobby"), "", 21)
	var quick := [["ferris-wheel", "الحظ", "wheel", "red"], ["list-checks", "المهام", "missions", "gold"], ["messages-square", "طلبات", "quests", "pink"], ["gift", "هدية", "gift", "green"], ["gem", "جواهر", "gems", "blue"], ["radio-tower", "صوت", "room", "purple"]]
	for i in quick.size():
		var q: Array = quick[i]
		var qb := icon_btn(root, Vector2(312 - i * 58, 64), q[0], q[3], Nav.go.bind(q[2]), 50)
		label(root, Rect2(306 - i * 58, 113, 62, 26), q[1], 15)
		if q[2] == "missions" and Game.ready_count() > 0: badge_dot(qb, Vector2(-6, -6), Game.ready_count())
		if q[2] == "gift" and Game.gift_ready(): badge_dot(qb, Vector2(-6, -6), 1)
		if q[2] == "quests" and Game.contracts_ready() > 0: badge_dot(qb, Vector2(-6, -6), Game.contracts_ready())
		if q[2] == "wheel" and Game.free_spin(): badge_dot(qb, Vector2(-6, -6), 1)
	btn(root, Rect2(24, 218, 330, 62), "العالم الاجتماعي", "green", Nav.go.bind("place", {"id": "plaza"}), "tent", 24)
	btn(root, Rect2(24, 144, 330, 62), "القلوب والمواعيد", "pink", Nav.go.bind("love"), "heart", 24)
	foot(img(root, Rect2(390, 142, 400, 460), "art/hero_full.png"))
	foot(img(root, Rect2(620, 190, 330, 410), "art/sara_full.png"))

func on_back() -> void:
	dialog("الخروج", "هل تريد إغلاق اللعبة؟ تقدّمك محفوظ.", [["البقاء", "green", Callable()], ["خروج", "red", func(): Game.save(); get_tree().quit()]])
