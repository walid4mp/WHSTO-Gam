extends Screen
## A short date scene with chosen topics, poses and photo mode. Leaving is always one tap away.

const NAMES := {"beach": "موعد على الشاطئ", "garden": "نزهة في الحديقة", "restaurant": "عشاء تحت النجوم"}
const TOPIC := {
	"beach": [["نبني قلعة رمل؟", "سلطعون سرق العلم! ههههه", "laugh"], ["أحب صوت البحر", "وأنا أحب هدوء هذا المكان معك", "heart"], ["سباق إلى الماء!", "انتظر! نسيت خلع حذائي!", "slip"]],
	"garden": [["هذه الزهرة لك", "سأضعها في دفتر ذكرياتنا", "heart"], ["نعد الفراشات؟", "واحد... اثنان... تلك ورقة شجر!", "laugh"], ["نرقص هنا؟", "أمام العصافير؟ حسناً!", "dance"]],
	"restaurant": [["ماذا نطلب؟", "أي شيء إلا فلفل خالد!", "laugh"], ["المنظر جميل الليلة", "والرفقة أجمل", "heart"], ["نخب المغامرات!", "بعصير البرتقال طبعاً!", "cheer"]],
}
const POSE := [["heart", "heart"], ["dance", "music"], ["laugh", "smile"], ["cheer", "party-popper"], ["wave", "hand"], ["slip", "footprints"]]

var id := "beach"
var a: Actor
var b: Actor
var ui: Control
var used := []
var kind := ""
var _t := 0.0
var stop_b: Button

func _dances() -> void:
	pick("رقصة لاثنين", (Game.owned("love") + Game.owned("duo")).map(func(q): return [Game.ITEMS[q].name, Game.ITEMS[q].icon, Game.ITEMS[q].col, _ask.bind(q)]), ["المتجر", Nav.go.bind("store", {"tab": 4})])

## Always a question first; the partner may prefer to wait.
func _ask(q: String) -> void:
	say(root, a.position + Vector2(-30, -270), "%s؟" % Game.ITEMS[q].name, 1.1)
	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree(): return
	if randf() < 0.12:
		say(root, b.position + Vector2(40, -270), "بعد قليل، لنتحدث أولاً")
		return
	say(root, b.position + Vector2(40, -270), "نعم، بكل سرور", 1.2)
	kind = q
	_t = 0.0
	stop_b.visible = true
	Snd.music("waltz")

func _stop() -> void:
	if kind == "": return
	kind = ""
	stop_b.visible = false
	Snd.music("love")
	a.position = Vector2(515, 500); b.position = Vector2(765, 500)
	a.anim = "idle"; b.anim = "idle"
	a.face = 1; b.face = -1

func _process(d: float) -> void:
	super(d)
	if kind == "": return
	var was := _t
	_t += d
	Duo.pose(a, b, kind, Vector2(640, 500), 1.9, _t)
	if Duo.is_love(kind) and int(was * 1.4) != int(_t * 1.4): burst(Vector2(640 + randf_range(-80, 80), 230), ["#ff5fa8", "#ffb3d6", "#ffffff"], 6)
	if kind == "l_kiss" and fmod(was, TAU / 1.5) < 1.05 and fmod(_t, TAU / 1.5) >= 1.05: Snd.sfx("kiss")

func build() -> void:
	if not Game.romance_on() or Game.s.love.partner == "":
		Nav.home.call_deferred()
		return
	id = Nav.args.get("id", "beach")
	var pid: String = Game.s.love.partner
	Snd.music("love")
	bg(id)
	var y := 500.0
	a = actor_at(root, Actor.player(), Vector2(515, y), 1.9)
	b = actor_at(root, Actor.make(pid), Vector2(765, y), 1.9)
	b.face = -1
	if id == "restaurant": img(root, Rect2(490, 350, 300, 200), "art/table.png")
	ui = Control.new(); ui.mouse_filter = MOUSE_FILTER_IGNORE
	root.add_child(ui)
	var p := panel(ui, Rect2(440, 10, 400, 48), "#5a1550f0", "#ffb3d6")
	label(p, Rect2(0, 0, 400, 46), NAMES[id], 26)
	btn(ui, Rect2(1090, 12, 170, 50), "مغادرة", "navy", on_back, "log-out", 20)
	btn(ui, Rect2(20, 12, 170, 50), "صورة", "gold", _shot, "camera", 21)
	for i in 3:
		btn(ui, Rect2(970, 200 + i * 84, 290, 70), TOPIC[id][i][0], "pink", _topic.bind(i), "message-circle", 20)
	btn(ui, Rect2(20, 346, 190, 62), "رقصة لاثنين", "pink", _dances, "hand-heart", 19)
	stop_b = btn(ui, Rect2(20, 416, 190, 54), "توقف", "navy", _stop, "x", 19)
	stop_b.visible = false
	label(ui, Rect2(20, 170, 190, 30), "وضعيات الصورة", 18)
	for i in POSE.size():
		icon_btn(ui, Vector2(26 + (i % 3) * 62, 206 + (i / 3) * 64), POSE[i][1], "purple", func(): _stop(); a.anim = POSE[i][0]; b.anim = POSE[i][0]; Snd.sfx("pop"), 56)
	Game.s.stats.dates += 1
	say(root, b.position + Vector2(40, -270), "أحببت اختيارك للمكان!")

func _topic(i: int) -> void:
	var q: Array = TOPIC[id][i]
	say(root, a.position + Vector2(-30, -270), q[0], 1.6)
	await get_tree().create_timer(1.3).timeout
	if not is_inside_tree(): return
	_stop()
	b.anim = q[2]
	a.anim = "laugh" if q[2] in ["laugh", "slip"] else q[2]
	Snd.sfx("laugh" if q[2] in ["laugh", "slip"] else "heart")
	say(root, b.position + Vector2(40, -270), q[1])
	if not used.has(i):
		used.append(i)
		Game.add_bond(Game.s.love.partner, 3)
		if used.size() == 3:
			Game.s.love.memories.append(NAMES[id] + "  •  " + Game.today())
			toast("أضيفت ذكرى جديدة", "heart")
		Game.save()

func _shot() -> void:
	photo([ui])
