class_name Actor
extends Node2D
## A person in the 2D world. The body is a 3D figure (scripts/figure.gd) on the shared stage (autoload/cast.gd);
## this node chooses the pose, draws the picture of the figure and the effects around it.
## The origin is between the feet; the figure is about 140 px tall.

const ARMS := {"sara": "w_pistol", "reem": "w_axe", "nini": "w_laser", "zaki": "w_rifle", "khaled": "w_hammer"}
## Poses seen from the front: the drawn right hand is the left hand of the person.
const FRONT := {"dance": 0.35, "cheer": 0.4, "d_wave": 0.1, "d_robot": 0.2, "d_clap": 0.3, "d_floss": 0.05, "d_spin": 0.0, "d_disco": 0.25, "d_shuffle": 0.35, "d_dabke": 0.2, "d_victory": 0.15,
	"x_mirror": 0.3, "wave": 0.4, "laugh": 0.5, "heart": 0.35, "thumb": 0.4, "jump": 0.75}
## How far the person turns away from the viewer in the other poses.
const SIDE := {"run": 1.12, "d_moon": 1.2, "x_five": 1.0, "x_train": 1.25, "x_spin": 0.9, "x_bump": 0.7, "l_hands": 0.75, "l_hug": 1.15, "l_kiss": 1.2, "l_blush": 1.0, "l_waltz": 1.0, "slip": 0.9}
const SMILE := {"dance": 0.9, "cheer": 1.0, "laugh": 1.0, "wave": 0.8, "heart": 0.9, "thumb": 0.8, "slip": 0.0, "l_kiss": 0.3}
static var _shader: Shader

var who := "hero"
var anim := "idle"
var face := 1
var t := 0.0
var atk := 0.0            # 1 -> 0 while an attack plays
var aim := 0.0            # radians, ranged weapons only
var weapon := "":         # an item id such as "w_sword", or empty
	set(v):
		weapon = v
		_wt = load("res://assets/weapons/%s.webp" % v) if v != "" else null
		if fig: fig.set_weapon(_wt)
var outfit := ""
var hat := ""
var flash := 0.0
var pie := 0.0
var talk := 0.0           # 0..1, shows voice waves next to the mouth
var speed := 1.0
var fig: Figure
var _wt: Texture2D
var _pic: Node2D
var _shade: Node2D
var _was := {}
var _now := {}
var _mix := 1.0
var _anim := ""
var _blink := 2.0

static func make(id: String, armed := false) -> Actor:
	var a := Actor.new()
	a.who = head_id(id)
	a.fig = Figure.new(a.who)
	a.fig.dress(a.who)
	if armed:
		a.weapon = ARMS.get(id, Game.START.get(id, "w_sword"))
	a.t = randf() * 5.0
	return a

## The warrior is the hero on the title art, so they share one face.
static func head_id(id: String) -> String:
	return "hero" if id == "warrior" else id

static func player(armed := false) -> Actor:
	var a := make(Game.s.cls, armed)
	a.dress(Game.s.outfit, Game.s.hat)
	if armed: a.weapon = Game.weapon()
	return a

func dress(o: String, h: String) -> void:
	outfit = o
	hat = h
	var skin: String = Game.ITEMS[o].get("skin", "")
	fig.dress(skin if skin != "" else who, h)

func _init() -> void:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = "shader_type canvas_item; void fragment(){ vec4 c = texture(TEXTURE, UV); COLOR = vec4(c.rgb / max(c.a, 0.004), c.a); }"
	_shade = Node2D.new()
	_shade.show_behind_parent = true
	_shade.draw.connect(func():
		_shade.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.22))
		for i in 3: _shade.draw_circle(Vector2.ZERO, 34 - i * 7, Color(0, 0, 0, 0.13)))
	add_child(_shade, false, Node.INTERNAL_MODE_FRONT)
	_pic = Node2D.new()
	_pic.show_behind_parent = true
	_pic.material = ShaderMaterial.new()
	(_pic.material as ShaderMaterial).shader = _shader
	_pic.draw.connect(_draw_pic)
	add_child(_pic, false, Node.INTERNAL_MODE_FRONT)

func _exit_tree() -> void:
	if fig: Cast.leave(fig)

func _notification(w: int) -> void:
	if w == NOTIFICATION_PREDELETE and fig: fig.free_all()

func _seen() -> bool:
	if not is_visible_in_tree(): return false
	var x := get_global_transform_with_canvas()
	fig.zoom = x.get_scale().y * get_viewport().get_stretch_transform().get_scale().y
	var r := 110.0 * x.get_scale().y
	var v := get_viewport_rect().size
	var o := x.origin
	if o.x < -r or o.x > v.x + r or o.y < 0 or o.y > v.y + r * 2: return false
	var p := get_parent()
	while p is CanvasItem:              # lists clip what is scrolled away
		if p is ScrollContainer:
			var c: Rect2 = p.get_global_rect()
			return o.y > c.position.y and o.y - r * 1.4 < c.end.y and o.x + r > c.position.x and o.x - r < c.end.x
		p = p.get_parent()
	return true

func _process(d: float) -> void:
	t += d * speed
	atk = maxf(0.0, atk - d * 4.5)
	flash = maxf(0.0, flash - d * 5.0)
	pie = maxf(0.0, pie - d)
	if fig == null: return
	if not _seen():
		Cast.leave(fig)
		return
	Cast.enter(fig)
	if anim != _anim:
		_anim = anim
		_was = _now
		_mix = 0.0 if not _was.is_empty() else 1.0
	_mix = minf(1.0, _mix + d * 6.0)
	_now = _blend(_target())
	fig.mirror(face < 0)
	fig.pose(_now)
	_blink -= d
	if _blink < -0.13: _blink = randf_range(1.6, 4.5)
	var op := clampf(talk * (0.6 + 0.6 * sin(t * 23.0)), 0, 1)
	if anim == "laugh": op = 0.7 + 0.3 * sin(t * 24.0)
	elif anim in ["cheer", "d_victory", "slip"]: op = 0.6
	fig.mood(SMILE.get(anim, 0.9 if anim.begins_with("d_") or anim.begins_with("x_") else 0.6 if anim.begins_with("l_") else 0.2), 1.0 if _blink < 0 or (anim in ["l_kiss", "l_blush"] and sin(t * 1.5) > 0.2) else 0.0, op)
	_pic.queue_redraw()
	queue_redraw()

func _blend(q: Dictionary) -> Dictionary:
	if _mix >= 1.0: return q
	var k := smoothstep(0.0, 1.0, _mix)
	for f in ["lean", "twist", "bend", "tilt", "nod", "cape", "elbow"]: q[f] = lerpf(_was[f], q[f], k)
	q.yaw = lerp_angle(_was.yaw, q.yaw, k)
	q.look = lerp_angle(_was.look, q.look, k)
	q.hip = (_was.hip as Vector3).lerp(q.hip, k)
	for i in 2:
		q.hand[i] = (_was.hand[i] as Vector3).lerp(q.hand[i], k)
		q.foot[i] = (_was.foot[i] as Vector3).lerp(q.foot[i], k)
		q.pitch[i] = lerpf(_was.pitch[i], q.pitch[i], k)
	return q

func _is_gun() -> bool:
	return weapon != "" and Game.ITEMS[weapon].kind != "melee"

## The wanted pose of this moment, in metres.
func _target() -> Dictionary:
	var tall: float = 1.0 if fig.g == "m" else 0.96
	var bob := 0.0; var tilt := 0.0; var lean := 0.0
	var fl := Vector2(-9, 0); var fr := Vector2(8, 0)          # drawn units, left and right on the screen
	var hl := Vector2(-18, -37); var hr := Vector2(19, -38)
	var gun := _is_gun()
	var front: bool = FRONT.has(anim) and not gun
	var yaw: float = FRONT.get(anim, SIDE.get(anim, 0.62))
	if gun and FRONT.has(anim): yaw = 0.9
	var twist := 0.0; var bend := 0.03; var nod := 0.0; var cape := 0.0; var elbow := 0.45
	var pitch := [0.0, 0.0]
	var spin := 0.0
	match anim:
		"dance", "cheer":
			var q := t * 7.0
			bob = -absf(sin(q)) * 6; lean = sin(q) * 6; tilt = sin(q) * 0.13
			hl = Vector2(-22 + sin(q) * 6, -98 + cos(q) * 8); hr = Vector2(23 + sin(q) * 6, -98 - cos(q) * 8)
			fl.x -= 2 + sin(q) * 2; fr.y = -maxf(0, sin(q)) * 6
		"jump":
			fl = Vector2(-7, -13); fr = Vector2(9, -7); hl = Vector2(-26, -84); hr = Vector2(28, -86); lean = 3; pitch = [0.6, 0.5]; cape = 0.7
		"d_wave":
			var q := t * 5.0
			hl = Vector2(-32, -70 + sin(q) * 16); hr = Vector2(32, -70 + sin(q + 1.8) * 16); lean = sin(q) * 8; tilt = sin(q) * 0.1
		"d_robot":
			var k := int(floorf(t * 4.0))
			hl = Vector2(-25, -92) if k % 2 == 0 else Vector2(-25, -50); hr = Vector2(25, -50) if k % 2 == 0 else Vector2(25, -92)
			tilt = 0.16 if k % 4 < 2 else -0.16; elbow = 1.6
		"d_clap":
			var q := absf(sin(t * 7.0)); hl = Vector2(-2 - q * 18, -70 - q * 6); hr = Vector2(2 + q * 18, -70 - q * 6); bob = -q * 4; tilt = sin(t * 3.5) * 0.12; elbow = 1.2
		"d_floss":
			var q := sin(t * 11.0); hl = Vector2(-12 + q * 14, -46); hr = Vector2(12 + q * 14, -46); lean = -q * 7; tilt = q * 0.06
		"d_moon":
			var q := t * 6.0; fl = Vector2(sin(q) * 11, 0); fr = Vector2(-sin(q) * 11, -maxf(0, cos(q)) * 3); lean = 6; hl = Vector2(-10 - sin(q) * 8, -46); hr = Vector2(10 + sin(q) * 8, -46); tilt = -0.08; pitch = [maxf(0, -sin(q)) * 0.6, maxf(0, sin(q)) * 0.6]
		"d_spin":
			hl = Vector2(-31, -72); hr = Vector2(31, -72); fr = Vector2(4, -8); spin = t * 9.0
		"d_disco":
			var k := int(floorf(t * 3.2)) % 2 == 0; hr = Vector2(26, -102) if k else Vector2(-2, -50); hl = Vector2(-15, -48); lean = 7 if k else -5; tilt = 0.14 if k else -0.1
		"d_shuffle":
			var q := t * 13.0; fl = Vector2(-9 + sin(q) * 7, -maxf(0, cos(q)) * 7); fr = Vector2(9 - sin(q) * 7, -maxf(0, -cos(q)) * 7); bob = -absf(cos(q)) * 4; hl = Vector2(-20, -58 + sin(q) * 8); hr = Vector2(20, -58 - sin(q) * 8); elbow = 1.0
		"d_dabke":
			var q := t * 6.0; hl = Vector2(-32, -76); hr = Vector2(32, -76); fr = Vector2(10, -maxf(0, sin(q)) * 14); bob = -absf(sin(q)) * 5; lean = sin(q * 0.5) * 6
		"d_victory":
			var q := t * 5.0; hl = Vector2(-18 + sin(q) * 4, -103); hr = Vector2(18 + sin(q) * 4, -103); fr = Vector2(9, -maxf(0, sin(q * 2)) * 9); fl = Vector2(-9, -maxf(0, -sin(q * 2)) * 9); bob = -absf(sin(q * 2)) * 6; tilt = sin(q) * 0.12
		"x_five":
			var q := pow(maxf(0, sin(t * 4.0)), 0.6); hr = Vector2(14 + q * 12, -52 - q * 42); hl = Vector2(-8, -44); bob = -q * 5
		"x_mirror":
			var q := t * 4.5; hr = Vector2(27, -74 + sin(q) * 20); hl = Vector2(-27, -74 - sin(q) * 20); lean = sin(q) * 6
		"x_train":
			var q := t * 8.0; hr = Vector2(29, -74); hl = Vector2(27, -74); fl = Vector2(sin(q) * 8, -maxf(0, cos(q)) * 6); fr = Vector2(-sin(q) * 8, -maxf(0, -cos(q)) * 6); bob = -absf(cos(q)) * 3
		"x_spin":
			var q := t * 10.0; hr = Vector2(29, -70); hl = Vector2(-20, -88); fl = Vector2(sin(q) * 9, -maxf(0, cos(q)) * 6); fr = Vector2(-sin(q) * 9, -maxf(0, -cos(q)) * 6)
		"x_bump":
			var q := sin(t * 6.0); lean = q * 11; bob = -absf(q) * 4; hl = Vector2(-20, -56 - q * 10); hr = Vector2(20, -56 + q * 10); elbow = 1.0
		"l_hands":
			hr = Vector2(24, -48 + sin(t * 2.0) * 2); hl = Vector2(-8, -42); tilt = 0.06
		"l_hug":
			hr = Vector2(19, -68); hl = Vector2(18, -57); lean = 5; tilt = 0.14 + sin(t * 1.6) * 0.03; elbow = 0.9
		"l_kiss":
			var q := smoothstep(0.0, 1.0, sin(t * 1.5) * 0.5 + 0.5); hr = Vector2(16, -66); hl = Vector2(16, -56); lean = 3 + q * 4; tilt = 0.05 + q * 0.10; elbow = 0.8
		"l_blush":
			hr = Vector2(23, -58); hl = Vector2(4, -44); tilt = -0.08 + sin(t * 1.5) * 0.03
		"l_waltz":
			var q := t * 3.0; hr = Vector2(25, -68); hl = Vector2(16, -58); fl = Vector2(-3 + sin(q) * 6, -maxf(0, cos(q)) * 4); fr = Vector2(3 - sin(q) * 6, -maxf(0, -cos(q)) * 4); lean = sin(q) * 2; elbow = 0.9
		"wave":
			hr = Vector2(22 + sin(t * 11.0) * 6, -98); hl = Vector2(-13, -42)
		"laugh":
			bob = sin(t * 24.0) * 1.2; tilt = -0.1; nod = -0.12; hl = Vector2(-6, -56); hr = Vector2(9, -53); bend = 0.12
		"heart":
			hl = Vector2(-3, -66); hr = Vector2(3, -66); elbow = 1.3
		"slip":
			tilt = 0.25; fl = Vector2(6, -6); fr = Vector2(19, -16); hl = Vector2(-26, -86); hr = Vector2(26, -92); lean = -14; pitch = [-0.5, -0.6]
		"thumb":
			hr = Vector2(20, -76); hl = Vector2(-13, -42)
	var L := lean * 0.021
	var sh := Vector2(sin(L) * 0.46, 1.38) * tall + Vector2(0, -bob * 0.012)
	var R := Basis(Vector3.UP, yaw + spin)
	var hand := [Vector3.ZERO, Vector3.ZERO]         # right, left hand of the person
	var foot := [Vector3.ZERO, Vector3.ZERO]
	var grip := [0.28, 0.28]
	var hip := Vector3(0, -bob * 0.012 - 0.015, 0)
	for i in 2:
		var h: Vector2 = [hl, hr][i] if front else [hr, hl][i]
		var f: Vector2 = [fl, fr][i] if front else [fr, fl][i]
		var side := -1.0 if i == 0 else 1.0
		var root := R * Vector3(side * 0.16, 0, 0.16 if front else 0.05)
		if spin != 0.0:
			hand[i] = R * Vector3(side * 0.52, 1.36, 0.05)
			foot[i] = R * Vector3(side * 0.10, 0.0 if i == 0 else 0.22, 0.0)
			continue
		hand[i] = Vector3(sh.x + h.x * 0.0172 * tall, sh.y - (h.y + 73) * 0.0172 * tall, root.z)
		var fx := f.x * 0.019
		if not front: fx = (f.x - [8, -9][i]) * 0.024 + (R * Vector3(side * 0.10, 0, 0)).x
		foot[i] = Vector3(fx, -f.y * 0.0245, (R * Vector3(side * 0.10, 0, 0)).z)
	if anim == "idle":
		# standing at ease: weight on one leg, slow breath, arms hanging
		var b := sin(t * 1.7)
		hip = Vector3(0.012 + sin(t * 0.55) * 0.012, -0.018 + b * 0.003, 0)
		bend = 0.02 - b * 0.012
		tilt = sin(t * 0.8) * 0.035
		for i in 2:
			var side := -1.0 if i == 0 else 1.0
			hand[i] = R * Vector3(side * (0.27 + b * 0.004), 0.90 * tall + b * 0.004, 0.10 + 0.02 * sin(t * 0.9 + i))
			foot[i] = R * Vector3(side * 0.11, 0, 0.05 if i == 0 else -0.05)
	elif anim == "run":
		var ph := fposmod(t * 12.0 / TAU, 1.0)
		for i in 2:
			var side := -1.0 if i == 0 else 1.0
			var u := fposmod(ph + i * 0.5, 1.0)
			var z := 0.0; var y := 0.0
			if u < 0.38:
				z = lerpf(0.36, -0.40, u / 0.38)
				pitch[i] = lerpf(-0.18, 0.65, smoothstep(0.35, 1.0, u / 0.38))
				y = maxf(0, pitch[i]) * 0.10
			else:
				var k := (u - 0.38) / 0.62
				z = lerpf(-0.40, 0.36, smoothstep(0.0, 1.0, k))
				y = sin(k * PI) * 0.34 * (1.15 - 0.5 * k) + 0.06 * (1 - k)
				pitch[i] = lerpf(1.25, -0.25, smoothstep(0.0, 0.95, k))
			foot[i] = R * Vector3(side * 0.07, y, z)
			var a := sin((u + 0.06) * TAU) * -1.0           # arms swing against the legs
			hand[i] = R * Vector3(side * (0.22 - maxf(0, a) * 0.10), 1.10 * tall + absf(a) * 0.10 + maxf(0, a) * 0.10, 0.08 + a * 0.30)
			grip[i] = 0.7
		twist = sin(ph * TAU) * -0.26
		hip.y = -0.05 + absf(sin(ph * TAU)) * 0.045
		lean = 0.0; bend = 0.20; cape = 0.85; elbow = 0.3
	if weapon != "":
		grip[0] = 1.0
		if anim in ["idle", "l_hands"]:
			yaw = 0.95
			R = Basis(Vector3.UP, yaw)
			for i in 2: foot[i] = R * Vector3(-0.11 if i == 0 else 0.11, 0, -0.10 if i == 0 else 0.10)
			hand[0] = R * Vector3(-0.24, 1.04 * tall, 0.36)
			hand[1] = R * Vector3(0.28, 0.93 * tall, 0.10)
	var wa := -1.0
	if gun and not anim in ["cheer", "dance", "slip"]:
		var kick := maxf(0, atk - 0.55) * 0.22
		var w: String = Game.ITEMS[weapon].kind
		wa = aim - maxf(0, atk - 0.6) * 0.35
		var dir := Vector2(cos(aim), -sin(aim))
		var o := sh + Vector2(0.10, -0.27) + dir * (0.36 - kick)
		hand[0] = Vector3(o.x, o.y, 0.12)
		var d2 := Vector2(cos(wa), -sin(wa)) * (0.26 if w != "bow" else -0.18 - atk * 0.14)
		hand[1] = Vector3(o.x + d2.x, o.y + d2.y - 0.03, 0.04)
		grip[1] = 0.8
	elif atk > 0.0:
		var k := 1.0 - pow(atk, 2.2)
		wa = lerpf(-2.3, 1.0, k)
		var a := lerpf(-1.9, 0.75, k)
		hand[0] = Vector3(sh.x + 0.06 + cos(a) * 0.52, sh.y - 0.10 - sin(a) * 0.52, 0.20)
		twist += lerpf(-0.45, 0.4, k)
		L += 0.10 * sin(atk * PI)
	return {"yaw": yaw + spin, "hip": hip, "lean": L, "twist": twist, "bend": bend, "tilt": tilt, "nod": nod, "look": -maxf(0, yaw - 0.55) * 0.55 if not anim.begins_with("l_") else -0.12, "hand": hand, "foot": foot, "pitch": pitch,
		"grip": grip, "elbow": elbow, "cape": cape, "wa": wa, "t": t}

func _draw_pic() -> void:
	if fig == null or fig.cell < 0: return
	var k := Cast.PX * Cast.CELL
	_pic.draw_set_transform(Vector2.ZERO, 0, Vector2(face, 1))
	_pic.self_modulate = Color(1 + flash * 2.0, 1 + flash * 1.4, 1 + flash * 1.4)
	_pic.draw_texture_rect_region(Cast.vp.get_texture(), Rect2(-k / 2, Cast.FLOOR * Cast.PX - k, k, k), Cast.region(fig.cell))

## A point of the figure, in metres, as a place in this node.
func spot(v: Vector2) -> Vector2:
	return Vector2(v.x * face, -v.y) * Cast.PX

func _draw() -> void:
	if fig == null: return
	if pie > 0.0:
		var c := spot(fig.head_at)
		draw_circle(c, 18, Color("#fff6e0"))
		for i in 6: draw_circle(c + Vector2.from_angle(i * 1.05) * 16, 8, Color("#fff6e0"))
		draw_circle(c - Vector2(0, 6), 5, Color("#e8324a"))
	if _is_gun() and atk > 0.72 and Game.ITEMS[weapon].kind == "gun":
		var tip: float = Game.ITEMS[weapon].tip * 0.97
		draw_set_transform_matrix(Transform2D(Vector2(face, 0), Vector2(0, 1), spot(fig.weapon_at)) * Transform2D(_now.get("wa", 0.0), Vector2.ZERO))
		draw_circle(Vector2(tip + 8, -3), 15, Color(1, 0.7, 0.2, 0.5))
		draw_colored_polygon(PackedVector2Array([Vector2(tip, -12), Vector2(tip + 30, -3), Vector2(tip, 6), Vector2(tip + 7, -3)]), Color("#fff3b0"))
	if talk > 0.04:
		draw_set_transform_matrix(Transform2D(Vector2(face, 0), Vector2(0, 1), spot(fig.head_at)))
		for i in 3: draw_arc(Vector2(14, 6), 9 + i * 8, -0.7, 0.7, 10, Color(0.45, 1, 0.6, clampf(talk * 2.4 - i * 0.45, 0, 1)), 3.5, true)
	if anim == "heart":
		draw_set_transform(Vector2(face * 6, -102 + sin(t * 6) * 3), 0, Vector2.ONE * (1.0 + sin(t * 6) * 0.12))
		draw_colored_polygon(heart_shape(13), Color("#ff4f8e"))
	draw_set_transform(Vector2.ZERO)

static func heart_shape(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(Vector2(16 * pow(sin(a), 3), -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a))) * r / 16.0)
	return pts
