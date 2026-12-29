extends Screen
## Party screen. Companions are in-game characters controlled by the game, not online players.

func build() -> void:
	bg("plaza", 0.2)
	header("فريق المغامرة")
	var p: Array = Game.s.party
	for i in 3:
		var x := 900 - i * 215
		var c := panel(root, Rect2(x, 84, 200, 300), "#0f1840d8", "#ffc83a" if i == 0 else "#5b8cff")
		if i == 0:
			actor_at(c, Actor.player(true), Vector2(100, 200), 1.25)
			label(c, Rect2(0, 214, 200, 36), Game.s.name, 22)
			label(c, Rect2(0, 250, 200, 34), "القائد", 18, "#ffd77a")
		elif p.size() >= i:
			var id: String = p[i - 1]
			var a := actor_at(c, Actor.make(id, true), Vector2(100, 200), 1.25)
			a.anim = "cheer"
			label(c, Rect2(0, 210, 200, 34), npc_name(id), 22)
			btn(c, Rect2(40, 248, 120, 40), "إخراج", "red", func(): Game.s.party.erase(id); Game.save(); rebuild(), "", 17)
		else:
			label(c, Rect2(0, 60, 200, 100), "+", 80, "#8fb0ff")
			label(c, Rect2(8, 180, 184, 70), "اختر رفيقاً\nمن القائمة", 19, "#cdd6ff")
	var q := panel(root, Rect2(40, 84, 410, 390))
	label(q, Rect2(10, 8, 390, 36), "أصدقاؤك", 24, "#ffd77a")
	var v := list(q, Rect2(14, 52, 382, 324))
	for id in Game.s.friends:
		var r := row(v, Vector2(382, 64), p.has(id))
		avatar(r, Vector2(322, 5), id, 54)
		rlabel(r, Rect2(150, 0, 160, 64), npc_name(id), 21)
		if not p.has(id):
			btn(r, Rect2(10, 11, 110, 42), "دعوة", "green", _invite.bind(id), "", 18)
	if Game.s.friends.is_empty():
		label(q, Rect2(20, 120, 370, 90), "لا أصدقاء بعد.\nاقبل طلب صداقة أو تعرّف على أحد في الساحة.", 19, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
		btn(q, Rect2(95, 230, 220, 54), "الأصدقاء", "blue", Nav.go.bind("friends"), "users", 22)
	label(root, Rect2(470, 396, 640, 60), "الرفاق شخصيات داخل اللعبة يقاتلون معك.\nللعب والكلام مع أشخاص حقيقيين قربك افتح غرفة الواي فاي.", 17, "#dbe6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
	btn(root, Rect2(700, 470, 400, 78), "انطلق للمغامرة", "gold", Nav.go.bind("world_map"), "swords", 32)
	btn(root, Rect2(470, 476, 210, 66), "غرفة الواي فاي", "green", Nav.go.bind("room"), "radio-tower", 19)

func _invite(id: String) -> void:
	if Game.s.party.size() >= 2:
		toast("الفريق مكتمل: رفيقان كحد أقصى", "users"); return
	Game.s.party.append(id)
	Game.save()
	Snd.sfx("pop")
	rebuild()
