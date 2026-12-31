extends Screen

var _tab := 0

func build() -> void:
	bg("castle", 0.5)
	header("الإعدادات والخصوصية", false)
	var names := [["الصوت", "volume-2"], ["الأداء", "zap"], ["الخصوصية", "eye"], ["الأمان", "shield"], ["الحساب", "user"], ["حول اللعبة", "info"]]
	for i in names.size():
		btn(root, Rect2(970, 80 + i * 80, 280, 66), names[i][0], "gold" if i == _tab else "navy", func(): _tab = i; rebuild(), names[i][1], 22)
	var p := panel(root, Rect2(30, 80, 920, 470))
	var st: Dictionary = Game.s.settings
	match _tab:
		0:
			_slider(p, 40, "الموسيقى", st.music, func(v): st.music = v; Snd.apply_volume())
			_slider(p, 140, "المؤثرات", st.sfx, func(v): st.sfx = v)
			_opt(p, 250, "الاهتزاز", "يهتز الهاتف عند الضربات", st.vibe, func(v): st.vibe = v)
		1:
			rlabel(p, Rect2(300, 40, 590, 36), "سلاسة الصورة", 24)
			rlabel(p, Rect2(200, 76, 690, 30), "30 إطاراً توفر البطارية، و60 أكثر سلاسة", 17, "#cdd6ff")
			for i in 2:
				var f: int = [60, 30][i]
				btn(p, Rect2(640 - i * 230, 130, 210, 66), "%d إطاراً" % f, "gold" if int(st.fps) == f else "navy", func(): st.fps = f; Game.apply_settings(); Game.save(); rebuild(), "", 23)
			_opt(p, 240, "شخصيات خفيفة", "تقلل دقة الشخصيات وتبسّطها للهواتف الضعيفة", st.get("low3d", false), func(v): st.low3d = v)
		2:
			_opt(p, 24, "استقبال طلبات الصداقة", "السماح للشخصيات بإرسال طلبات", st.requests, func(v): st.requests = v; if not v: Game.s.requests.clear())
			if Game.is_adult():
				_opt(p, 128, "نظام القلوب والمواعيد", "متوقف حتى تفعّله بنفسك. للبالغين فقط", st.romance, func(v): st.romance = v; if not v and Game.s.love.partner != "": Game.end_love())
			else:
				rlabel(p, Rect2(200, 134, 690, 34), "نظام القلوب والمواعيد", 23, "#8f9ac4")
				rlabel(p, Rect2(200, 168, 690, 30), "غير متاح: يحتاج حساباً لعمر 18 سنة أو أكثر", 17, "#cdd6ff")
				img_icon(p, Rect2(60, 140, 48, 48), "lock", "#8f9ac4")
			if Ads.offered(): rlabel(p, Rect2(200, 336, 690, 38), "الإعلانات", 23)
			if Ads.offered(): rlabel(p, Rect2(200, 374, 690, 80), "تعرضها Google، وقد تجمع معرّف الإعلانات وبيانات عن الجهاز. لا نرسل لها اسمك أو رسائلك أو صوتك." + ("" if Game.is_adult() else " حسابك يحصل على إعلانات مناسبة للعمر وغير مخصصة."), 17, "#cdd6ff", true)
			if Ads.privacy_needed(): btn(p, Rect2(24, 350, 160, 56), "خيارات الإعلانات", "blue", Ads.privacy, "", 17)
			_opt(p, 232, "تصفية الرسائل", "تمنع الإساءة وأرقام الهواتف والروابط", st.filter, func(v): st.filter = v)
		3:
			label(p, Rect2(480, 12, 420, 36), "قائمة الحظر", 23, "#ffd77a")
			var v := list(p, Rect2(484, 56, 412, 396))
			for id in Game.s.blocked:
				var r := row(v, Vector2(412, 64))
				avatar(r, Vector2(350, 6), id, 52)
				rlabel(r, Rect2(170, 0, 170, 64), npc_name(id), 21)
				btn(r, Rect2(10, 10, 150, 44), "إلغاء الحظر", "green", func(): Game.s.blocked.erase(id); Game.save(); rebuild(), "", 17)
			if Game.s.blocked.is_empty(): label(p, Rect2(484, 90, 412, 50), "لا أحد محظور", 19, "#cdd6ff")
			label(p, Rect2(20, 12, 440, 36), "سجل البلاغات", 23, "#ffd77a")
			var w := list(p, Rect2(24, 56, 432, 396))
			for x in Game.s.reports:
				var r := row(w, Vector2(432, 50))
				rlabel(r, Rect2(200, 0, 216, 50), "بلاغ عن " + npc_name(x.id), 18)
				label(r, Rect2(10, 0, 180, 50), x.day, 16, "#cdd6ff")
			if Game.s.reports.is_empty(): label(p, Rect2(24, 90, 432, 50), "لا بلاغات", 19, "#cdd6ff")
		4:
			rlabel(p, Rect2(200, 30, 690, 40), "الاسم: %s" % Game.s.name, 24)
			rlabel(p, Rect2(60, 74, 830, 60), "تقدمك وصورك ورسائلك محفوظة على هذا الهاتف فقط. في الغرف يصل اسمك المستعار وشكلك وصوتك إلى من في الغرفة فقط، ولا يُسجَّل.", 18, "#cdd6ff", true)
			btn(p, Rect2(580, 160, 310, 62), "حفظ الآن", "green", func(): Game.save(); toast("تم الحفظ", "check"), "check", 22)
			btn(p, Rect2(580, 320, 310, 62), "حذف التسجيلات الصوتية", "navy", func(): Mic.wipe(); toast("حُذفت كل التسجيلات", "check"), "mic-off", 20)
			btn(p, Rect2(580, 240, 310, 62), "حذف كل بياناتي", "red", func(): dialog("حذف البيانات", "سيُحذف تقدمك وصورك وتسجيلاتك نهائياً ولا يمكن التراجع.", [["إلغاء", "green", Callable()], ["حذف نهائي", "red", func(): Game.wipe(); Nav._stack.clear(); Nav.go("splash", {}, false)]]), "trash-2", 22)
		5:
			img(p, Rect2(300, 10, 320, 180), "art/logo.png")
			var y := 16.0
			for x in [["سياسة الخصوصية", "privacy/", "blue"], ["الشروط والأحكام", "terms/", "blue"], ["حذف الحساب", "delete-account/", "red"]]:
				btn(p, Rect2(20, y, 220, 50), x[0], x[2], func(): OS.shell_open(Net.WEB + x[1]), "", 18)
				y += 60
			label(p, Rect2(40, 200, 840, 40), "WHSTO Adventure  %s" % ProjectSettings.get_setting("application/config/version"), 24)
			label(p, Rect2(40, 250, 840, 150), "تعمل دون إنترنت، وتحتاجه فقط غرف الأصدقاء البعيدين والإعلانات." + (" الإعلانات في هذه النسخة تجريبية من Google ولا تحقق أي دخل." if Ads.test and Ads.offered() else "") + " الشخصيات خارج الغرف شخصيات داخل اللعبة وعمرها فوق 20 سنة.\nالخط: Baloo Bhaijaan 2 (OFL). الأيقونات: Lucide (ISC). المحرك: Godot (MIT). أجسام الشخصيات: MakeHuman (CC0). الإعلانات: Google Mobile Ads.", 18, "#dbe6ff", HORIZONTAL_ALIGNMENT_CENTER, true)

func _opt(p: Node, y: float, t: String, d: String, on: bool, cb: Callable) -> void:
	rlabel(p, Rect2(200, y, 690, 38), t, 23)
	rlabel(p, Rect2(200, y + 38, 690, 30), d, 17, "#cdd6ff")
	toggle(p, Vector2(40, y + 14), on, func(v): cb.call(v); Game.save(); rebuild())

func _slider(p: Node, y: float, t: String, v: float, cb: Callable) -> void:
	rlabel(p, Rect2(660, y, 230, 50), t, 24)
	var n := label(p, Rect2(20, y, 80, 50), "%d%%" % int(v * 100), 20, "#ffd77a")
	var s := HSlider.new()
	s.max_value = 1.0
	s.step = 0.05
	s.value = v
	s.focus_mode = FOCUS_NONE
	for k in ["slider", "grabber_area", "grabber_area_highlight"]:
		var b := box("#0a1030" if k == "slider" else "#ffc02e", "#5870cf" if k == "slider" else "", 9, 2, 0)
		b.content_margin_top = 9; b.content_margin_bottom = 9
		s.add_theme_stylebox_override(k, b)
	add_to(s, Rect2(110, y, 540, 50), p)
	s.value_changed.connect(func(x): cb.call(x); n.text = "%d%%" % int(x * 100))
	s.drag_ended.connect(func(_c): Game.save(); Snd.sfx("coin"))
