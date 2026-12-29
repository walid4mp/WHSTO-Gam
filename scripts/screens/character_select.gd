extends Screen

var _sel := ""

func build() -> void:
	if _sel == "":
		_sel = Game.s.cls
	bg("night")
	header("اختيار الشخصية", false, Game.stages_done() > 0 or not Nav._stack.is_empty())
	var ids := ["warrior", "archer", "mage", "rogue"]
	for i in 4:
		var id: String = ids[i]
		var on := id == _sel
		var r := Rect2(1010 - i * 196, 84 if on else 104, 180, 290 if on else 262)
		var p := panel(root, r, "#141d49", "#ffc83a" if on else "#7d9bff", 18)
		p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		if id == "warrior":
			img(p, Rect2(0, 0, r.size.x, r.size.y), "bg/castle.jpg", true)
			img(p, Rect2(-20, 14, r.size.x + 40, r.size.y), "art/zayd.png", true)
		else:
			img(p, Rect2(-12, -8, r.size.x + 24, r.size.y + 16), "art/c_%s.png" % id, true)
		var st := ColorRect.new()
		st.color = Color(0.05, 0.05, 0.2, 0.82)
		add_to(st, Rect2(0, r.size.y - 48, r.size.x, 48), p)
		label(st, Rect2(0, 0, r.size.x, 46), Game.CLASSES[id].name, 24, "#ffd77a" if on else "#ffffff")
		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = FOCUS_NONE
		add_to(hit, r, root)
		hit.pressed.connect(func(): _sel = id; Snd.sfx("pop"); rebuild())
	var c: Dictionary = Game.CLASSES[_sel]
	var d := panel(root, Rect2(40, 84, 330, 290))
	var a := actor_at(d, Actor.make(_sel, true), Vector2(165, 190), 1.2)
	a.anim = "run"
	label(d, Rect2(10, 206, 310, 34), c.name, 26, "#ffd77a")
	label(d, Rect2(10, 240, 310, 34), c.desc, 18)
	var s := panel(root, Rect2(40, 392, 830, 150))
	for i in 3:
		rlabel(s, Rect2(690, 12 + i * 42, 120, 36), ["القوة", "السرعة", "السحر"][i], 21)
		bar(s, Rect2(30, 20 + i * 42, 640, 22), c.bars[i] / 10.0, ["#ff5a5a", "#35c9ff", "#b46bff"][i])
	btn(root, Rect2(900, 420, 330, 86), "تأكيد", "gold", _ok, "check", 34)

func _ok() -> void:
	if Game.s.cls != _sel: Game.s.weapon = ""
	Game.s.cls = _sel
	Game.save()
	Nav.home()
