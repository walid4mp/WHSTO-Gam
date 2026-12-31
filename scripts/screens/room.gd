extends Screen
## Play and talk with real people: over the internet with a private code, or on the same Wi-Fi.

var x := 420.0
var me: Actor
var pad: Pad
var who := {}            # id -> Actor
var gy := 500.0
var ui: Control
var mic_b: Button
var _emo_t := 0.0
var _send := 0.0
var _ip: LineEdit
var _tab := 0             # 0 internet, 1 Wi-Fi
var _wait := {}          # the dance this player asked for: {id, kind}
var _duo := {}           # running dance: {id, kind, t, c}

func _ready() -> void:
	Net.changed.connect(_sync)
	Net.left.connect(_left)
	Net.asked.connect(_asked)
	Net.answered.connect(_answered)
	super()

func _exit_tree() -> void:
	Net.search(false)
	Net.leave()
	Mic.stop()

func build() -> void:
	me = null
	who.clear()
	mic_b = null
	Snd.music("party")
	if not Net.active: _menu()
	else: _room()

func _menu() -> void:
	bg("night", 0.2)
	header("العب مع أصدقائك", false)
	for i in 2: btn(root, Rect2(20 + i * 200, 10, 190, 50), ["عبر الإنترنت", "واي فاي قريب"][i], "gold" if i == _tab else "navy", func(): _tab = i; rebuild(), ["globe", "wifi"][i], 19)
	Net.search(_tab == 1)
	if _tab == 0:
		_menu_online()
		return
	var a := panel(root, Rect2(650, 76, 600, 484))
	label(a, Rect2(0, 8, 600, 40), "العب وتكلم مع من حولك", 26, "#ffd77a")
	label(a, Rect2(24, 50, 552, 120), "اتصلوا كلكم بنفس شبكة الواي فاي (أو نقطة اتصال أحدكم)، ثم ينشئ واحد غرفة ويدخلها الباقون. ستسمعون بعضكم مباشرة بالمايك.", 19, "#ffffff", HORIZONTAL_ALIGNMENT_CENTER, true)
	btn(a, Rect2(100, 180, 400, 82), "إنشاء غرفة", "gold", _host, "radio-tower", 30)
	label(a, Rect2(24, 276, 552, 34), "أو اكتب عنوان الغرفة الظاهر عند صديقك", 18, "#cdd6ff")
	_ip = field(a, Rect2(230, 316, 330, 56), "192.168.1.5", 15)
	btn(a, Rect2(40, 316, 176, 56), "دخول", "green", func(): _join(_ip.text.strip_edges()), "", 22)
	label(a, Rect2(24, 390, 552, 84), "يظهر لهم اسمك المستعار وشكلك وصوتك فقط. لا يُسجَّل الصوت ولا يمر بأي خادم. ادخل غرف من تعرفهم.", 16, "#ffe9a8", HORIZONTAL_ALIGNMENT_CENTER, true)
	var l := panel(root, Rect2(30, 76, 600, 484))
	label(l, Rect2(0, 8, 600, 40), "غرف قريبة", 26, "#ffd77a")
	var v := list(l, Rect2(20, 60, 560, 400))
	for ip in Net.rooms:
		var r := row(v, Vector2(560, 74))
		tile(r, Rect2(494, 10, 54, 54), "wifi", "blue")
		rlabel(r, Rect2(190, 4, 292, 40), "غرفة " + Net.rooms[ip].name, 22)
		rlabel(r, Rect2(190, 40, 292, 28), "%d من %d" % [Net.rooms[ip].count, Net.MAX], 16, "#cdd6ff")
		btn(r, Rect2(14, 14, 160, 46), "دخول", "green", _join.bind(ip), "", 20)
	if Net.rooms.is_empty(): label(l, Rect2(20, 180, 560, 90), "يجري البحث عن غرف...\nستظهر هنا وحدها", 20, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)

func _menu_online() -> void:
	var a := panel(root, Rect2(650, 76, 600, 484))
	label(a, Rect2(0, 10, 600, 40), "غرفة خاصة لأصدقائك", 26, "#ffd77a")
	label(a, Rect2(24, 54, 552, 96), "أنشئ غرفة وأرسل رمزها لأصدقائك، من أي مكان في العالم. لا يدخلها إلا من لديه الرمز.", 20, "#ffffff", HORIZONTAL_ALIGNMENT_CENTER, true)
	btn(a, Rect2(100, 160, 400, 84), "إنشاء غرفة", "gold", _online.bind(false), "radio-tower", 30)
	label(a, Rect2(24, 266, 552, 34), "أو اكتب رمز غرفة صديقك", 20, "#cdd6ff")
	_ip = field(a, Rect2(230, 306, 330, 62), "مثال: K7MTAX", 6)
	btn(a, Rect2(40, 306, 176, 62), "دخول", "green", _online.bind(true), "", 24)
	label(a, Rect2(24, 384, 552, 90), "أول دخول قد يحتاج دقيقة حتى يستيقظ الخادم.", 17, "#ffe9a8", HORIZONTAL_ALIGNMENT_CENTER, true)
	var l := panel(root, Rect2(30, 76, 600, 484))
	label(l, Rect2(0, 10, 600, 40), "سلامتك أولاً", 26, "#ffd77a")
	var t := [["shield", "ادخل غرف من تعرفهم فقط، ولا تشارك اسمك الحقيقي أو رقمك أو عنوانك."], ["mic", "الصوت المباشر للبالغين (18+) فقط، ولا يُسجَّل." if Game.is_adult() else "الصوت عبر الإنترنت للبالغين (18+) فقط. يمكنك اللعب بالحركات والرقصات."], ["triangle-alert", "زر العلم بجانب أي لاعب يبلّغ عنه ويخفيه فوراً."], ["eye", "يرى من في الغرفة اسمك المستعار وشكل شخصيتك فقط."]]
	for i in t.size():
		tile(l, Rect2(526, 66 + i * 90, 54, 54), t[i][0], ["blue", "green", "red", "purple"][i])
		rlabel(l, Rect2(20, 58 + i * 90, 492, 72), t[i][1], 18, "#ffffff", true)
	btn(l, Rect2(170, 424, 260, 48), "سياسة الخصوصية", "navy", func(): OS.shell_open(Net.SITE + "/privacy"), "", 18)

func _online(join: bool) -> void:
	if not Net.can_online():
		toast("غرف الإنترنت لمن سجّل سنة ميلاده وعمره %d سنة أو أكثر" % Net.MIN_AGE, "shield")
		return
	var c := _ip.text.strip_edges().to_upper()
	if join and c.length() != 6:
		toast("الرمز 6 حروف وأرقام إنجليزية", "triangle-alert")
		return
	Net.go_online(c if join else "")
	rebuild()

func _host() -> void:
	Net.search(false)
	if Net.address() == "": toast("لا توجد شبكة واي فاي. ستعمل الغرفة بعد الاتصال", "wifi")
	if Net.host(): rebuild()
	else: toast("تعذر إنشاء الغرفة", "triangle-alert")

func _join(ip: String) -> void:
	if not ip.is_valid_ip_address():
		toast("اكتب العنوان كما يظهر عند صديقك", "triangle-alert")
		return
	Net.search(false)
	if Net.join(ip): rebuild()
	else: toast("تعذر الاتصال", "triangle-alert")

func _room() -> void:
	bg("party")
	me = actor_at(root, Actor.player(), Vector2(x, gy + 12), 1.25)
	ui = Control.new(); ui.mouse_filter = MOUSE_FILTER_IGNORE
	root.add_child(ui)
	pad = Pad.new()
	pad.stick_at = Vector2(120, 470)
	root.add_child(pad)
	mic_b = icon_btn(root, Vector2(1160, 400), "mic", "navy", _mic, 78)
	var em := [["wave", "hand"], ["laugh", "smile"], ["dance", "music"], ["cheer", "party-popper"], ["thumb", "check"]]
	for i in em.size(): icon_btn(root, Vector2(1196 - i * 64, 496), em[i][1], ["purple", "pink", "blue", "gold", "green"][i], _emote.bind(em[i][0]), 56)
	btn(root, Rect2(720, 498, 150, 52), "رقصاتي", "purple", _dances, "party-popper", 19)
	_sync()

func _sync() -> void:
	if not Net.active:
		if not is_instance_valid(_ip) or not _ip.has_focus(): rebuild()
		return
	if me == null: return
	for id in who.keys():
		if not Net.players.has(id):
			who[id].queue_free()
			who.erase(id)
			if _duo.get("id", 0) == id: _duo = {}
	for id in Net.players:
		if who.has(id): continue
		var p: Dictionary = Net.players[id]
		var a := Actor.make(p.cls)
		a.dress(p.outfit, p.hat)
		who[id] = actor_at(root, a, Vector2(p.x, gy), 1.25)
		root.move_child(a, me.get_index())
		Snd.sfx("chat")
	for c in ui.get_children(): c.queue_free()
	var t := panel(ui, Rect2(440, 10, 400, 48), "#4a1fa0", "#a77bff")
	label(t, Rect2(0, 0, 400, 46), "الغرفة: %d من %d" % [Net.players.size() + 1, Net.MAX], 24)
	btn(ui, Rect2(1090, 12, 170, 50), "مغادرة", "red", on_back, "log-out", 20)
	if Net.online and Net.code != "":
		label(ui, Rect2(1000, 66, 260, 36), "رمز الغرفة: %s" % Net.code, 22, "#ffe9a8")
		btn(ui, Rect2(1090, 106, 170, 44), "نسخ الرمز", "blue", func(): DisplayServer.clipboard_set(Net.code); toast("نُسخ الرمز. أرسله لصديقك", "check"), "", 18)
	elif Net.online: label(ui, Rect2(340, 190, 600, 90), "يجري الاتصال...\nقد يحتاج الخادم دقيقة ليستيقظ", 26, "#ffd77a")
	elif Net.hosting: label(ui, Rect2(860, 64, 400, 34), "عنوان الغرفة: %s" % (Net.address() if Net.address() != "" else "اتصل بالواي فاي"), 19, "#ffe9a8")
	elif not Net.connected(): label(ui, Rect2(440, 200, 400, 60), "يجري الاتصال...", 28, "#ffd77a")
	var i := 0
	for id in Net.players:
		var p: Dictionary = Net.players[id]
		var r := panel(ui, Rect2(16, 12 + i * 64, 372, 58), "#0f1840e0", "#4a63c8", 14)
		avatar(r, Vector2(312, 4), p.cls, 50)
		rlabel(r, Rect2(206, 0, 100, 56), p.name, 17)
		btn(r, Rect2(112, 8, 90, 42), "رقصة", "pink", _pick_duo.bind(id), "", 17)
		icon_btn(r, Vector2(8, 6), "flag", "navy", _report.bind(id), 46)
		icon_btn(r, Vector2(60, 6), "volume-x" if p.muted else "volume-2", "red" if p.muted else "green", func(): p.muted = not p.muted; _sync(), 46)
		i += 1

func _report(id: int) -> void:
	if not Net.players.has(id): return
	var out := func(why: String): Net.report(id, why); toast("أُخفي اللاعب وأُرسل البلاغ" if Net.online else "أُخفي اللاعب", "shield")
	pick("ما مشكلة %s؟" % Net.players[id].name, [["إساءة أو شتم", "triangle-alert", "red", out.bind("abuse")], ["كلام غير لائق", "x", "pink", out.bind("indecent")], ["طلب معلومات شخصية", "eye", "blue", out.bind("personal")], ["لا أريد رؤيته", "volume-x", "navy", out.bind("block")]])

func _mic() -> void:
	if Net.online and not Game.is_adult():
		toast("الصوت عبر الإنترنت للبالغين (18+) فقط", "shield")
		return
	if Mic.streaming:
		Mic.stop()
		toast("المايك مغلق", "mic-off")
	elif Mic.ask():
		Mic.start()
		Mic.streaming = true
		toast("المايك مفتوح: الجميع في الغرفة يسمعك", "mic")
	else:
		toast("اسمح باستخدام المايك ثم اضغط الزر مجدداً", "mic")
	_btn_style(mic_b, "green" if Mic.streaming else "navy", 39)

func _emote(k: String) -> void:
	_duo = {}
	me.anim = k
	_emo_t = 3.0
	Game.s.stats.emotes += 1
	Game.task("emote")

func _dances() -> void:
	pick("رقصاتي", Game.owned("dance").map(func(d): return [Game.ITEMS[d].name, Game.ITEMS[d].icon, Game.ITEMS[d].col, _emote.bind(d)]), ["المتجر", Nav.go.bind("store", {"tab": 3})])

func _pick_duo(id: int) -> void:
	pick("ارقص مع %s" % Net.players[id].name, Game.owned("duo").map(func(d): return [Game.ITEMS[d].name, Game.ITEMS[d].icon, Game.ITEMS[d].col, func():
		_wait = {"id": id, "kind": d}
		Net.ask(id, d)
		toast("أُرسلت الدعوة", "send")]))

func _asked(id: int, kind: String) -> void:
	if me == null or not Net.players.has(id): return
	Snd.sfx("chat")
	dialog("دعوة رقص", "%s يدعوك إلى: %s" % [Net.players[id].name, Game.ITEMS[kind].name], [["لا، شكراً", "navy", Net.answer.bind(id, kind, false)], ["هيا!", "green", func(): Net.answer(id, kind, true); _begin(id, kind, false)]])

func _answered(id: int, kind: String, yes: bool) -> void:
	if _wait.get("id", 0) != id or _wait.get("kind", "") != kind: return
	_wait = {}
	if yes: _begin(id, kind, true)
	else: toast("اعتذر عن الرقصة هذه المرة", "info")

func _begin(id: int, kind: String, first: bool) -> void:
	if not who.has(id): return
	_duo = {"id": id, "kind": kind, "t": 0.0, "first": first, "c": Vector2(clampf((x + who[id].position.x) / 2, 200, 1080), gy + 6)}
	Snd.sfx("win", 1.3)

func _process(d: float) -> void:
	super(d)
	if me == null: return
	x = clampf(x + pad.dir * 280 * d, 60, 1220)
	_emo_t -= d
	if pad.dir != 0:
		_duo = {}
		me.anim = "run"
		me.face = 1 if pad.dir > 0 else -1
		_emo_t = 0
	elif _emo_t <= 0: me.anim = "idle"
	me.position = Vector2(x, gy + 12)
	me.talk = Mic.level if Mic.streaming else 0.0
	for id in who:
		var p: Dictionary = Net.players.get(id, {})
		if p.is_empty(): continue
		var a: Actor = who[id]
		a.position = a.position.lerp(Vector2(p.x, gy), minf(1, d * 10))
		a.face = p.face
		a.anim = p.anim
		a.talk = p.level
	if not _duo.is_empty() and who.has(_duo.id):
		_duo.t += d
		var o: Actor = who[_duo.id]
		Duo.pose(me if _duo.first else o, o if _duo.first else me, _duo.kind, _duo.c, 1.25, _duo.t)
		x = me.position.x
		if _duo.t > 9: _duo = {}
	_send -= d
	if _send <= 0:
		_send = 0.08
		Net.send_state(x, me.face, me.anim)

func _left(why: String) -> void:
	rebuild()
	toast(why, "info")

func on_back() -> void:
	if Net.active:
		Mic.stop()
		Net.leave()
		rebuild()
	else: super()
