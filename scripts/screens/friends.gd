extends Screen

var _tab := 0

func build() -> void:
	bg("castle", 0.45)
	header("الأصدقاء")
	tabs(["أصدقائي", "الطلبات (%d)" % Game.s.requests.size(), "تعرّف على شخصيات"], _tab, Rect2(640, 76, 610, 48), func(i): _tab = i; rebuild())
	btn(root, Rect2(40, 76, 250, 48), "محادثة المجموعة", "purple", Nav.go.bind("chat", {"id": "group"}), "messages-square", 20)
	var p := panel(root, Rect2(30, 134, 1220, 424))
	var v := list(p, Rect2(14, 12, 1192, 400))
	var n := 0
	match _tab:
		0:
			var ids: Array = Game.s.friends.keys()
			ids.sort_custom(func(a, b): return Game.s.best == a or (Game.s.best != b and Game.bond(a) > Game.bond(b)))
			for id in ids:
				_friend(v, id)
				n += 1
			if n == 0:
				_empty(p, "لا أصدقاء بعد. افتح تبويب الطلبات أو تعرّف على شخصيات جديدة.")
		1:
			for id in Game.s.requests:
				var r := row(v, Vector2(1192, 84))
				avatar(r, Vector2(1110, 8), id, 68)
				rlabel(r, Rect2(640, 8, 456, 34), npc_name(id), 23)
				rlabel(r, Rect2(640, 42, 456, 32), Game.NPC[id].bio, 17, "#cdd6ff")
				btn(r, Rect2(160, 16, 130, 52), "قبول", "green", func(): Game.add_friend(id); Snd.sfx("heart"); rebuild(); toast("أصبحت أنت و%s صديقين" % npc_name(id), "users"), "check", 20)
				btn(r, Rect2(16, 16, 130, 52), "رفض", "gray", func(): Game.s.requests.erase(id); Game.save(); rebuild(), "x", 20)
				n += 1
			if n == 0:
				_empty(p, "لا طلبات جديدة." if Game.s.settings.requests else "استقبال الطلبات متوقف من الإعدادات.")
		2:
			for id in Game.NPC:
				if Game.is_friend(id) or Game.s.blocked.has(id) or Game.s.requests.has(id):
					continue
				var r := row(v, Vector2(1192, 84))
				avatar(r, Vector2(1110, 8), id, 68)
				rlabel(r, Rect2(640, 8, 456, 34), npc_name(id), 23)
				rlabel(r, Rect2(640, 42, 456, 32), Game.NPC[id].bio, 17, "#cdd6ff")
				btn(r, Rect2(16, 16, 230, 52), "إضافة صديق", "blue", func(): Game.add_friend(id); Snd.sfx("heart"); rebuild(); toast("%s: يسعدني ذلك!" % npc_name(id), "smile"), "user-plus", 20)
				n += 1
			if n == 0:
				_empty(p, "تعرّفت على كل الشخصيات المتاحة.")

func _empty(p: Node, t: String) -> void:
	label(p, Rect2(60, 150, 1100, 80), t, 23, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)

func _friend(v: Node, id: String) -> void:
	var best: bool = Game.s.best == id
	var r := row(v, Vector2(1192, 84), best)
	avatar(r, Vector2(1110, 8), id, 68)
	rlabel(r, Rect2(850, 6, 246, 34), npc_name(id) + ("  (أفضل صديق)" if best else ""), 21, "#ffe9a8" if best else "#ffffff")
	bar(r, Rect2(870, 48, 226, 18), Game.bond(id) / 100.0, "#ff5fa8")
	btn(r, Rect2(690, 16, 150, 52), "محادثة", "blue", Nav.go.bind("chat", {"id": id}), "message-circle", 19)
	btn(r, Rect2(530, 16, 150, 52), "هدية", "pink", _gift.bind(id), "gift", 19)
	btn(r, Rect2(330, 16, 190, 52), "أفضل صديق", "gold" if not best else "gray", func(): Game.s.best = "" if best else id; Game.save(); rebuild(), "star", 19)
	btn(r, Rect2(172, 16, 148, 52), "دعوة", "green", func():
		if not Game.s.party.has(id) and Game.s.party.size() < 2:
			Game.s.party.append(id); Game.save()
		Nav.go("lobby"), "users", 19)
	icon_btn(r, Vector2(96, 16), "shield", "navy", _safety.bind(id), 52)
	icon_btn(r, Vector2(26, 16), "trash-2", "red", func(): dialog("إزالة صديق", "إزالة %s من أصدقائك؟" % npc_name(id), [["إلغاء", "navy", Callable()], ["إزالة", "red", func(): Game.remove_friend(id); rebuild()]]), 52)

func _safety(id: String) -> void:
	var m: bool = Game.s.muted.has(id)
	dialog("الأمان", "ماذا تريد أن تفعل مع %s؟" % npc_name(id), [
		["إلغاء الكتم" if m else "كتم", "blue", func():
			if m: Game.s.muted.erase(id)
			else: Game.s.muted.append(id)
			Game.save(); toast("تم", "check")],
		["حظر", "red", func(): Game.block(id); rebuild(); toast("تم الحظر. يمكنك التراجع من الإعدادات", "ban")],
		["إبلاغ", "purple", func(): Game.s.reports.append({"id": id, "day": Game.today()}); Game.save(); toast("سُجّل البلاغ على جهازك", "flag")],
		["رجوع", "navy", Callable()]], id)

func _gift(id: String) -> void:
	var acts := []
	for g in ["flower", "cake", "headset"]:
		if Game.count(g) > 0:
			acts.append([Game.ITEMS[g].name, "pink", func():
				Game.use_item(g)
				var fav: bool = Game.NPC[id].like == g
				Game.add_bond(id, 14 if fav else 8)
				Game.save(); Snd.sfx("heart"); rebuild()
				toast("%s: %s" % [npc_name(id), "هذه هديتي المفضلة!" if fav else "شكراً لك!"], "gift")])
	if acts.is_empty():
		dialog("هدية", "لا توجد هدايا في حقيبتك.", [["رجوع", "navy", Callable()], ["المتجر", "gold", func(): Nav.go("store", {"tab": 1})]], id)
	else:
		acts.append(["رجوع", "navy", Callable()])
		dialog("هدية", "اختر هدية. الهدايا تعبير لطيف ولا تُلزم أحداً بشيء.", acts, id)
