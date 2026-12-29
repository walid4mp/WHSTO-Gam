class_name Screen
extends Control
## Base for every screen. `root` is a centred 1280x576 area; backgrounds fill the whole phone.

const PAL := {
	"gold": ["#ffc02e", "#b86a00", "#2c1600"], "blue": ["#2f86f5", "#123f9e", "#ffffff"], "green": ["#22bd57", "#0a6a2e", "#ffffff"],
	"purple": ["#8f3ff0", "#4a1296", "#ffffff"], "pink": ["#f55a9f", "#9c1a5b", "#ffffff"], "red": ["#ea4354", "#8c1224", "#ffffff"],
	"navy": ["#2a3a78", "#121b45", "#ffffff"], "gray": ["#5f6890", "#363d5e", "#ffffff"],
}
const W := 1280.0
const H := 576.0

var root: Control
var bgr: TextureRect
var _coins: Label
var _gems: Label
var show_gems := true

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	layout_direction = LAYOUT_DIRECTION_LTR
	bgr = TextureRect.new()
	bgr.set_anchors_preset(PRESET_FULL_RECT)
	bgr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bgr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bgr.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bgr)
	root = Control.new()
	root.set_anchors_preset(PRESET_CENTER)
	root.position = Vector2(-W / 2, -H / 2)
	root.size = Vector2(W, H)
	root.offset_left = -W / 2; root.offset_right = W / 2; root.offset_top = -H / 2; root.offset_bottom = H / 2
	root.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(root)
	Game.changed.connect(_refresh_coins)
	build()

func build() -> void:
	pass

## Lifts the screen while the on-screen keyboard would cover the focused text field.
func _process(_d: float) -> void:
	var f := get_viewport().gui_get_focus_owner()
	var up := 0.0
	if f is LineEdit and root.is_ancestor_of(f):
		var kb := DisplayServer.virtual_keyboard_get_height() * get_viewport_rect().size.y / maxf(1.0, DisplayServer.window_get_size().y)
		if kb > 0.0:
			var bottom: float = f.global_position.y + f.size.y - (root.position.y - (size.y - H) / 2)
			up = maxf(0.0, bottom + 12 - (size.y - kb))
	root.position.y = lerpf(root.position.y, (size.y - H) / 2 - up, 0.35)

func on_back() -> void:
	Snd.sfx("click")
	Nav.back()

func rebuild() -> void:
	for c in root.get_children():
		root.remove_child(c)
		c.queue_free()
	build()

# --- pieces ---
func bg(n: String, dim := 0.0) -> void:
	bgr.texture = load("res://assets/bg/%s.jpg" % n)
	bgr.modulate = Color(1, 1, 1).darkened(dim)

func header(t: String, coins := true, back := true) -> void:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", box("#4a1fa0", "#a77bff", 18, 2))
	add_to(p, Rect2(440, 10, 400, 48), root)
	label(p, Rect2(0, 0, 400, 46), t, 27)
	if back:
		icon_btn(root, Vector2(1212, 12), "arrow-right", "gold", on_back, 48)
	if coins:
		coin_box()

func coin_box(x := 22.0, y := 14.0) -> void:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", box("#0b1130e0", "#5870cf", 22, 2))
	add_to(p, Rect2(x, y, 150, 42), root)
	coin(p, Vector2(24, 21))
	_coins = label(p, Rect2(42, 0, 100, 41), "", 22)
	if show_gems:
		var g := Panel.new()
		g.add_theme_stylebox_override("panel", box("#0b1130e0", "#5870cf", 22, 2))
		add_to(g, Rect2(x + 158, y, 124, 42), root)
		img(g, Rect2(8, 6, 30, 30), "props/p_gem.webp")
		_gems = label(g, Rect2(38, 0, 52, 41), "", 20, "#9ff0ff")
		var b := Button.new(); b.flat = true; b.focus_mode = FOCUS_NONE
		img_icon(g, Rect2(92, 9, 24, 24), "plus", "#5cff9a")
		add_to(b, Rect2(0, 0, 124, 42), g)
		b.pressed.connect(func(): Snd.sfx("click"); if Nav.current != "gems": Nav.go("gems"))
	_refresh_coins()

func _refresh_coins() -> void:
	if is_instance_valid(_coins):
		_coins.text = str(int(Game.s.coins))
	if is_instance_valid(_gems): _gems.text = str(int(Game.s.gems))

func coin(parent: Node, at: Vector2, r := 13.0) -> void:
	var c := Coin.new()
	c.r = r
	c.position = at
	parent.add_child(c)

static func box(bg_c, border = "", r := 14, bw := 2, shadow := 6) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = Color(bg_c)
	b.set_corner_radius_all(r)
	if border != "":
		b.border_color = Color(border)
		b.set_border_width_all(bw)
	b.shadow_color = Color(0, 0, 0, 0.35)
	b.shadow_size = shadow
	b.anti_aliasing = true
	return b

func add_to(c: Control, r: Rect2, parent: Node) -> Control:
	c.position = r.position
	c.size = r.size
	parent.add_child(c)
	c.position = r.position
	c.size = r.size
	return c

func panel(parent: Node, r: Rect2, c := "#0f1840ee", border := "#4a63c8", rad := 18) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", box(c, border, rad))
	add_to(p, r, parent)
	return p

func label(parent: Node, r: Rect2, t: String, sz := 20, col := "#ffffff", al := HORIZONTAL_ALIGNMENT_CENTER, wrap := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", Color(col))
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.15, 0.75))
	l.add_theme_constant_override("outline_size", 4 if sz < 30 else 9)
	l.horizontal_alignment = al
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		l.clip_text = true
	l.mouse_filter = MOUSE_FILTER_IGNORE
	add_to(l, r, parent)
	return l

func rlabel(parent: Node, r: Rect2, t: String, sz := 20, col := "#ffffff", wrap := false) -> Label:
	return label(parent, r, t, sz, col, HORIZONTAL_ALIGNMENT_RIGHT, wrap)

func _btn_style(b: Button, col: String, rad: int) -> void:
	var c: Array = PAL[col]
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		var x := box(c[0], c[1], rad, 2, 5)
		x.border_width_bottom = 6
		x.content_margin_left = 14; x.content_margin_right = 14
		x.content_margin_top = 0; x.content_margin_bottom = 4
		if st == "pressed":
			x.bg_color = x.bg_color.darkened(0.15); x.border_width_bottom = 2; x.border_width_top = 5
		elif st == "disabled":
			x.bg_color = Color("#4a5070"); x.border_color = Color("#2b3050")
		elif st == "focus":
			b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			continue
		b.add_theme_stylebox_override(st, x)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color(c[2]))
	for k in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
		b.add_theme_color_override(k, Color(c[2]))

func btn(parent: Node, r: Rect2, t: String, col: String, cb: Callable, icon := "", sz := 0) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = FOCUS_NONE
	var fs := sz if sz > 0 else int(clampf(r.size.y * 0.42, 14, 32))
	b.add_theme_font_size_override("font_size", fs)
	_btn_style(b, col, int(minf(16, r.size.y * 0.35)))
	if icon != "":
		b.icon = load("res://assets/icons/%s.svg" % icon)
		b.expand_icon = false
		b.add_theme_constant_override("icon_max_width", int(r.size.y * 0.46))
		b.add_theme_constant_override("h_separation", 8)
	b.clip_text = false
	var gl := Panel.new()
	gl.add_theme_stylebox_override("panel", box("#ffffff2e", "", int(minf(12, r.size.y * 0.25)), 0, 0))
	gl.mouse_filter = MOUSE_FILTER_IGNORE
	b.pressed.connect(func():
		Snd.sfx("click")
		cb.call())
	add_to(b, r, parent)
	add_to(gl, Rect2(5, 4, r.size.x - 10, r.size.y * 0.36), b)
	return b

func icon_btn(parent: Node, at: Vector2, icon: String, col: String, cb: Callable, s := 48.0, badge := 0) -> Button:
	var b := btn(parent, Rect2(at, Vector2(s, s)), "", col, cb)
	_btn_style(b, col, int(s / 2))
	b.get_child(0).queue_free()
	img_icon(b, Rect2(s * 0.25, s * 0.22, s * 0.5, s * 0.5), icon, PAL[col][2])
	if badge > 0:
		badge_dot(b, Vector2(s - 16, -6), badge)
	return b

func badge_dot(parent: Node, at: Vector2, n: int) -> void:
	var p := panel(parent, Rect2(at, Vector2(24, 24)), "#ff3b4e", "#ffffff", 12)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	label(p, Rect2(0, 0, 24, 23), str(n), 14)

func img(parent: Node, r: Rect2, n: String, cover := false) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/%s" % n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = MOUSE_FILTER_IGNORE
	add_to(t, r, parent)
	return t

## Art that is cut at the bottom: keeps it on the real bottom edge of taller phones.
func foot(t: TextureRect) -> TextureRect:
	t.position.y += maxf(0.0, (get_viewport_rect().size.y - H) / 2)
	return t

func img_icon(parent: Node, r: Rect2, n: String, col := "#ffffff") -> TextureRect:
	var t := img(parent, r, "icons/%s.svg" % n)
	t.modulate = Color(col)
	return t

func tile(parent: Node, r: Rect2, icon: String, col: String) -> Panel:
	var p := panel(parent, r, PAL[col][0], "#ffffffa0", 14)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	img_icon(p, Rect2(r.size * 0.2, r.size * 0.6), icon)
	return p

func avatar(parent: Node, at: Vector2, id: String, s := 56.0, ring := "#ffc83a") -> Control:
	var a := Avatar.new()
	a.tex = load("res://assets/heads/%s.png" % Actor.head_id(id))
	a.ring = Color(ring)
	a.mouse_filter = MOUSE_FILTER_IGNORE
	add_to(a, Rect2(at, Vector2(s, s)), parent)
	return a

func bar(parent: Node, r: Rect2, v: float, col := "#ff4d5e") -> Bar:
	var b := Bar.new()
	b.v = v
	b.col = Color(col)
	b.mouse_filter = MOUSE_FILTER_IGNORE
	add_to(b, r, parent)
	return b

func toggle(parent: Node, at: Vector2, on: bool, cb: Callable) -> Button:
	var b := btn(parent, Rect2(at, Vector2(84, 40)), "مفعّل" if on else "متوقف", "green" if on else "gray", func(): cb.call(not on), "", 16)
	return b

func list(parent: Node, r: Rect2, gap := 8) -> VBoxContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_to(s, r, parent)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", gap)
	s.add_child(v)
	return v

## Scrolling grid that fills from the right. Children should use MOUSE_FILTER_PASS so dragging scrolls.
func grid(parent: Node, r: Rect2, cols: int, gap := 10) -> GridContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	s.scroll_deadzone = 12
	add_to(s, r, parent)
	var g := GridContainer.new()
	g.columns = cols
	g.layout_direction = LAYOUT_DIRECTION_RTL
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", gap)
	g.add_theme_constant_override("v_separation", gap)
	s.add_child(g)
	return g

func row(parent: Node, sz: Vector2, on := false, c := "") -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", box(c if c != "" else ("#2f6ae8" if on else "#1c2858f0"), "#9cc4ff" if on else "#3b4f9c", 12, 2, 0))
	p.custom_minimum_size = sz
	p.size = sz
	p.layout_direction = LAYOUT_DIRECTION_LTR
	p.mouse_filter = MOUSE_FILTER_PASS
	parent.add_child(p)
	return p

func tabs(names: Array, on: int, r: Rect2, cb: Callable) -> void:
	# First tab sits on the right.
	var w := r.size.x / names.size()
	for i in names.size():
		btn(root, Rect2(r.end.x - w * (i + 1), r.position.y, w - 6, r.size.y), names[i], "gold" if i == on else "navy", cb.bind(i), "", 18)

func field(parent: Node, r: Rect2, hint: String, max_len := 40) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = hint
	e.max_length = max_len
	e.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	e.add_theme_font_size_override("font_size", 20)
	for k in ["normal", "focus"]:
		var x := box("#080d2af0", "#6d84d0" if k == "normal" else "#ffc83a", 12, 2, 0)
		x.content_margin_left = 14; x.content_margin_right = 14
		e.add_theme_stylebox_override(k, x)
	add_to(e, r, parent)
	return e

func toast(t: String, icon := "info") -> void:
	var lay := CanvasLayer.new()
	lay.layer = 50
	add_child(lay)
	var vs := get_viewport_rect().size
	var p := panel(lay, Rect2(vs.x / 2 - 260, 70, 520, 54), "#24104ef5", "#ffc83a", 27)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	img_icon(p, Rect2(472, 13, 28, 28), icon, "#ffc83a")
	label(p, Rect2(16, 0, 450, 52), t, 20)
	p.modulate.a = 0
	var tw := create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.15)
	tw.tween_interval(1.9)
	tw.tween_property(p, "modulate:a", 0.0, 0.3)
	tw.tween_callback(lay.queue_free)

## Modal box. `acts` is [[text, colour, callable], ...]; every button has the same size.
func dialog(t: String, body: String, acts: Array, portrait := "") -> CanvasLayer:
	var lay := CanvasLayer.new()
	lay.layer = 40
	lay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(lay)
	var sh := ColorRect.new()
	sh.color = Color(0.03, 0.02, 0.1, 0.72)
	sh.set_anchors_preset(PRESET_FULL_RECT)
	lay.add_child(sh)
	var vs := get_viewport_rect().size
	var p := panel(lay, Rect2(vs / 2 - Vector2(320, 160), Vector2(640, 320)), "#1a1150fa", "#a77bff", 24)
	label(p, Rect2(20, 14, 600, 46), t, 28, "#ffd77a")
	if portrait != "":
		avatar(p, Vector2(526, 74), portrait, 90)
	label(p, Rect2(30, 66, 480 if portrait != "" else 580, 150), body, 21, "#ffffff", HORIZONTAL_ALIGNMENT_CENTER, true)
	var w := 580.0 / acts.size()
	for i in acts.size():
		var a: Array = acts[i]
		btn(p, Rect2(610 - w * (i + 1) + 5, 236, w - 10, 60), a[0], a[1], func():
			lay.queue_free()
			if a[2].is_valid():
				a[2].call(), "", 22)
	return lay

## A grid of choices: options are [text, icon, colour, callable]; more is an optional [text, callable].
func pick(t: String, options: Array, more := []) -> void:
	var lay := CanvasLayer.new()
	lay.layer = 40
	add_child(lay)
	var sh := ColorRect.new()
	sh.color = Color(0.03, 0.02, 0.1, 0.72)
	sh.set_anchors_preset(PRESET_FULL_RECT)
	lay.add_child(sh)
	var rows := maxi(1, ceili(options.size() / 3.0))
	var h := 146.0 + rows * 70
	var p := panel(lay, Rect2(get_viewport_rect().size / 2 - Vector2(380, h / 2), Vector2(760, h)), "#1a1150fa", "#a77bff", 24)
	label(p, Rect2(20, 8, 720, 46), t, 27, "#ffd77a")
	if options.is_empty(): label(p, Rect2(20, 58, 720, 60), "لا شيء بعد. اشترِ من المتجر", 20)
	for i in options.size():
		var o: Array = options[i]
		btn(p, Rect2(506 - (i % 3) * 244, 60 + (i / 3) * 70, 236, 60), o[0], o[2], func(): lay.queue_free(); o[3].call(), o[1], 18)
	btn(p, Rect2(390 if not more.is_empty() else 270, h - 72, 220, 54), "إغلاق", "navy", lay.queue_free, "x", 20)
	if not more.is_empty(): btn(p, Rect2(150, h - 72, 220, 54), more[0], "green", more[1], "store", 20)

func actor_at(parent: Node, a: Actor, at: Vector2, sc := 1.0) -> Actor:
	a.position = at
	a.scale = Vector2(sc, sc)
	parent.add_child(a)
	return a

func npc_name(id: String) -> String:
	return Game.NPC[id].name if Game.NPC.has(id) else str(Game.s.name)

func burst(at: Vector2, cols := ["#ffc83a", "#ff5fa8", "#3aa0ff", "#35e06f"], n := 26, parent: Node = null) -> void:
	var b := Burst.new()
	b.cols = cols
	b.n = n
	b.position = at
	(parent if parent else root).add_child(b)


class Coin extends Node2D:
	var r := 13.0
	func _draw() -> void:
		draw_circle(Vector2.ZERO, r + 1.5, Color("#7a4300"))
		draw_circle(Vector2.ZERO, r, Color("#ffb52e"))
		draw_circle(Vector2(-r * 0.12, -r * 0.12), r * 0.72, Color("#ffd95e"))
		draw_colored_polygon(PackedVector2Array([Vector2(0, -r * 0.5), Vector2(r * 0.42, 0), Vector2(0, r * 0.5), Vector2(-r * 0.42, 0)]), Color("#b86a00"))

class Avatar extends Control:
	var tex: Texture2D
	var ring := Color.WHITE
	func _draw() -> void:
		var c := size / 2
		draw_circle(c, size.x / 2, ring)
		draw_circle(c, size.x / 2 - 3, Color("#2b3f8c"))
		draw_circle(c + Vector2(0, size.y * 0.08), size.x / 2 - 8, Color("#4a68d0"))
		var pts := PackedVector2Array()
		var uv := PackedVector2Array()
		for i in 40:
			var d := Vector2.from_angle(TAU * i / 40.0)
			pts.append(c + d * (size.x / 2 - 3))
			uv.append(Vector2(0.5, 0.45) + d * 0.40)
		draw_colored_polygon(pts, Color.WHITE, uv, tex)

class Bar extends Control:
	var v := 1.0:
		set(x):
			v = clampf(x, 0, 1)
			queue_redraw()
	var col := Color.RED
	func _draw() -> void:
		var r := size.y / 2
		_pill(Rect2(Vector2.ZERO, size), r, Color("#ffffffb0"))
		_pill(Rect2(Vector2(2, 2), size - Vector2(4, 4)), r - 2, Color("#120c2c"))
		if v > 0.01:
			var w := maxf((size.x - 4) * v, size.y - 4)
			_pill(Rect2(2, 2, w, size.y - 4), r - 2, col)
			_pill(Rect2(5, 4, w - 6, (size.y - 4) * 0.32), 2, Color(1, 1, 1, 0.35))
	func _pill(q: Rect2, r: float, c: Color) -> void:
		var b := StyleBoxFlat.new()
		b.bg_color = c
		b.set_corner_radius_all(int(maxf(1, r)))
		draw_style_box(b, q)

class Burst extends Node2D:
	var cols: Array
	var n := 26
	var _p := []
	var _t := 0.0
	func _ready() -> void:
		z_index = 20
		for i in n:
			_p.append([Vector2.ZERO, Vector2.from_angle(randf() * TAU) * randf_range(80, 420) + Vector2(0, -140), Color(cols[i % cols.size()]), randf_range(4, 9)])
	func _process(d: float) -> void:
		_t += d
		for q in _p:
			q[1].y += 700 * d
			q[0] += q[1] * d
		queue_redraw()
		if _t > 1.1:
			queue_free()
	func _draw() -> void:
		for q in _p:
			draw_rect(Rect2(q[0], Vector2(q[3], q[3] * 0.7)), Color(q[2], clampf(1.4 - _t * 1.3, 0, 1)))

# --- shared by minigames, places and dates ---
func result(game: String, score: int, coins: int, line := "") -> void:
	Game.task("mini")
	var rec := Game.best_score(game, score)
	Game.add_coins(coins)
	Game.add_xp(20)
	Game.save()
	Snd.sfx("win")
	burst(Vector2(640, 200))
	dialog("رقم قياسي جديد!" if rec else "انتهت الجولة", "%s\nالنتيجة: %d     +%d عملة" % [line, score, coins], [["مرة أخرى", "gold", func(): Nav.go(Nav.current, Nav.args, false)], ["الألعاب", "blue", func(): Nav.go("minigames", {}, false)], ["القائمة", "navy", Nav.home]])

## Saves the current view without the listed controls, and returns true when it worked.
func photo(hide_nodes: Array) -> bool:
	for n in hide_nodes:
		n.visible = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	for n in hide_nodes:
		n.visible = true
	DirAccess.make_dir_recursive_absolute("user://photos")
	var path := "user://photos/p%d.jpg" % int(Time.get_unix_time_from_system() * 10)
	var ok := im != null and im.save_jpg(path, 0.9) == OK
	Snd.sfx("camera")
	var fl := ColorRect.new()
	fl.color = Color.WHITE
	fl.set_anchors_preset(PRESET_FULL_RECT)
	fl.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(fl)
	var tw := create_tween()
	tw.tween_property(fl, "color:a", 0.0, 0.5)
	tw.tween_callback(fl.queue_free)
	if ok:
		Game.award("photo")
		toast("حُفظت الصورة في الألبوم", "camera")
	return ok

func say(parent: Node, at: Vector2, t: String, secs := 2.4) -> void:
	var f := get_theme_default_font()
	var w := minf(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 36, 330)
	var h := f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, w - 26, 18).y + 16
	var p := panel(parent, Rect2(at.x - w / 2, at.y - h, w, h), "#ffffff", "#5a2bb8", 14)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p.z_index = 15
	var l := label(p, Rect2(10, 0, w - 20, h), t, 18, "#1d1740", HORIZONTAL_ALIGNMENT_CENTER, true)
	l.add_theme_constant_override("outline_size", 0)
	p.pivot_offset = Vector2(w / 2, h)
	p.scale = Vector2(0.3, 0.3)
	var tw := p.create_tween()
	tw.tween_property(p, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(secs)
	tw.tween_property(p, "modulate:a", 0.0, 0.25)
	tw.tween_callback(p.queue_free)
