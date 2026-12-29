extends Screen

func build() -> void:
	bg("night", 0.1)
	header("الملف الشخصي")
	var c := panel(root, Rect2(930, 74, 320, 484))
	actor_at(c, Actor.player(true), Vector2(160, 236), 1.6).anim = "wave"
	label(c, Rect2(0, 248, 320, 40), Game.s.name, 28, "#ffd77a")
	label(c, Rect2(0, 286, 320, 30), "%s  •  المستوى %d" % [Game.CLASSES[Game.s.cls].name, Game.s.lvl], 19)
	bar(c, Rect2(40, 324, 240, 20), Game.s.xp / float(Game.xp_need()), "#35c9ff")
	btn(c, Rect2(30, 360, 260, 50), "تعديل الاسم", "blue", _rename, "user", 20)
	btn(c, Rect2(30, 420, 260, 50), "تغيير الشخصية", "purple", Nav.go.bind("character_select"), "refresh-cw", 20)
	var st := panel(root, Rect2(500, 74, 414, 236))
	label(st, Rect2(0, 6, 414, 34), "إحصائياتي", 22, "#ffd77a")
	var rows := [["وحوش مهزومة", Game.s.stats.kill], ["مراحل مكتملة", Game.stages_done()], ["أصدقاء", Game.s.friends.size()], ["أفضل كومبو", Game.s.score.get("combo", 0)], ["كعك أصاب الهدف", Game.s.stats.pie]]
	for i in rows.size():
		rlabel(st, Rect2(120, 42 + i * 37, 276, 34), rows[i][0], 19)
		label(st, Rect2(16, 42 + i * 37, 100, 34), str(int(rows[i][1])), 21, "#9fe8ff")
	var b := panel(root, Rect2(500, 324, 414, 234))
	label(b, Rect2(0, 6, 414, 34), "أفضل صديق", 22, "#ffd77a")
	if Game.s.best != "":
		actor_at(b, Actor.make(Game.s.best), Vector2(310, 200), 1.1).anim = "cheer"
		label(b, Rect2(20, 70, 210, 40), npc_name(Game.s.best), 27)
		bar(b, Rect2(30, 118, 190, 20), Game.bond(Game.s.best) / 100.0, "#ff5fa8")
		btn(b, Rect2(30, 156, 190, 52), "محادثة", "blue", Nav.go.bind("chat", {"id": Game.s.best}), "message-circle", 20)
	else:
		label(b, Rect2(20, 60, 374, 60), "لم تختر أفضل صديق بعد", 20, "#cdd6ff")
		btn(b, Rect2(97, 140, 220, 54), "اختيار", "gold", Nav.go.bind("friends"), "star", 22)
	var h := panel(root, Rect2(30, 74, 454, 390))
	label(h, Rect2(0, 6, 454, 34), "الإنجازات  %d / %d" % [Game.s.achv.size(), Game.ACHV.size()], 22, "#ffd77a")
	var i := 0
	for id in Game.ACHV:
		var got: bool = Game.s.achv.has(id)
		var x := 340 - (i % 4) * 108
		var y := 50 + (i / 4) * 168
		var q := tile(h, Rect2(x + 12, y, 76, 76), Game.ACHV[id][2], "gold" if got else "gray")
		label(h, Rect2(x - 4, y + 80, 108, 28), Game.ACHV[id][0], 15, "#ffffff" if got else "#8f9ac4")
		var l := label(h, Rect2(x - 2, y + 106, 104, 48), Game.ACHV[id][1], 13, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
		l.max_lines_visible = 2
		i += 1
	btn(root, Rect2(30, 480, 454, 72), "ألبوم الصور (%d)" % Game.photos().size(), "pink", _album.bind(0), "image", 26)

func _rename() -> void:
	var lay := dialog("تعديل الاسم", "", [["إلغاء", "navy", Callable()]])
	var p: Panel = lay.get_child(1)
	var e := field(p, Rect2(130, 90, 380, 54), "الاسم الجديد", 14)
	btn(p, Rect2(210, 160, 220, 56), "حفظ", "gold", func():
		var n := e.text.strip_edges()
		if n.length() < 2 or Game.check_message(n) != "":
			toast("اختر اسماً مناسباً من حرفين على الأقل", "triangle-alert")
			return
		Game.s.name = n
		Game.save()
		lay.queue_free()
		rebuild(), "check", 22)

func _album(i: int) -> void:
	var ph := Game.photos()
	if ph.is_empty():
		toast("التقط صوراً من المواعيد أو الأماكن الاجتماعية", "camera"); return
	i = posmod(i, ph.size())
	var im := Image.load_from_file(ph[i])
	var lay := dialog("", "", [["السابقة", "blue", _album.bind(i - 1)], ["حذف", "red", func(): DirAccess.remove_absolute(ph[i]); rebuild()], ["إغلاق", "navy", Callable()], ["التالية", "blue", _album.bind(i + 1)]])
	if im == null:
		return
	var t := TextureRect.new()
	t.texture = ImageTexture.create_from_image(im)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_to(t, Rect2(30, 16, 580, 210), lay.get_child(1))
