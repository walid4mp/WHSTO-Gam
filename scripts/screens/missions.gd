extends Screen

var _tab := 0
var _pos := 0

func build() -> void:
	bg("castle", 0.4)
	header("المهام")
	tabs(["مهام طويلة", "الأسبوع", "مهام اليوم"], _tab, Rect2(570, 72, 680, 50), func(i): _tab = i; _pos = 0; rebuild())
	btn(root, Rect2(30, 72, 254, 50), "طلبات الأصدقاء", "pink", Nav.go.bind("quests"), "messages-square", 20)
	btn(root, Rect2(294, 72, 254, 50), "الهدية اليومية", "green", Nav.go.bind("gift"), "gift", 20)
	var g := grid(root, Rect2(30, 134, 1220, 430), 2, 10)
	if _tab == 0:
		var keys := Game.MISSIONS.keys()
		var rank := func(k): var m := Game.mission(k); return 0 if m.ready else 2 if m.done else 1
		keys.sort_custom(func(a, b): return rank.call(a) < rank.call(b) if rank.call(a) != rank.call(b) else Game.MISSIONS.keys().find(a) < Game.MISSIONS.keys().find(b))
		for k in keys:
			var m := Game.mission(k)
			var q: Array = Game.MISSIONS[k]
			_row(g, q[0] % m.goal, q[1], Game.mission_value(k), m.goal, m.coins, m.gems, m.ready, m.done, _claim.bind(k), "%d/%d" % [m.step, q[2].size()])
	elif _tab == 1:
		for k in Game.week():
			var q: Array = Game.WEEK[k]
			var v := int(Game.s.week.n.get(k, 0))
			var had: bool = Game.s.week.claimed.has(k)
			_row(g, q[0], "trophy", v, q[1], q[2], q[3], v >= q[1] and not had, had, _claim_week.bind(k), "")
	else:
		for k in Game.daily():
			var q: Array = Game.TASKS[k]
			var v := int(Game.s.tasks.get(k, 0))
			var had: bool = Game.s.claimed.has(k)
			_row(g, q[0], "calendar-days", v, q[1], q[2], 2, v >= q[1] and not had, had, _claim_day.bind(k), "")
	var sc: ScrollContainer = g.get_parent()
	await get_tree().process_frame
	if is_instance_valid(sc): sc.scroll_vertical = _pos

func _row(g: Control, t: String, icon: String, v: int, goal: int, c: int, j: int, ready: bool, done: bool, cb: Callable, step: String) -> void:
	var p := row(g, Vector2(605, 98), false, "#24602f" if ready else "#1c2858f0")
	tile(p, Rect2(523, 14, 70, 70), icon, "gray" if done else "gold" if ready else "purple")
	rlabel(p, Rect2(200, 4, 312, 38), t, 21, "#ffffff" if not done else "#9fb0dc")
	bar(p, Rect2(264, 50, 248, 18), minf(1, v / float(goal)), "#35e06f" if ready or done else "#35c9ff")
	label(p, Rect2(264, 70, 248, 24), "%d / %d" % [mini(v, goal), goal], 15, "#cdd6ff")
	if step != "": label(p, Rect2(200, 46, 58, 26), step, 15, "#ffd77a")
	var b := btn(p, Rect2(12, 46, 180, 44), "تم الاستلام" if done else "استلم" if ready else "لم تكتمل", "gold" if ready else "gray" if done else "navy", cb, "check" if done else "", 18)
	b.mouse_filter = MOUSE_FILTER_PASS
	coin(p, Vector2(176, 24), 10)
	rlabel(p, Rect2(96, 6, 66, 34), str(c), 18, "#ffd77a")
	img(p, Rect2(66, 12, 24, 24), "props/p_gem.webp")
	rlabel(p, Rect2(16, 6, 46, 34), str(j), 18, "#7fe8ff")

func _save_pos() -> void:
	for c in root.get_children():
		if c is ScrollContainer: _pos = c.scroll_vertical

func _claim(k: String) -> void:
	_save_pos()
	if Game.claim_mission(k): _yes()
	elif Game.mission(k).done: toast("أكملت كل خطوات هذه المهمة", "check")
	else: toast("واصل اللعب لتكمل المهمة", "info")

func _claim_week(k: String) -> void:
	if Game.claim_week(k): _yes()
	else: toast("استلمت المكافأة" if Game.s.week.claimed.has(k) else "أكمل المهمة قبل يوم الاثنين", "info")

func _claim_day(k: String) -> void:
	_save_pos()
	if Game.claim_day(k): _yes()
	else: toast("استلمت المكافأة" if Game.s.claimed.has(k) else "أكمل المهمة أولاً", "info")

func _yes() -> void:
	Snd.sfx("gem")
	rebuild()
	burst(Vector2(640, 260))
