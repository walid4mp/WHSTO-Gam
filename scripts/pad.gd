class_name Pad
extends Control
## Multi-touch joystick and round action buttons. Also reads the keyboard for desktop testing.

signal hit(id: String)

const KEYS := {"jump": KEY_SPACE, "attack": KEY_J, "skill": KEY_K, "star": KEY_L, "dash": KEY_SHIFT, "swap": KEY_Q}
var stick := true
var auto := false       # the autopilot sets dir
var stick_at := Vector2(140, 446)
var dir := 0.0
var btns := {}      # id -> {at, r, icon, col, cd, max, text, held}
var _sf := -1
var _knob := Vector2.ZERO
var _fingers := {}
var _keys := {}

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(1280, 576)

func add(id: String, at: Vector2, r: float, icon: String, col: String, cd := 0.0, text := "") -> void:
	btns[id] = {"at": at, "r": r, "icon": load("res://assets/icons/%s.svg" % icon), "col": Color(col), "cd": 0.0, "max": cd, "text": text, "held": false, "auto": false}

func held(id: String) -> bool:
	return btns.has(id) and btns[id].held

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position - global_position
		if e.pressed:
			for id in btns:
				var b: Dictionary = btns[id]
				if p.distance_to(b.at) <= b.r * 1.18:
					_fingers[e.index] = id
					b.held = true
					_fire(id)
					return
			if stick and _sf < 0 and p.x < 420 and p.y > 230:
				_sf = e.index
				_move(p)
		else:
			_release(e.index)
	elif e is InputEventScreenDrag and e.index == _sf:
		_move(e.position - global_position)

func _release(i: int) -> void:
	if _fingers.has(i):
		btns[_fingers[i]].held = false
		_fingers.erase(i)
	if i == _sf:
		_sf = -1
		_knob = Vector2.ZERO
		dir = 0.0

func _fire(id: String) -> void:
	var b: Dictionary = btns[id]
	if b.cd > 0.0:
		return
	b.cd = b.max
	hit.emit(id)

func _move(p: Vector2) -> void:
	_knob = (p - stick_at).limit_length(56)
	dir = 0.0 if absf(_knob.x) < 12 else clampf(_knob.x / 42.0, -1, 1)

func _process(d: float) -> void:
	for id in btns:
		btns[id].cd = maxf(0, btns[id].cd - d)
		if btns[id].held and btns[id].auto and btns[id].cd <= 0.0: _fire(id)
		if KEYS.has(id):
			var k := Input.is_physical_key_pressed(KEYS[id])
			if k and (btns[id].auto or not _keys.get(id, false)):
				_fire(id)
			_keys[id] = k
	if _sf < 0 and stick and not auto:
		dir = float(Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_LEFT))
	queue_redraw()

func _draw() -> void:
	if stick:
		draw_circle(stick_at, 78, Color(0.04, 0.05, 0.16, 0.45))
		draw_arc(stick_at, 78, 0, TAU, 48, Color(1, 1, 1, 0.5), 3, true)
		draw_circle(stick_at + _knob, 36, Color("#5d6db0"))
		draw_circle(stick_at + _knob - Vector2(4, 5), 27, Color("#a9b8f0"))
	var f := get_theme_default_font()
	for id in btns:
		var b: Dictionary = btns[id]
		var r: float = b.r * (0.93 if b.held else 1.0)
		draw_circle(b.at + Vector2(0, 4), r + 3, Color(0, 0, 0, 0.35))
		draw_circle(b.at, r + 3, Color("#ffe08a"))
		draw_circle(b.at, r, b.col.darkened(0.35))
		draw_circle(b.at - Vector2(0, r * 0.07), r * 0.9, b.col)
		draw_circle(b.at - Vector2(r * 0.28, r * 0.36), r * 0.3, Color(1, 1, 1, 0.22))
		draw_texture_rect(b.icon, Rect2(b.at - Vector2(r, r) * 0.52, Vector2(r, r) * 1.04), false)
		if b.cd > 0.0 and b.max > 0.6:
			draw_circle(b.at, r, Color(0, 0, 0, 0.5))
			draw_arc(b.at, r - 3, -PI / 2, -PI / 2 + TAU * (1.0 - b.cd / b.max), 32, Color.WHITE, 5)
		if b.text != "":
			draw_circle(b.at + Vector2(r * 0.72, -r * 0.72), 13, Color("#ff3b4e"))
			draw_string(f, b.at + Vector2(r * 0.72 - 13, -r * 0.72 + 6), b.text, HORIZONTAL_ALIGNMENT_CENTER, 26, 16)
