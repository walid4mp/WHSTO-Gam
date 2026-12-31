extends Screen
## Prize wheels paid only with currency earned by playing. Every chance is shown.

var _tab := 0
var _w: Wheel
var _busy := false

func build() -> void:
	var k: String = ["gold", "gem"][_tab]
	var w: Dictionary = Game.WHEELS[k]
	Snd.music("party")
	bg("party", 0.35)
	header("عجلات الحظ")
	btn(root, Rect2(1010, 76, 236, 54), "عجلة الذهب", "gold" if _tab == 0 else "navy", _pick.bind(0), "coins", 21)
	btn(root, Rect2(1010, 138, 236, 54), "عجلة الجواهر", "gold" if _tab == 1 else "navy", _pick.bind(1), "gem", 21)
	_w = Wheel.new()
	_w.prizes = w.prizes
	_w.position = Vector2(700, 318)
	_w.icons = w.prizes.map(func(p): return load("res://assets/icons/%s.svg" % p[1]))
	root.add_child(_w)
	var free: bool = _tab == 0 and Game.free_spin()
	btn(root, Rect2(1010, 404, 236, 84), "لفة مجانية!" if free else "لف  %d" % w.price, "green" if free else "red", _go, "" if free else ("coins" if _tab == 0 else "gem"), 28)
	if _tab == 0 and not free and Ads.offered(): btn(root, Rect2(1010, 498, 236, 56), "لفة بإعلان (%d)" % Ads.left("spin"), "blue" if Ads.can("spin") else "gray", _ad_spin, "play", 19)
	else: label(root, Rect2(1000, 492, 256, 60), "لفة مجانية كل يوم" if _tab == 0 else "جائزة نادرة مضمونة\nبعد %d لفة على الأكثر" % (Game.PITY - int(Game.s.wheel.pity)), 17, "#ffe9a8", HORIZONTAL_ALIGNMENT_CENTER, true)
	if _tab == 1:
		for i in 4: img(panel(root, Rect2(1010 + (i % 2) * 122, 204 + (i / 2) * 96, 114, 90), "#26337f", "#ffc83a", 12), Rect2(4, 6, 106, 78), ["weapons/w_dragon.webp", "weapons/w_plasma.webp", "props/p_gem.webp", "props/p_gift.webp"][i])
	else: img(root, Rect2(1050, 200, 160, 190), "props/p_chest.webp")
	var t := panel(root, Rect2(30, 76, 330, 482))
	label(t, Rect2(0, 6, 330, 34), "نسب الفوز الحقيقية", 22, "#ffd77a")
	for i in w.prizes.size():
		var p: Array = w.prizes[i]
		var r := panel(t, Rect2(12, 44 + i * 45, 306, 40), p[2], "#ffffff50", 10)
		img_icon(r, Rect2(268, 6, 28, 28), p[1])
		rlabel(r, Rect2(90, 0, 170, 38), p[0], 18)
		label(r, Rect2(8, 0, 74, 38), "%d%%" % p[3], 19, "#ffffff")
	label(t, Rect2(12, 408, 306, 66), "اللف بعملات تربحها من اللعب فقط، بلا دفع حقيقي. الجائزة المكررة تتحول إلى ذهب.", 15, "#cdd6ff", HORIZONTAL_ALIGNMENT_CENTER, true)

func _pick(i: int) -> void:
	if _busy: return
	_tab = i
	rebuild()

func _ad_spin() -> void:
	if _busy: return
	if not Ads.can("spin"):
		toast("وصلت إلى حد اليوم" if Ads.left("spin") == 0 else "لا يوجد إعلان جاهز. حاول بعد قليل", "info")
		return
	_busy = true
	var ok: bool = await Ads.watch("spin")
	_busy = false
	if not is_inside_tree(): return
	if ok: _go(true)
	else: toast("لم يكتمل الإعلان فلم تُحسب اللفة", "info")

func _go(paid := false) -> void:
	if _busy: return
	var got := Game.spin(["gold", "gem"][_tab], -1.0, paid)
	if got.is_empty():
		toast("رصيدك لا يكفي. أكمل المهام لتربح أكثر", "triangle-alert")
		return
	_busy = true
	var n: int = _w.prizes.size()
	_w.spin_to(got[0])
	await _w.stopped
	if not is_inside_tree(): return
	_busy = false
	var rare: bool = _w.prizes[got[0]][4] in ["rare", "item", "dance"] or got[1].begins_with("40")
	Snd.sfx("jackpot" if rare else "gem")
	burst(Vector2(700, 300), ["#ffc83a", "#ff5fa8", "#3aa0ff", "#35e06f"], 60 if rare else 30)
	Game.changed.emit()
	dialog("مبروك!", "ربحت: %s" % got[1], [["رائع", "gold", rebuild]])

func on_back() -> void:
	if not _busy: super()

class Wheel extends Node2D:
	signal stopped
	var prizes := []
	var icons := []
	var a := 0.0
	var _from := 0.0
	var _to := 0.0
	var _t := -1.0
	var _tick := 0
	func spin_to(i: int) -> void:
		var s := TAU / prizes.size()
		_from = fposmod(a, TAU)
		_to = -(i + randf_range(0.2, 0.8)) * s + TAU * 7
		_t = 0.0
	func _process(d: float) -> void:
		if _t >= 0:
			_t += d / 4.2
			var k := 1.0 - pow(1.0 - minf(1, _t), 3.4)
			a = lerpf(_from, _to, k)
			var c := int(a / (TAU / prizes.size()))
			if c != _tick:
				_tick = c
				Snd.sfx("tick", 1.0 + k * 0.3)
			if _t >= 1.0:
				_t = -1.0
				stopped.emit()
		queue_redraw()
	func _draw() -> void:
		var R := 214.0
		var n := prizes.size()
		var s := TAU / n
		var f := ThemeDB.fallback_font
		if get_parent() is Control: f = get_parent().get_theme_default_font()
		draw_circle(Vector2(0, 10), R + 22, Color(0, 0, 0, 0.4))
		for i in 5: draw_circle(Vector2.ZERO, R + 20 - i * 2.4, Color("#7a4a10").lerp(Color("#ffe08a"), i / 4.0))
		for i in n:
			var pts := PackedVector2Array([Vector2.ZERO])
			for q in 13: pts.append(Vector2.from_angle(a - PI / 2 + (i + q / 12.0) * s) * R)
			var c := Color(prizes[i][2])
			var cols := PackedColorArray([c.darkened(0.45)])
			for q in 13: cols.append(c.lightened(0.12))
			draw_polygon(pts, cols)
			draw_line(Vector2.ZERO, pts[1], Color("#ffe9a8"), 3, true)
		for i in n:
			var m := a - PI / 2 + (i + 0.5) * s
			draw_set_transform(Vector2.from_angle(m) * R * 0.72, m + PI / 2)
			draw_texture_rect(icons[i], Rect2(-24, -36, 48, 48), false)
			draw_string_outline(f, Vector2(-60, 34), prizes[i][0], HORIZONTAL_ALIGNMENT_CENTER, 120, 18, 6, Color(0, 0, 0, 0.6))
			draw_string(f, Vector2(-60, 34), prizes[i][0], HORIZONTAL_ALIGNMENT_CENTER, 120, 18)
			draw_set_transform(Vector2.ZERO)
		for i in 24:
			var on := (i + int(Time.get_ticks_msec() / 180)) % 2 == 0
			draw_circle(Vector2.from_angle(i * TAU / 24) * (R + 11), 5, Color("#fff6c8") if on else Color("#b8651a"))
		for i in 6: draw_circle(Vector2(-i, -i), 42 - i * 5, Color("#8a4a10").lerp(Color("#fff0b0"), i / 5.0))
		draw_colored_polygon(PackedVector2Array([Vector2(-24, -R - 34), Vector2(24, -R - 34), Vector2(0, -R + 22)]), Color("#17122e"))
		draw_colored_polygon(PackedVector2Array([Vector2(-18, -R - 30), Vector2(18, -R - 30), Vector2(0, -R + 13)]), Color("#ff4a5e"))
