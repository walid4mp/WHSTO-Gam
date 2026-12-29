extends Screen
## Text chat with in-game characters. Replies are written lines chosen on the device.

const RE := {
	"hi": [["مرحبا", "سلام", "هلا", "اهلا", "أهلا", "hi", "hello"], ["أهلاً! كيف يومك؟", "هلا والله!", "مرحباً، كنت أفكر أين نذهب اليوم"]],
	"play": [["نلعب", "سباق", "لعب", "مغامر", "قتال", "تحدي"], ["هيا! لكن سأفوز أنا", "جاهز، لا تبكِ إذا خسرت", "قابلني في قاعة الألعاب"]],
	"joke": [["نكت", "اضحك", "أضحك", "ههه", "مزح"], ["مرة وحش جيلاتين دخل المدرسة... طلع أول الصف لأنه مرن!", "لماذا لا يلعب الزعيم الغميضة؟ لأن الأرض تهتز!", "حاولت الرقص أمام المرآة، فطلبت المرآة إجازة"]],
	"thanks": [["شكر", "ممتاز", "رائع", "احسنت", "أحسنت"], ["العفو يا بطل", "كلامك أسعدني", "هذا أقل واجب"]],
	"sad": [["حزين", "تعب", "زعلان", "ممل"], ["أنا هنا إن أردت الكلام", "خذ وقتك، والمغامرة تنتظرك متى شئت", "تعال نشاهد الغروب على الشاطئ"]],
	"bye": [["وداع", "باي", "تصبح", "الى اللقاء", "إلى اللقاء"], ["إلى اللقاء! لا تتأخر", "تصبح على خير", "أراك غداً"]],
}
const ANY := ["ههههه لم أتوقع هذا", "احكِ لي أكثر", "فكرة جميلة!", "وأنا أيضاً!", "انتظر... خالد وضع كعكة على كرسيي", "اتفقنا"]
const QUICK := ["مرحباً!", "هيا نلعب معاً", "احكِ لي نكتة", "شكراً لك"]

var _id := ""
var _v: VBoxContainer
var _in: LineEdit

func build() -> void:
	_id = Nav.args.get("id", "group")
	var group := _id == "group"
	bg("night" if not group else "party", 0.35)
	header("فريق النجوم" if group else npc_name(_id), false)
	if not Game.s.chats.has(_id):
		Game.s.chats[_id] = [["sara" if group else _id, "من مستعد للسباق اليوم؟" if group else "أهلاً! سعيد بأننا أصدقاء" if not Game.NPC[_id].f else "أهلاً! سعيدة بأننا أصدقاء"]]
	var side := panel(root, Rect2(960, 74, 290, 484))
	if group:
		label(side, Rect2(0, 8, 290, 36), "الأعضاء", 22, "#ffd77a")
		var m := list(side, Rect2(12, 50, 266, 422))
		for id in Game.s.friends:
			var r := row(m, Vector2(266, 58))
			avatar(r, Vector2(210, 4), id, 50)
			rlabel(r, Rect2(60, 0, 140, 58), npc_name(id), 20)
			icon_btn(r, Vector2(8, 8), "volume-x" if Game.s.muted.has(id) else "volume-2", "red" if Game.s.muted.has(id) else "navy", func():
				if Game.s.muted.has(id): Game.s.muted.erase(id)
				else: Game.s.muted.append(id)
				Game.save(); rebuild(), 42)
		if Game.s.friends.is_empty():
			label(side, Rect2(16, 120, 258, 120), "أضف أصدقاء ليردوا هنا", 20, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
	else:
		var a := actor_at(side, Actor.make(_id), Vector2(145, 176), 1.15)
		a.anim = "wave"
		label(side, Rect2(0, 184, 290, 36), npc_name(_id), 25)
		label(side, Rect2(10, 218, 270, 28), "شخصية داخل اللعبة", 16, "#9fe8ff")
		bar(side, Rect2(35, 252, 220, 18), Game.bond(_id) / 100.0, "#ff5fa8")
		btn(side, Rect2(20, 284, 120, 48), "كتم" if not Game.s.muted.has(_id) else "إلغاء الكتم", "navy", func():
			if Game.s.muted.has(_id): Game.s.muted.erase(_id)
			else: Game.s.muted.append(_id)
			Game.save(); rebuild(), "", 17)
		btn(side, Rect2(150, 284, 120, 48), "إبلاغ", "purple", func(): Game.s.reports.append({"id": _id, "day": Game.today()}); Game.save(); toast("سُجّل البلاغ على جهازك", "flag"), "", 17)
		btn(side, Rect2(20, 342, 250, 48), "حظر", "red", func(): dialog("حظر", "لن ترى %s بعد الآن. يمكنك التراجع من الإعدادات." % npc_name(_id), [["إلغاء", "navy", Callable()], ["حظر", "red", func(): Game.block(_id); Nav.back()]]), "ban", 19)
		btn(side, Rect2(20, 402, 250, 60), "دعوة للعب", "green", Nav.go.bind("lobby"), "users", 21)
	var p := panel(root, Rect2(30, 74, 915, 484))
	_v = list(p, Rect2(16, 12, 883, 340), 10)
	for m in Game.s.chats[_id]:
		_bubble(m)
	for i in QUICK.size():
		btn(p, Rect2(16 + i * 221, 362, 213, 42), QUICK[i], "purple", _send.bind(QUICK[i]), "", 17)
	_in = field(p, Rect2(170, 416, 729, 52), "اكتب رسالة...", 120)
	_in.text_submitted.connect(func(x): _send(x))
	btn(p, Rect2(16, 414, 142, 56), "إرسال", "gold", func(): _send(_in.text), "send", 20)
	_down()

func _bubble(m: Array) -> void:
	var me: bool = m[0] == "me"
	if not me and Game.s.muted.has(m[0]):
		return
	var f := get_theme_default_font()
	var w := clampf(f.get_string_size(m[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 40, 90, 600)
	var h := f.get_multiline_string_size(m[1], HORIZONTAL_ALIGNMENT_LEFT, w - 32, 20).y + 20
	var c := Control.new()
	c.custom_minimum_size = Vector2(883, maxf(h, 50))
	c.mouse_filter = MOUSE_FILTER_PASS
	_v.add_child(c)
	avatar(c, Vector2(833 if me else 0, 0), Game.s.cls if me else m[0], 48)
	var b := panel(c, Rect2(824 - w if me else 58.0, 0, w, h), "#bfe0ff" if me else "#ffffff", "#5b8cff" if me else "#ff9cc8", 16)
	b.mouse_filter = MOUSE_FILTER_IGNORE
	var l := rlabel(b, Rect2(16, 0, w - 32, h), m[1], 20, "#1d1740", true)
	l.add_theme_constant_override("outline_size", 0)

func _down() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(_v):
		var sc: ScrollContainer = _v.get_parent()
		sc.scroll_vertical = 100000

func _push(m: Array) -> void:
	var c: Array = Game.s.chats[_id]
	c.append(m)
	if c.size() > 60:
		c.pop_front()
	_bubble(m)
	_down()

func _send(t: String) -> void:
	t = t.strip_edges()
	if t == "":
		return
	var bad := Game.check_message(t)
	if bad != "":
		toast(bad, "shield"); return
	_in.text = ""
	Snd.sfx("pop")
	_push(["me", t])
	var who := _id
	if _id == "group":
		var on: Array = Game.s.friends.keys().filter(func(x): return not Game.s.muted.has(x))
		if on.is_empty():
			Game.save(); return
		who = on.pick_random()
	var said: Array = Game.s.chats.get("_met" + Game.today(), [])
	if not said.has(who):
		said.append(who)
		Game.s.chats["_met" + Game.today()] = said
		Game.task("chat")
		Game.add_bond(who, 3)
	Game.save()
	if Game.s.muted.has(who):
		return
	await get_tree().create_timer(randf_range(0.7, 1.4)).timeout
	if not is_inside_tree():
		return
	Snd.sfx("pop", 0.8)
	_push([who, _reply(t)])
	Game.save()

func _reply(t: String) -> String:
	for k in RE:
		for w in RE[k][0]:
			if t.to_lower().contains(w):
				return RE[k][1].pick_random()
	return ANY.pick_random()
