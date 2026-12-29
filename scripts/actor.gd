class_name Actor
extends Node2D
## Animated 2D character: an illustrated head on a drawn, jointed body.
## The origin is between the feet; the figure is about 126 px tall.

const DARK := Color("#17122e")
const LOOK := {
	"hero": ["#20263f", "#2f6bff", "#1a1c2c", "#f2b48c", false, 66], "sara": ["#ff6fb0", "#ffd0e6", "#2f5aa8", "#ffd0b0", false, 74],
	"zaki": ["#3a4a8c", "#22305f", "#2a2f4a", "#f2b48c", false, 64], "reem": ["#f4f0ff", "#ffc83a", "#7a4bd0", "#ffd0b0", false, 72],
	"khaled": ["#1f5c78", "#ffc83a", "#3b3247", "#e8a878", true, 68], "nini": ["#23233c", "#3aa0ff", "#4a3a78", "#ffd8bd", true, 68],
	"warrior": ["#20263f", "#2f6bff", "#1a1c2c", "#f2b48c", false, 66], "archer": ["#2f8a3e", "#c79a4a", "#1f4a2c", "#e8a878", false, 64],
	"mage": ["#5a2bb8", "#ffc83a", "#3a1a80", "#f5c4b4", false, 64], "rogue": ["#33293f", "#d8322f", "#1e1a2a", "#d9a184", false, 64],
}
const WEAPON := {"warrior": "sword", "archer": "bow", "mage": "staff", "rogue": "dagger"}

var who := "hero"
var anim := "idle"
var face := 1
var t := 0.0
var atk := 0.0            # 1 -> 0 while an attack plays
var weapon := ""
var outfit := ""
var hat := ""
var flash := 0.0
var pie := 0.0
var speed := 1.0
var _head: Texture2D
var _hat: Texture2D

static func make(id: String, armed := false) -> Actor:
	var a := Actor.new()
	a.who = id
	a._head = load("res://assets/heads/%s.png" % head_id(id))
	if armed:
		a.weapon = WEAPON.get(id, "sword")
	a.t = randf() * 5.0
	return a

## The warrior is the hero on the title art, so they share one face.
static func head_id(id: String) -> String:
	return "hero" if id == "warrior" else id

static func player(armed := false) -> Actor:
	var a := make(Game.s.cls, armed)
	a.dress(Game.s.outfit, Game.s.hat)
	return a

func dress(o: String, h: String) -> void:
	outfit = o
	hat = h
	_hat = load("res://assets/art/%s.png" % Game.ITEMS[h].art) if Game.ITEMS[h].has("art") else null

func _process(d: float) -> void:
	t += d * speed
	atk = maxf(0.0, atk - d * 4.5)
	flash = maxf(0.0, flash - d * 5.0)
	pie = maxf(0.0, pie - d)
	queue_redraw()

func _limb(a: Vector2, b: Vector2, c: Vector2, w: float, col: Color, tip: Color, tip_r: float) -> void:
	for pass_i in 2:
		var ww := w + 6.0 if pass_i == 0 else w
		var cc := DARK if pass_i == 0 else col
		draw_line(a, b, cc, ww, true)
		draw_line(b, c, cc, ww, true)
		draw_circle(a, ww / 2, cc)
		draw_circle(b, ww / 2, cc)
		draw_circle(c, tip_r + (3.0 if pass_i == 0 else 0.0), DARK if pass_i == 0 else tip)

func _draw() -> void:
	var L: Array = LOOK[who]
	var jacket := Color(L[0]); var trim := Color(L[1]); var pants := Color(L[2]); var skin := Color(L[3])
	if outfit != "" and not Game.ITEMS[outfit].tint.is_empty():
		var ti: Array = Game.ITEMS[outfit].tint
		jacket = Color(ti[0]); trim = Color(ti[1]); pants = Color(ti[2])
	if flash > 0.0:
		jacket = jacket.lerp(Color.WHITE, flash); pants = pants.lerp(Color.WHITE, flash)
	var bob := sin(t * 3.0) * 1.2
	var tilt := 0.0
	var lean := 0.0
	var hip := Vector2(0, -36)
	var fl := Vector2(-9, 0); var fr := Vector2(9, 0)
	var hl := Vector2(-20, -40); var hr := Vector2(20, -40)  # hands (back, front)
	var p := t * 12.0
	match anim:
		"run":
			fl = Vector2(sin(p) * 20, -maxf(0, cos(p)) * 13); fr = Vector2(-sin(p) * 20, -maxf(0, -cos(p)) * 13)
			hl = Vector2(-sin(p) * 19 - 4, -45); hr = Vector2(sin(p) * 19 + 8, -45)
			bob = -absf(sin(p)) * 4; lean = 5
		"jump":
			fl = Vector2(-13, -12); fr = Vector2(13, -5); hl = Vector2(-26, -74); hr = Vector2(27, -70)
		"dance", "cheer":
			var q := t * 7.0
			bob = -absf(sin(q)) * 7; lean = sin(q) * 6; tilt = sin(q) * 0.13
			hl = Vector2(-26 + sin(q) * 8, -88 + cos(q) * 13); hr = Vector2(26 + sin(q) * 8, -88 - cos(q) * 13)
			fl.x -= 4 + sin(q) * 4; fr.y = -maxf(0, sin(q)) * 10
		"d_wave":
			var q := t * 5.0
			hl = Vector2(-34, -58 + sin(q) * 20); hr = Vector2(34, -58 + sin(q + 1.8) * 20); lean = sin(q) * 8; tilt = sin(q) * 0.1
		"d_robot":
			var k := floorf(t * 4.0)
			hl = Vector2(-30, -82) if int(k) % 2 == 0 else Vector2(-30, -32); hr = Vector2(30, -32) if int(k) % 2 == 0 else Vector2(30, -82)
			tilt = 0.16 if int(k) % 4 < 2 else -0.16
		"wave":
			hr = Vector2(30 + sin(t * 14.0) * 7, -98)
		"laugh":
			bob = sin(t * 24.0) * 2.5; tilt = -0.12; hl = Vector2(-10, -46); hr = Vector2(12, -46)
		"heart":
			hl = Vector2(-8, -60); hr = Vector2(8, -60)
		"slip":
			tilt = 0.25; fl = Vector2(-18, -14); fr = Vector2(24, -22); hl = Vector2(-32, -70); hr = Vector2(32, -84); lean = -8
		"thumb":
			hr = Vector2(28, -66)
	if atk > 0.0:
		var k := 1.0 - atk
		hr = Vector2(cos(lerpf(-1.9, 0.9, k)), sin(lerpf(-1.9, 0.9, k))) * 31 + Vector2(8, -58)
		lean += 5
	hip += Vector2(lean * 0.3, bob); var sh := Vector2(lean, -62 + bob)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.24))
	draw_circle(Vector2.ZERO, 26, Color(0, 0, 0, 0.28))
	draw_set_transform(Vector2.ZERO, 0, Vector2(face, 1))
	if hat == "h_wings" and _hat:
		var f := 1.0 + sin(t * 5.0) * 0.08
		draw_texture_rect(_hat, Rect2(sh.x - 56 * f, sh.y - 26, 112 * f, 66), false)
	_limb(sh + Vector2(-12, 2), (sh + Vector2(-12, 2) + hl) / 2 + Vector2(-5, 3), hl, 10, jacket.darkened(0.25), skin.darkened(0.1), 5.5)
	_limb(hip + Vector2(-7, 0), (hip + fl) / 2 + Vector2(0 if anim != "run" else 5, 0), fl + Vector2(0, -5), 12, pants.darkened(0.2), DARK.lightened(0.15), 7)
	_limb(hip + Vector2(7, 0), (hip + fr) / 2 + Vector2(2 if anim != "run" else 6, 0), fr + Vector2(0, -5), 12, pants, DARK.lightened(0.22), 7)
	var body := PackedVector2Array([sh + Vector2(-17, -4), sh + Vector2(17, -4), hip + Vector2(15, 4), hip + Vector2(-15, 4)])
	var out := body.duplicate(); out.append(body[0])
	draw_polyline(out, DARK, 9, true)
	draw_colored_polygon(body, jacket)
	draw_colored_polygon(PackedVector2Array([sh + Vector2(-2, -4), sh + Vector2(10, -4), hip + Vector2(7, 4), hip + Vector2(1, 4)]), trim)
	draw_line(hip + Vector2(-15, 1), hip + Vector2(15, 1), trim.darkened(0.45), 5)
	var hh: float = L[5]
	var hw := hh * _head.get_width() / float(_head.get_height())
	var hc := sh + Vector2(1, -2)
	draw_set_transform(Vector2(hc.x * face, hc.y), tilt * face, Vector2(face * (-1 if L[4] else 1), 1))
	draw_texture_rect(_head, Rect2(-hw / 2, -hh + 6, hw, hh), false, Color(1, 1, 1).lerp(Color(1.6, 1.3, 1.3), flash))
	if hat == "h_crown" and _hat:
		draw_texture_rect(_hat, Rect2(-19, -hh - 15, 40, 28), false)
	if pie > 0.0:
		draw_circle(Vector2(3, -hh * 0.36), 19, Color("#fff6e0"))
		for i in 6:
			draw_circle(Vector2(3, -hh * 0.36) + Vector2.from_angle(i * 1.05) * 17, 8, Color("#fff6e0"))
		draw_circle(Vector2(3, -hh * 0.36 - 6), 5, Color("#e8324a"))
	draw_set_transform(Vector2.ZERO, 0, Vector2(face, 1))
	if weapon != "":
		var ang := lerpf(-2.1, 0.75, 1.0 - atk) if atk > 0.0 else -1.05
		_weapon(hr, Vector2.from_angle(ang))
	_limb(sh + Vector2(12, 2), (sh + Vector2(12, 2) + hr) / 2 + Vector2(4, 4), hr, 10, jacket.lightened(0.08), skin, 6)
	if anim == "heart":
		draw_set_transform(Vector2(0, -64 + sin(t * 6) * 3), 0, Vector2(1, 1) * (1.0 + sin(t * 6) * 0.12))
		draw_colored_polygon(heart_shape(13), Color("#ff4f8e"))
	draw_set_transform(Vector2.ZERO)

func _weapon(h: Vector2, d: Vector2) -> void:
	var n := d.orthogonal()
	match weapon:
		"sword", "dagger":
			var l := 52.0 if weapon == "sword" else 28.0
			draw_line(h - d * 9, h + d * (l + 3), DARK, 11)
			draw_line(h + d * 6, h + d * l, Color("#dfe9ff"), 6)
			draw_line(h + d * 6 + n, h + d * l + n, Color("#9db4e8"), 2)
			draw_line(h + d * 6 - n * 9, h + d * 6 + n * 9, Color("#ffb52e"), 5)
		"bow":
			var c := h + d.rotated(0.9) * 4
			draw_arc(c, 27, -1.3, 1.3, 14, DARK, 8)
			draw_arc(c, 27, -1.3, 1.3, 14, Color("#b5793a"), 4)
			draw_line(c + Vector2.from_angle(-1.3) * 27, c + Vector2.from_angle(1.3) * 27, Color.WHITE, 1.5)
		"staff":
			draw_line(h - d * 28, h + d * 34, DARK, 9)
			draw_line(h - d * 28, h + d * 34, Color("#c79a4a"), 4)
			draw_circle(h + d * 40, 11, DARK)
			draw_circle(h + d * 40, 8, Color("#b77bff").lerp(Color.WHITE, 0.3 + 0.3 * sin(t * 6)))

static func heart_shape(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(Vector2(16 * pow(sin(a), 3), -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a))) * r / 16.0)
	return pts
