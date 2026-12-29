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
	label(ui, Rect2(20, 170, 190, 30), "وضعيات الصورة", 18)
	for i in POSE.size():
		icon_btn(ui, Vector2(26 + (i % 3) * 62, 206 + (i / 3) * 64), POSE[i][1], "purple", func(): a.anim = POSE[i][0]; b.anim = POSE[i][0]; Snd.sfx("pop"), 56)
	Game.s.stats.dates += 1
	say(root, b.position + Vector2(40, -270), "أحببت اختيارك للمكان!")

func _topic(i: int) -> void:
	var q: Array = TOPIC[id][i]
	say(root, a.position + Vector2(-30, -270), q[0], 1.6)
	await get_tree().create_timer(1.3).timeout
	if not is_inside_tree(): return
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
