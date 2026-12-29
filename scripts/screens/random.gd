extends Screen
## Picks a surprise round: map, mode and twist. It can also play by itself, round after round.

var _a := {}
var _cards := []
var _roll := 0.0
var _seen := -1

func build() -> void:
	bg("map", 0.55)
	header("اللعب العشوائي")
	if _a.is_empty(): _shake()
	_cards.clear()
	for i in 3:
		var p := panel(root, Rect2(890 - i * 380, 86, 360, 250), "#141d49", "#ffc83a", 22)
		p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		_cards.append(p)
	btn(root, Rect2(850, 366, 400, 92), "العب بنفسك", "gold", _start.bind(false, false), "swords", 32)
	btn(root, Rect2(440, 366, 400, 92), "لعب تلقائي", "green", _start.bind(true, false), "bot", 32)
	btn(root, Rect2(30, 366, 400, 92), "تلقائي متواصل", "purple", _start.bind(true, true), "repeat", 30)
	btn(root, Rect2(490, 474, 300, 72), "بدّل المفاجأة", "blue", func(): _shake(); rebuild(), "dices", 26)
	label(root, Rect2(800, 474, 450, 72), "في اللعب التلقائي يقاتل بطلك وحده، ويمكنك تحريك العصا للتحكم في أي لحظة.", 17, "#dbe6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
	label(root, Rect2(30, 474, 450, 72), "المتواصل ينتقل وحده إلى جولة جديدة بعد كل جولة حتى توقفه.", 17, "#dbe6ff", HORIZONTAL_ALIGNMENT_CENTER, true)
	_show(_a)

func _shake() -> void:
	_a = Game.random_args(false, false)
	_roll = 0.9
	_seen = -1

func _process(d: float) -> void:
	super(d)
	if _roll <= 0: return
	_roll -= d
	var k := int(_roll * 14)
	if k == _seen: return
	_seen = k
	Snd.sfx("tick")
	_show(_a if _roll <= 0.07 else Game.random_args(false, false))
	if _roll <= 0.07:
		_roll = 0.0
		Snd.sfx("gem")

func _show(a: Dictionary) -> void:
	for c in _cards:
		for n in c.get_children(): n.queue_free()
	var g := Game.region(a.region)
	img(_cards[0], Rect2(0, 0, 360, 250), "stage/sky_%s.webp" % a.region, true)
	img(_cards[0], Rect2(-40, 0, 440, 250), "stage/mid_%s.webp" % a.region)
	img_icon(_cards[1], Rect2(125, 40, 110, 110), "swords" if a.has("war") else "map", "#ff8a6a" if a.has("war") else "#8fd0ff")
	img_icon(_cards[2], Rect2(125, 40, 110, 110), Game.MODS[a.mod][1], "#ffd77a")
	var st: int = a.get("stage", 1)
	var t := [g.name, "حرب بلا نهاية" if a.has("war") else "الطريق إلى الزعيم" if st == 3 or a.region == "fortress" else "المرحلة %d" % st, Game.MODS[a.mod][0]]
	for i in 3:
		panel(_cards[i], Rect2(0, 180, 360, 70), "#0b1130e8", "", 0).mouse_filter = MOUSE_FILTER_IGNORE
		label(_cards[i], Rect2(0, 182, 360, 60), t[i], 28, "#ffd77a")

func _start(auto: bool, loop: bool) -> void:
	_a.auto = auto
	_a.loop = loop
	Nav.go("adventure", _a)
