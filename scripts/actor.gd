class_name Actor
extends Node2D
## Animated 2D character: an illustrated head on a jointed body made of drawn parts.
## Every outfit is one atlas (assets/outfits) with the same layout, so any skin fits any character.
## The origin is between the feet; the figure is about 132 px tall.

const LAY := {"torso": [0, 0, 48, 50, 24, 6], "cape": [50, 0, 60, 72, 30, 6], "uarm": [112, 0, 22, 28, 11, 9], "farm": [135, 0, 22, 30, 11, 7],
	"thigh": [112, 30, 22, 30, 11, 9], "shin": [112, 62, 34, 32, 11, 9], "skirt": [100, 96, 54, 34, 27, 3], "hat": [0, 74, 98, 86, 49, 48]}
## Head height, mirrored art, and where outfit hats sit: forehead height and width.
const HEADS := {"hero": [66, false, 34, 1.0], "sara": [74, false, 38, 0.98], "zaki": [64, false, 34, 0.92], "reem": [72, false, 38, 1.0], "khaled": [68, true, 38, 0.95],
	"nini": [68, true, 36, 1.0], "archer": [64, false, 34, 0.95], "mage": [64, false, 34, 0.9], "rogue": [64, false, 34, 0.86]}
const ARMS := {"sara": "w_pistol", "reem": "w_axe", "nini": "w_laser", "zaki": "w_rifle", "khaled": "w_hammer"}
const GRIP := Vector2(30, 22)
const BODY := Vector2(1.1, 1.2)      # taller body and smaller head than the source art
const HEAD := 0.8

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
var outfit := ""
var hat := ""
var flash := 0.0
var pie := 0.0
var talk := 0.0           # 0..1, shows voice waves next to the mouth
var speed := 1.0
var _head: Texture2D
var _hat: Texture2D
var _body: Texture2D
var _wt: Texture2D
var _m := Transform2D.IDENTITY

static func make(id: String, armed := false) -> Actor:
	var a := Actor.new()
	a.who = head_id(id)
	a._head = load("res://assets/heads/%s.png" % a.who)
	a._body = load("res://assets/outfits/o_%s.webp" % a.who)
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
	_body = load("res://assets/outfits/o_%s.webp" % (skin if skin != "" else who))
	_hat = load("res://assets/art/%s.png" % Game.ITEMS[h].art) if Game.ITEMS[h].has("art") else null

func _process(d: float) -> void:
	t += d * speed
	atk = maxf(0.0, atk - d * 4.5)
	flash = maxf(0.0, flash - d * 5.0)
	pie = maxf(0.0, pie - d)
	queue_redraw()

func _part(k: String, at: Vector2, ang := 0.0, tone := Color.WHITE, sc := Vector2.ONE) -> void:
	var l: Array = LAY[k]
	draw_set_transform_matrix(_m * Transform2D(ang, sc, 0, at))
	draw_texture_rect_region(_body, Rect2(-l[4], -l[5], l[2], l[3]), Rect2(l[0] * 4, l[1] * 4, l[2] * 4, l[3] * 4), tone)

## Two jointed parts from a to c. `bend` is the side the joint points to.
func _limb(k1: String, k2: String, a: Vector2, c: Vector2, l1: float, l2: float, bend: float, tone: Color, two_first := false) -> void:
	var v := c - a
	var dist := clampf(v.length(), 4.0, l1 + l2 - 0.2)
	var ang := v.angle() + bend * acos(clampf((l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist), -1, 1))
	var j := a + Vector2.from_angle(ang) * l1
	var end := a + v.normalized() * dist
	var ang2 := (end - j).angle()
	if two_first:
		_part(k2, j, ang2 - PI / 2, tone)
		_part(k1, a, ang - PI / 2, tone)
	else:
		_part(k1, a, ang - PI / 2, tone)
		_part(k2, j, ang2 - PI / 2, tone)

func _draw() -> void:
	var H: Array = HEADS[who]
	var bob := sin(t * 3.0) * 1.0
	var tilt := 0.0
	var lean := 0.0
	var fl := Vector2(-9, 0); var fr := Vector2(8, 0)
	var hl := Vector2(-18, -37); var hr := Vector2(19, -38) if weapon == "" else Vector2(22, -42)  # hands (back, front)
	var p := t * 12.0
	var gun: bool = weapon != "" and Game.ITEMS[weapon].kind != "melee"
	match anim:
		"run":
			fl = Vector2(sin(p) * 21, -maxf(0, cos(p)) * 14); fr = Vector2(-sin(p) * 21, -maxf(0, -cos(p)) * 14)
			hl = Vector2(-sin(p) * 21 - 2, -43 - absf(sin(p)) * 7); hr = Vector2(sin(p) * 21 + 8, -43 - absf(sin(p)) * 7)
			bob = -absf(cos(p)) * 3.5; lean = 6
		"jump":
			fl = Vector2(-13, -13); fr = Vector2(14, -9); hl = Vector2(-28, -82); hr = Vector2(30, -80); lean = 2
		"dance", "cheer":
			var q := t * 7.0
			bob = -absf(sin(q)) * 6; lean = sin(q) * 6; tilt = sin(q) * 0.13
			hl = Vector2(-26 + sin(q) * 8, -98 + cos(q) * 10); hr = Vector2(27 + sin(q) * 8, -98 - cos(q) * 10)
			fl.x -= 4 + sin(q) * 4; fr.y = -maxf(0, sin(q)) * 10
		"d_wave":
			var q := t * 5.0
			hl = Vector2(-36, -70 + sin(q) * 20); hr = Vector2(36, -70 + sin(q + 1.8) * 20); lean = sin(q) * 8; tilt = sin(q) * 0.1
		"d_robot":
			var k := int(floorf(t * 4.0))
			hl = Vector2(-31, -92) if k % 2 == 0 else Vector2(-31, -46); hr = Vector2(31, -46) if k % 2 == 0 else Vector2(31, -92)
			tilt = 0.16 if k % 4 < 2 else -0.16
		"d_clap":
			var q := absf(sin(t * 7.0)); hl = Vector2(4 - q * 26, -70 - q * 6); hr = Vector2(12 + q * 22, -70 - q * 6); bob = -q * 4; tilt = sin(t * 3.5) * 0.12
		"d_floss":
			var q := sin(t * 11.0); hl = Vector2(-10 + q * 22, -42); hr = Vector2(12 + q * 22, -42); lean = -q * 7; tilt = q * 0.06
		"d_moon":
			var q := t * 6.0; fl = Vector2(sin(q) * 16, 0); fr = Vector2(-sin(q) * 16, -maxf(0, cos(q)) * 5); lean = 7; hl = Vector2(-20, -50 + sin(q) * 5); hr = Vector2(20, -50 - sin(q) * 5); tilt = -0.08
		"d_spin":
			hl = Vector2(-34, -72); hr = Vector2(34, -72); fr = Vector2(4, -12); face = 1 if fmod(t, 0.44) < 0.22 else -1
		"d_disco":
			var k := int(floorf(t * 3.2)) % 2 == 0; hr = Vector2(32, -106) if k else Vector2(-6, -44); hl = Vector2(-16, -48); lean = 7 if k else -5; tilt = 0.14 if k else -0.1
		"d_shuffle":
			var q := t * 13.0; fl = Vector2(-9 + sin(q) * 14, -maxf(0, cos(q)) * 12); fr = Vector2(9 - sin(q) * 14, -maxf(0, -cos(q)) * 12); bob = -absf(cos(q)) * 5; hl = Vector2(-22, -56 + sin(q) * 9); hr = Vector2(24, -56 - sin(q) * 9)
		"d_dabke":
			var q := t * 6.0; hl = Vector2(-34, -76); hr = Vector2(34, -76); fr = Vector2(14, -maxf(0, sin(q)) * 24); fl = Vector2(-6, 0); bob = -absf(sin(q)) * 5; lean = sin(q * 0.5) * 6
		"d_victory":
			var q := t * 5.0; hl = Vector2(-20 + sin(q) * 4, -106); hr = Vector2(22 + sin(q) * 4, -106); fr = Vector2(10, -maxf(0, sin(q * 2)) * 16); fl = Vector2(-10, -maxf(0, -sin(q * 2)) * 16); bob = -absf(sin(q * 2)) * 9; tilt = sin(q) * 0.12
		"x_five":
			var q := pow(maxf(0, sin(t * 4.0)), 0.6); hr = Vector2(16 + q * 13, -52 - q * 48); hl = Vector2(-16, -48); bob = -q * 5
		"x_mirror":
			var q := t * 4.5; hr = Vector2(27, -74 + sin(q) * 26); hl = Vector2(-27, -74 - sin(q) * 26); lean = sin(q) * 6; fr = Vector2(9 + maxf(0, sin(q)) * 10, 0)
		"x_train":
			var q := t * 8.0; hr = Vector2(31, -74); hl = Vector2(27, -70); fl = Vector2(-8 + sin(q) * 8, -maxf(0, cos(q)) * 9); fr = Vector2(8 - sin(q) * 8, -maxf(0, -cos(q)) * 9); bob = -absf(cos(q)) * 4
		"x_spin":
			var q := t * 10.0; hr = Vector2(31, -66); hl = Vector2(-24, -84); fl = Vector2(sin(q) * 13, -maxf(0, cos(q)) * 9); fr = Vector2(-sin(q) * 13, -maxf(0, -cos(q)) * 9)
		"x_bump":
			var q := sin(t * 6.0); lean = q * 11; bob = -absf(q) * 4; hl = Vector2(-22, -58 - q * 12); hr = Vector2(22, -58 + q * 12)
		"l_hands":
			hr = Vector2(27, -50 + sin(t * 2.0) * 2); tilt = 0.06
		"l_hug":
			hr = Vector2(27, -64); hl = Vector2(24, -54); lean = 5; tilt = 0.14 + sin(t * 1.6) * 0.03
		"l_kiss":
			var q := smoothstep(0.0, 1.0, sin(t * 1.5) * 0.5 + 0.5); hr = Vector2(25, -58); hl = Vector2(20, -50); lean = 4 + q * 5; tilt = 0.05 + q * 0.12
		"l_blush":
			hr = Vector2(24, -56); hl = Vector2(-15, -40); tilt = -0.1 + sin(t * 1.5) * 0.03
		"l_waltz":
			var q := t * 3.0; hr = Vector2(29, -86); hl = Vector2(22, -58); fl = Vector2(-8 + sin(q) * 7, -maxf(0, cos(q)) * 6); fr = Vector2(8 - sin(q) * 7, -maxf(0, -cos(q)) * 6); lean = sin(q) * 3; bob = -absf(sin(q)) * 2
		"wave":
			hr = Vector2(31 + sin(t * 14.0) * 7, -101)
		"laugh":
			bob = sin(t * 24.0) * 2.0; tilt = -0.12; hl = Vector2(-4, -56); hr = Vector2(11, -52)
		"heart":
			hl = Vector2(2, -64); hr = Vector2(13, -64)
		"slip":
			tilt = 0.25; fl = Vector2(-18, -14); fr = Vector2(24, -22); hl = Vector2(-34, -82); hr = Vector2(34, -92); lean = -8
		"thumb":
			hr = Vector2(30, -76)
	if atk > 0.0 and not gun: lean += 6 * sin(atk * PI)
	var hip := Vector2(lean * 0.25, -37 + bob)
	var sh := Vector2(lean, -73 + bob)
	var wa := -1.0
	if weapon != "" and gun and not anim in ["cheer", "dance", "slip"]:
		var kick := maxf(0, atk - 0.55) * 14.0
		hr = sh + Vector2(6, 9) + Vector2.from_angle(aim) * (20 - kick)
		wa = aim - maxf(0, atk - 0.6) * 0.35
		var w: String = Game.ITEMS[weapon].kind
		hl = hr + Vector2.from_angle(wa) * (15.0 if w != "bow" else -10.0 - atk * 8) + Vector2(0, 3)
	elif atk > 0.0:
		var k := 1.0 - atk
		k = 1.0 - pow(1.0 - k, 2.2)
		wa = lerpf(-2.3, 1.0, k)
		hr = sh + Vector2(4, 8) + Vector2.from_angle(lerpf(-1.9, 0.75, k)) * 30
	var f := Color(1 + flash * 2.0, 1 + flash * 1.4, 1 + flash * 1.4)
	var back := f * Color(0.76, 0.74, 0.86)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.24))
	draw_circle(Vector2.ZERO, 27, Color(0, 0, 0, 0.28))
	_m = Transform2D(Vector2(face * BODY.x, 0), Vector2(0, BODY.y), Vector2.ZERO)
	if hat == "h_wings" and _hat:
		var g := 1.0 + sin(t * 5.0) * 0.08
		draw_set_transform_matrix(_m)
		draw_texture_rect(_hat, Rect2(sh.x - 58 * g, sh.y - 22, 116 * g, 68), false)
	var sway := sin(t * (9.0 if anim == "run" else 2.2)) * 0.05 + (0.32 if anim == "run" else (0.2 if anim == "jump" else 0.0))
	_part("cape", sh + Vector2(-3, 2), sway, f)
	_limb("uarm", "farm", sh + Vector2(-11, 9), hl, 15, 17, 1, back)
	_limb("thigh", "shin", hip + Vector2(-6, 0), fl, 17, 20.5, -1, back, true)
	_limb("thigh", "shin", hip + Vector2(6, 0), fr, 17, 20.5, -1, f, true)
	_part("skirt", hip + Vector2(0, -2), -sway * 0.3, f, Vector2(1.0, 1.0))
	_part("torso", sh, atan2(-lean * 0.75, 37) * 0.8, f)
	var hh: float = H[0]
	var hw := hh * _head.get_width() / float(_head.get_height())
	draw_set_transform_matrix(_m * Transform2D(tilt, sh + Vector2(2, -1)) * Transform2D(Vector2((-HEAD if H[1] else HEAD) / BODY.x, 0), Vector2(0, HEAD / BODY.y), Vector2.ZERO))
	draw_texture_rect(_head, Rect2(-hw / 2, -hh + 9, hw, hh), false, f)
	if hat == "h_crown" and _hat:
		draw_texture_rect(_hat, Rect2(-20, -hh - 12, 42, 29), false)
	if pie > 0.0:
		var c := Vector2(3, -hh * 0.36)
		draw_circle(c, 19, Color("#fff6e0"))
		for i in 6: draw_circle(c + Vector2.from_angle(i * 1.05) * 17, 8, Color("#fff6e0"))
		draw_circle(c - Vector2(0, 6), 5, Color("#e8324a"))
	if hat != "h_crown":
		var k: float = H[3] * hw / 74.0
		var hp := Vector2(2, -1) + Vector2(1, -(H[2] - 2) * HEAD / BODY.y).rotated(tilt)
		_part("hat", sh + hp, tilt, f, Vector2(k * HEAD / BODY.x, k * HEAD / BODY.y))
	if weapon != "":
		draw_set_transform_matrix(_m * Transform2D(wa, hr))
		draw_texture_rect(_wt, Rect2(-GRIP, Vector2(110, 44)), false, f)
		if gun and atk > 0.72 and Game.ITEMS[weapon].kind == "gun":
			var tip: float = Game.ITEMS[weapon].tip
			draw_circle(Vector2(tip + 8, -3), 15, Color(1, 0.7, 0.2, 0.5))
			draw_colored_polygon(PackedVector2Array([Vector2(tip, -12), Vector2(tip + 30, -3), Vector2(tip, 6), Vector2(tip + 7, -3)]), Color("#fff3b0"))
	_limb("uarm", "farm", sh + Vector2(10, 10), hr, 15, 17, 1, f, true)
	if talk > 0.04:
		draw_set_transform_matrix(Transform2D(Vector2(face, 0), Vector2(0, 1), Vector2.ZERO))
		for i in 3: draw_arc(Vector2(22, -106), 9 + i * 8, -0.7, 0.7, 10, Color(0.45, 1, 0.6, clampf(talk * 2.4 - i * 0.45, 0, 1)), 3.5, true)
	if anim == "heart":
		draw_set_transform(Vector2(face * 9, -80 + sin(t * 6) * 3), 0, Vector2.ONE * (1.0 + sin(t * 6) * 0.12))
		draw_colored_polygon(heart_shape(13), Color("#ff4f8e"))
	draw_set_transform(Vector2.ZERO)

static func heart_shape(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(Vector2(16 * pow(sin(a), 3), -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a))) * r / 16.0)
	return pts
