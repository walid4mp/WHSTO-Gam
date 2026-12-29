class_name Figure
extends RefCounted
## One 3D person: a skeleton, the parts of an outfit, and a pose solved every frame.
## Poses are given in metres. "Screen" space: x to the right, y up, z towards the viewer.

const HEAD := 1.12
const FINGERS := ["index", "middle", "ring", "pinky"]

var node := Node3D.new()
var sk: Skeleton3D
var kit: Dictionary
var pid := "hero"
var g := "m"
var cell := -1
var zoom := 1.0
var weapon_at := Vector2.ZERO        # where the weapon hand is, screen metres
var head_at := Vector2.ZERO
var _w: MeshInstance3D
var _face: Array = []
var _em: Array = []
var _flip := false
var _B: Array = []                   # global bases of the bones
var _P: Array = []                   # global positions
var _grip := [-1.0, -1.0]
var _look := ""

func _init(id: String) -> void:
	pid = id
	g = Cast.people[id].g
	kit = Cast.kit(g)
	sk = Skeleton3D.new()
	for n: String in kit.names: sk.add_bone(n)
	for i in kit.names.size():
		sk.set_bone_parent(i, kit.par[i])
		sk.set_bone_rest(i, kit.loc[i])
	sk.reset_bone_poses()
	sk.set_bone_pose_scale(kit.idx["head"], Vector3.ONE * HEAD)
	node.add_child(sk)
	_B.resize(kit.par.size())
	_P.resize(kit.par.size())
	for i in kit.par.size():
		_B[i] = kit.glo[i].basis
		_P[i] = kit.glo[i].origin

func free_all() -> void:
	if is_instance_valid(Cast): Cast.leave(self)
	if is_instance_valid(node): node.queue_free()

func _add(part: String, mat: Material) -> MeshInstance3D:
	if not kit.mesh.has(part): return null
	var m := MeshInstance3D.new()
	m.mesh = kit.mesh[part]
	m.skin = kit.skin[part]
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-2, -1, -2), Vector3(4, 5, 4))
	sk.add_child(m)
	m.skeleton = NodePath("..")
	return m

## look: a key of looks.json. extra: hat id from the shop.
func dress(look: String, extra := "") -> void:
	if _look == look + extra: return
	_look = look + extra
	for c in sk.get_children():
		sk.remove_child(c)
		c.queue_free()
	_face.clear()
	_em.clear()
	var L: Dictionary = Cast.looks[look]
	for q: Array in L.parts:
		var m := _add(q[0], Cast.material(q[1], q[2], g, pid if q[1] == "skin" else "", _flip and q[1].begins_with("em:")))
		if m and q[1].begins_with("em:"): _em.append([m, q[1], q[2]])
	if extra == "h_crown":
		_add("crown", Cast.material("gold", "#ffc83a"))
		_add("jewels", Cast.material("glow", "#e02a48"))
	elif extra == "h_wings":
		_add("featherwings", Cast.material("feather", "#ffffff"))
	_face.append(_add(pid + "_head", Cast.material("skin", "#ffffff", g, pid)))
	_add(pid + "_eyes", Cast.material("face", "eye_" + Cast.people[pid].eye))
	_face.append(_add(pid + "_brow", Cast.material("face", "brow_" + pid)))
	_face.append(_add(pid + "_lash", Cast.material("face", "lash_" + ("01" if g == "m" else "04"))))
	var h: String = L.hair
	if h == "none" or h == "capt": h = "capt" if g == "f" else "under"
	if not kit.mesh.has(pid + "_" + h): h = "hair"
	_add(pid + "_" + h, Cast.material("hair", h + "_" + pid))

func set_weapon(t: Texture2D) -> void:
	if t == null:
		if _w: _w.queue_free()
		_w = null
		return
	if _w == null:
		_w = MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(110, 44) * 0.0128
		q.center_offset = Vector3((55 - 30) * 0.0128, 0, 0)
		_w.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_w.material_override = m
		node.add_child(_w)
	(_w.material_override as StandardMaterial3D).albedo_texture = t

## Letters on clothes stay readable when the picture is mirrored.
func mirror(on: bool) -> void:
	if on == _flip: return
	_flip = on
	for q in _em: q[0].material_override = Cast.material(q[1], q[2], g, "", on)

func mood(smile: float, blink: float, open: float) -> void:
	for m: MeshInstance3D in _face:
		if m == null or m.get_blend_shape_count() < 3: continue
		m.set_blend_shape_value(m.find_blend_shape_by_name("smile"), smile)
		m.set_blend_shape_value(m.find_blend_shape_by_name("blink"), blink)
		m.set_blend_shape_value(m.find_blend_shape_by_name("open"), open)

static func arc(a: Vector3, b: Vector3) -> Basis:
	var x := a.normalized()
	var y := b.normalized()
	var d := x.dot(y)
	if d > 0.99999: return Basis.IDENTITY
	if d < -0.9999: return Basis(Vector3.UP if absf(x.y) < 0.9 else Vector3.RIGHT, PI)
	return Basis(x.cross(y).normalized(), acos(clampf(d, -1, 1)))

func _bone(n: String, turn := Basis.IDENTITY) -> void:
	var i: int = kit.idx[n]
	var p: int = kit.par[i]
	_P[i] = _P[p] + _B[p] * kit.loc[i].origin
	_put(i, turn * _B[p] * kit.loc[i].basis)

func _put(i: int, b: Basis) -> void:
	_B[i] = b
	sk.set_bone_pose_rotation(i, (_B[kit.par[i]].inverse() * b).get_rotation_quaternion())

func _reach(a: String, b: String, c: String, target: Vector3, pole: Vector3) -> void:
	var ia: int = kit.idx[a]
	var ib: int = kit.idx[b]
	var ic: int = kit.idx[c]
	var pa: int = kit.par[ia]
	var A: Vector3 = _P[pa] + _B[pa] * kit.loc[ia].origin
	_P[ia] = A
	var l1: float = kit.loc[ib].origin.length()
	var l2: float = kit.loc[ic].origin.length()
	var v := target - A
	var d := clampf(v.length(), absf(l1 - l2) + 0.03, (l1 + l2) * 0.995)
	var dir := v.normalized()
	var side := (pole - dir * pole.dot(dir)).normalized()
	var ca := clampf((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1)
	var E := A + (dir * ca + side * sqrt(1 - ca * ca)) * l1
	var W := A + dir * d
	var ba: Basis = _B[pa] * kit.loc[ia].basis
	_put(ia, arc(ba * kit.loc[ib].origin, E - A) * ba)
	_P[ib] = E
	var bb: Basis = _B[ia] * kit.loc[ib].basis
	_put(ib, arc(bb * kit.loc[ic].origin, W - E) * bb)
	_P[ic] = W

## p: yaw, hip (offset), lean, twist, bend, tilt, look, hands/feet (screen metres), foot pitch, cape, wings
func pose(p: Dictionary) -> void:
	var yaw: float = p.yaw
	var R := Basis(Vector3.UP, yaw)
	var inv := R.inverse()
	var sz := inv * Vector3(0, 0, 1)          # the screen axis in body space
	sk.basis = R
	var ip: int = kit.idx["pelvis"]
	var root: int = kit.par[ip]
	var off: Vector3 = inv * (p.hip as Vector3)
	_P[ip] = kit.glo[ip].origin + off
	_B[ip] = Basis(sz, -p.lean * 0.25) * Basis(Vector3.UP, -p.twist * 0.7) * kit.glo[ip].basis
	sk.set_bone_pose_position(ip, _B[root].inverse() * (_P[ip] - _P[root]))
	sk.set_bone_pose_rotation(ip, (_B[root].inverse() * _B[ip]).get_rotation_quaternion())
	var st := Basis(sz, -p.lean * 0.35) * Basis(Vector3.UP, p.twist * 0.6) * Basis(Vector3.RIGHT, p.bend / 3.0)
	_bone("spine_01", st)
	_bone("spine_02", st)
	_bone("spine_03", st)
	_bone("neck_01", Basis(sz, -p.tilt * 0.4))
	var hb: Basis = Basis(sz, -p.tilt) * Basis(Vector3.UP, p.look) * Basis(Vector3.RIGHT, p.nod) * kit.glo[kit.idx["head"]].basis
	var ih: int = kit.idx["head"]
	var ipn: int = kit.par[ih]
	_P[ih] = _P[ipn] + _B[ipn] * kit.loc[ih].origin
	_put(ih, hb)
	var hp: Vector3 = R * (_P[ih] + hb * (kit.glo[ih].basis.inverse() * Vector3(0, 0.05, 0.12)))
	head_at = Vector2(hp.x, hp.y)
	for s in 2:
		var S: String = ["r", "l"][s]
		var sd := -1.0 if s == 0 else 1.0
		_bone("clavicle_" + S, Basis(sz, (0.22 if (R * Vector3(sd, 0, 0)).x > 0 else -0.22) * clampf((p.hand[s].y - 1.35) * 2.0, 0, 1)))
		_reach("upperarm_" + S, "lowerarm_" + S, "hand_" + S, inv * p.hand[s], Vector3(sd * p.elbow, -0.75, -0.65))
		_bone("hand_" + S)
		_reach("thigh_" + S, "calf_" + S, "foot_" + S, inv * p.foot[s] + Vector3(0, 0.075, 0), Vector3(sd * 0.16, 0.1, 1))
		_put(kit.idx["foot_" + S], Basis(Vector3.UP, sd * 0.16) * Basis(Vector3.RIGHT, p.pitch[s]) * kit.glo[kit.idx["foot_" + S]].basis)
		_fingers(s, S, p.grip[s])
	for i in 4: sk.set_bone_pose_rotation(kit.idx["cape_%d" % (i + 1)], _local("cape_%d" % (i + 1), Vector3.RIGHT, p.cape * [0.55, 0.3, 0.2, 0.15][i] + sin(p.t * (9.0 if p.cape > 0.3 else 1.8) - i * 0.9) * (0.10 if p.cape > 0.3 else 0.025)))
	for s in 2: sk.set_bone_pose_rotation(kit.idx["wing_" + ["r", "l"][s]], _local("wing_" + ["r", "l"][s], Vector3.UP, (1 if s == 1 else -1) * (0.45 + sin(p.t * 2.6) * 0.16 + p.cape * 0.4)))
	if _w:
		var ii: int = kit.idx["hand_r"]
		var im: int = kit.idx["middle_01_r"]
		var h: Vector3 = R * (_P[ii] + _B[ii] * kit.loc[im].origin * 0.85)
		weapon_at = Vector2(h.x, h.y)
		_w.position = h + Vector3(0, 0, 0.02)
		_w.rotation = Vector3(0, 0, -p.wa)

func _local(n: String, axis: Vector3, a: float) -> Quaternion:
	var i: int = kit.idx[n]
	var gp: Basis = kit.glo[kit.par[i]].basis
	return ((gp.inverse() * Basis(axis, a) * gp) * kit.loc[i].basis).get_rotation_quaternion()

func _fingers(s: int, S: String, k: float) -> void:
	if absf(_grip[s] - k) < 0.01: return
	_grip[s] = k
	var G: Array = kit.glo
	var ax: Vector3 = (G[kit.idx["pinky_01_" + S]].origin - G[kit.idx["index_01_" + S]].origin).normalized() * (1 if s == 0 else -1)
	for f: String in FINGERS:
		for j in 3: sk.set_bone_pose_rotation(kit.idx["%s_0%d_%s" % [f, j + 1, S]], _local("%s_0%d_%s" % [f, j + 1, S], ax, k * [1.15, 1.35, 0.9][j]))
	for j in 2: sk.set_bone_pose_rotation(kit.idx["thumb_0%d_%s" % [j + 2, S]], _local("thumb_0%d_%s" % [j + 2, S], ax, k * 0.6))
