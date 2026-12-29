extends Screen
## Optional relationships with adult in-game characters. Off by default, consent on both sides, no rewards for saying yes.

const NICE := ["ضحكتك تجعل اليوم أجمل", "أحب روحك المرحة", "المغامرة معك مختلفة"]

func build() -> void:
	Snd.music("love")
	bg("romance")
	header("القلوب والمواعيد", false)
	if not Game.is_adult():
		_gate("lock", "هذا القسم للبالغين فقط (18+)", "الصداقة والمغامرات والألعاب كلها مفتوحة لك.", "العالم الاجتماعي", Nav.go.bind("place", {"id": "plaza"}))
		return
	if not Game.s.settings.romance:
		_gate("heart-handshake", "هل تريد تفعيل العلاقات الافتراضية؟", "اختياري تماماً، مع شخصيات بالغة داخل اللعبة. لا مكافآت مقابل القبول، ويمكنك إيقافه أو إنهاء أي علاقة في أي وقت.", "تفعيل", func(): Game.s.settings.romance = true; Game.save(); rebuild())
		return
	if Game.s.love.partner != "":
		_couple(Game.s.love.partner)
		return
	var pf: String = Game.s.love.pref
	if pf == "":
		var p := panel(root, Rect2(310, 150, 660, 280), "#5a1550ee", "#ffb3d6")
		label(p, Rect2(20, 30, 620, 50), "بمن تود التعرّف؟", 32)
		for i in 3:
			btn(p, Rect2(440 - i * 205, 120, 195, 76), ["شابات", "شباب", "الجميع"][i], "pink", func(): Game.s.love.pref = ["f", "m", "all"][i]; Game.save(); rebuild(), "", 26)
		label(p, Rect2(20, 212, 620, 40), "يمكنك تغيير هذا لاحقاً", 18, "#ffd0e6")
		return
	btn(root, Rect2(24, 14, 190, 44), "تغيير الاختيار", "navy", func(): Game.s.love.pref = ""; Game.save(); rebuild(), "", 17)
	var i := 0
	for id in Game.NPC:
		var n: Dictionary = Game.NPC[id]
		if Game.s.blocked.has(id) or (pf == "f" and not n.f) or (pf == "m" and n.f): continue
		var w := 238
		var p := panel(root, Rect2(1018 - i * 248, 76, w, 484), "#5a1550e6", "#ffb3d6")
		actor_at(p, Actor.make(id), Vector2(w / 2.0, 186), 1.2).anim = "heart" if Game.bond(id) >= 60 else "idle"
		label(p, Rect2(0, 194, w, 36), "%s، %d" % [n.name, n.age], 24)
		label(p, Rect2(8, 230, w - 16, 48), n.bio, 16, "#ffd0e6", HORIZONTAL_ALIGNMENT_CENTER, true)
		if Game.is_friend(id):
			bar(p, Rect2(24, 284, w - 48, 18), Game.bond(id) / 100.0, "#ff5fa8")
			btn(p, Rect2(16, 316, w - 32, 46), "كلمة لطيفة", "purple", _nice.bind(id), "smile", 18)
			btn(p, Rect2(16, 370, w - 32, 46), "هدية", "blue", Nav.go.bind("friends"), "gift", 18)
			btn(p, Rect2(16, 424, w - 32, 46), "طلب علاقة", "pink", _ask.bind(id), "heart", 18)
		else:
			label(p, Rect2(10, 300, w - 20, 60), "الصداقة أولاً", 20)
			btn(p, Rect2(16, 370, w - 32, 54), "إضافة صديق", "green", func(): Game.add_friend(id); Snd.sfx("heart"); rebuild(), "user-plus", 19)
		i += 1
	_maybe_asked()

func _gate(ic: String, t: String, d: String, b: String, cb: Callable) -> void:
	var p := panel(root, Rect2(290, 110, 700, 380), "#5a1550ee", "#ffb3d6")
	img_icon(p, Rect2(310, 24, 80, 80), ic, "#ffb3d6")
	label(p, Rect2(20, 116, 660, 50), t, 30)
	label(p, Rect2(50, 170, 600, 100), d, 21, "#ffe3f0", HORIZONTAL_ALIGNMENT_CENTER, true)
	btn(p, Rect2(355, 290, 290, 64), b, "pink", cb, "", 25)
	btn(p, Rect2(55, 290, 290, 64), "لا، شكراً", "navy", on_back, "", 25)

func _nice(id: String) -> void:
	var k: String = "nice_" + id
	if Game.s.love.asked.get(k, "") == Game.today():
		toast("قلت كلمة لطيفة اليوم. دع الأمور تأخذ وقتها", "smile"); return
	Game.s.love.asked[k] = Game.today()
	Game.add_bond(id, 8)
	Game.save(); Snd.sfx("heart"); rebuild()
	dialog(npc_name(id), "أنت: %s\n\n%s: شكراً، هذا لطيف منك!" % [NICE.pick_random(), npc_name(id)], [["جميل", "pink", Callable()]], id)

func _ask(id: String) -> void:
	if Game.s.love.asked.get(id, "") == Game.today():
		toast("سبق أن سألت اليوم. احترم الجواب وامنحه وقتاً", "info"); return
	dialog("طلب علاقة افتراضية", "سترسل طلباً إلى %s. القرار يعود إلى الطرف الآخر وقد يكون الجواب لا." % npc_name(id), [["إلغاء", "navy", Callable()], ["إرسال", "pink", func():
		Game.s.love.asked[id] = Game.today()
		Game.save()
		await get_tree().create_timer(0.9).timeout
		if not is_inside_tree(): return
		var f: bool = Game.NPC[id].f
		if Game.bond(id) >= 60:
			_start(id)
			dialog(npc_name(id), "نعم! أود ذلك. لنأخذ الأمور ببساطة ونستمتع معاً.", [["رائع", "pink", Callable()]], id)
		elif Game.bond(id) >= 35:
			dialog(npc_name(id), "%s بصداقتنا، لكني أحتاج وقتاً لأعرفك أكثر." % ("سعيدة" if f else "سعيد"), [["أتفهم ذلك", "blue", Callable()]], id)
		else:
			dialog(npc_name(id), "شكراً لصراحتك، لكني أفضّل أن نبقى صديقين.", [["أحترم قرارك", "blue", Callable()]], id)]], id)

func _maybe_asked() -> void:
	if Game.s.love.asked.get("_npc", "") == Game.today(): return
	for id in Game.s.friends:
		var n: Dictionary = Game.NPC[id]
		if Game.bond(id) >= 70 and (Game.s.love.pref == "all" or (Game.s.love.pref == "f") == n.f) and randf() < 0.4:
			Game.s.love.asked["_npc"] = Game.today()
			Game.save()
			dialog("طلب علاقة افتراضية", "%s: أستمتع بوقتي معك. هل تود أن نبدأ علاقة داخل اللعبة؟ أي جواب يناسبني وسنبقى صديقين." % n.name, [["أوافق", "blue", func(): _start(id)], ["لا، شكراً", "blue", func(): toast("%s: شكراً لصراحتك!" % n.name, "smile")]], id)
			return

func _start(id: String) -> void:
	Game.s.love.partner = id
	Game.s.love.since = int(Time.get_unix_time_from_system())
	Game.s.love.memories = ["بداية القصة"]
	Game.save()
	Snd.sfx("heart")
	rebuild()
	burst(Vector2(640, 220), ["#ff5fa8", "#ffd0e6", "#ff8ac0"], 40)

func _couple(id: String) -> void:
	btn(root, Rect2(24, 14, 200, 46), "إنهاء العلاقة", "navy", func(): dialog("إنهاء العلاقة", "هل تريد إنهاء العلاقة مع %s؟ ستبقيان صديقين ولن تخسر شيئاً." % npc_name(id), [["إلغاء", "navy", Callable()], ["إنهاء", "red", func(): Game.end_love(); rebuild(); toast("انتهت العلاقة باحترام", "heart-crack")]], id), "heart-crack", 18)
	icon_btn(root, Vector2(236, 13), "shield", "navy", Nav.go.bind("chat", {"id": id}), 48)
	if id == "sara" and Game.s.cls == "warrior":
		var fr := panel(root, Rect2(28, 150, 690, 316), "#ff9cc8", "#ffffff", 26)
		fr.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		img(fr, Rect2(0, 0, 690, 316), "bg/romance.jpg", true)
		img(fr, Rect2(-50, -36, 860, 357), "art/couple.png")
	else:
		var a := actor_at(root, Actor.player(), Vector2(260, 520), 2.6)
		var b := actor_at(root, Actor.make(id), Vector2(490, 520), 2.6)
		a.anim = "heart"; b.anim = "heart"; b.face = -1
	var p := panel(root, Rect2(740, 76, 510, 484), "#5a1550ec", "#ffb3d6")
	label(p, Rect2(0, 10, 510, 44), "%s و%s" % [Game.s.name, npc_name(id)], 30, "#ffd77a")
	var days := int((Time.get_unix_time_from_system() - Game.s.love.since) / 86400) + 1
	label(p, Rect2(0, 54, 510, 30), "اليوم %d معاً" % days, 20)
	bar(p, Rect2(60, 92, 390, 22), Game.bond(id) / 100.0, "#ff5fa8")
	label(p, Rect2(0, 122, 510, 32), "مكان الموعد", 21, "#ffd0e6")
	var pl := [["beach", "الشاطئ", "waves"], ["garden", "الحديقة", "trees"], ["restaurant", "المطعم", "utensils"]]
	for i in 3:
		btn(p, Rect2(340 - i * 162, 158, 156, 64), pl[i][1], "pink", Nav.go.bind("date", {"id": pl[i][0]}), pl[i][2], 20)
	label(p, Rect2(0, 236, 510, 32), "ذكرياتنا", 21, "#ffd0e6")
	var v := list(p, Rect2(20, 272, 470, 130), 6)
	var m: Array = Game.s.love.memories
	for i in range(m.size() - 1, -1, -1):
		rlabel(row(v, Vector2(470, 40), false, "#3a0d38"), Rect2(10, 0, 446, 40), m[i], 18)
	btn(p, Rect2(260, 414, 230, 56), "محادثة", "blue", Nav.go.bind("chat", {"id": id}), "message-circle", 21)
	btn(p, Rect2(20, 414, 230, 56), "ألبوم الصور", "purple", Nav.go.bind("profile"), "image", 21)
