extends Node
## The 3D people of the game. Every visible Actor owns one figure on a shared stage;
## the stage is rendered once per frame into one texture and each Actor draws its own cell of it.

const DIR := "res://assets/people/"
const PX := 76.0            # pixels of the 2D world per metre
const CELL := 3.4           # metres per cell
const FLOOR := 0.25         # metres below the feet
const LIMIT := 2048

var looks := {}
var people := {}
var kits := {}
var figs: Array = []        # Figure or null, one per cell
var vp: SubViewport
var cam: Camera3D
var mats := {}
var cols := 1
var rows := 1
var cell := 512
var _tick := 0

func _ready() -> void:
	process_priority = 100
	looks = JSON.parse_string(FileAccess.get_file_as_string(DIR + "looks.json"))
	people = JSON.parse_string(FileAccess.get_file_as_string(DIR + "people.json"))
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.size = Vector2i(512, 512)
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	vp.positional_shadow_atlas_size = 0
	add_child(vp)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.1
	cam.far = 20.0
	vp.add_child(cam)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("#dfe9ff")
	sm.sky_horizon_color = Color("#8d95b8")
	sm.ground_horizon_color = Color("#6b6a86")
	sm.ground_bottom_color = Color("#2a2638")
	sm.sun_angle_max = 0.0
	env.sky = Sky.new()
	env.sky.sky_material = sm
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#aab4d8")
	env.ambient_light_energy = 0.55
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 1.14
	cam.environment = env
	_sun(Vector3(-38, -52, 0), Color("#fff0dc"), 1.45)      # key, from the front left
	_sun(Vector3(-22, 140, 0), Color("#a9c4ff"), 1.7)       # rim, from behind
	_sun(Vector3(-5, 50, 0), Color("#ffd9e2"), 0.22)        # fill

func _sun(r: Vector3, c: Color, e: float) -> void:
	var l := DirectionalLight3D.new()
	l.rotation_degrees = r
	l.light_color = c
	l.light_energy = e
	vp.add_child(l)

func kit(g: String) -> Dictionary:
	if kits.has(g): return kits[g]
	var root: Node = load(DIR + "kit_%s.glb" % g).instantiate()
	var sk: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	var k := {"mesh": {}, "skin": {}, "idx": {}, "names": [], "par": [], "loc": [], "glo": []}
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		k.mesh[String(m.name)] = m.mesh
		k.skin[String(m.name)] = m.skin
	for i in sk.get_bone_count():
		k.idx[sk.get_bone_name(i)] = i
		k.names.append(sk.get_bone_name(i))
		k.par.append(sk.get_bone_parent(i))
		k.loc.append(sk.get_bone_rest(i))
		k.glo.append(sk.get_bone_global_rest(i))
	root.free()
	kits[g] = k
	return k

func tex(n: String) -> Texture2D:
	return load(DIR + n + ".webp") if ResourceLoader.exists(DIR + n + ".webp") else null

func material(kind: String, col: String, g := "m", pid := "", flip := false) -> StandardMaterial3D:
	var key := kind + col + (g if kind == "map:tee" else "") + pid + ("f" if flip else "")
	if mats.has(key): return mats[key]
	var m := StandardMaterial3D.new()
	mats[key] = m
	var c := Color(col) if col.begins_with("#") else Color.WHITE
	m.albedo_color = c
	m.roughness = 0.8
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var nt := ""
	var ns := 0.6
	match kind:
		"skin":
			m.albedo_texture = tex("skin_" + pid)
			m.roughness = 0.55
			m.rim_enabled = true
			m.rim = 0.25
			m.rim_tint = 0.6
		"hair":
			m.albedo_texture = tex(col)
			m.albedo_color = Color(1.15, 1.15, 1.15)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.4
			m.roughness = 0.5
		"face":
			m.albedo_texture = tex(col)
			m.albedo_color = Color.WHITE
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR if col.begins_with("eye") else BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.15 if col.begins_with("eye") else 0.9
		"cloth", "knit", "fur", "leather", "scale", "bone", "feather", "stars":
			var tn: String = {"bone": "leather", "feather": "fur", "stars": "cloth"}.get(kind, kind)
			m.albedo_texture = tex("a_" + tn)
			m.albedo_color = c.lightened(0.06)
			nt = "d_" + tn
			m.roughness = {"cloth": 0.85, "knit": 0.95, "fur": 1.0, "leather": 0.5, "scale": 0.4, "bone": 0.4, "feather": 0.95, "stars": 0.6}[kind]
			if kind == "stars":
				m.emission_enabled = true
				m.emission = c
				m.emission_energy_multiplier = 0.35
		"metal", "gold", "paint":
			m.albedo_texture = tex("a_metal")
			m.albedo_color = Color("#f0b544") if kind == "gold" else c.lightened(0.14)
			m.metallic = 0.85 if kind != "paint" else 0.2
			m.metallic_specular = 0.7
			m.roughness = {"metal": 0.36, "gold": 0.3, "paint": 0.2}[kind]
			nt = "d_metal"
			ns = 0.3
		"glow":
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = c.lightened(0.25)
		"glass", "ice":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_BACK
			m.albedo_color = Color(c, 0.85 if col == "#20304a" else (0.8 if kind == "ice" else 0.16))
			m.roughness = 0.08
			m.metallic_specular = 1.0
		"lens":
			m.roughness = 0.15
		"stripes":
			m.albedo_texture = tex("t_stripes")
			m.albedo_color = Color.WHITE
		_:
			if kind.begins_with("em:"):
				m.albedo_texture = tex("em_" + kind.substr(3))
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				if flip:
					m.uv1_scale = Vector3(-1, 1, 1)
					m.uv1_offset = Vector3(1, 0, 0)
			else:
				var n := kind.substr(4)
				if n == "tee": n += g
				m.albedo_texture = tex("c_" + n)
				m.albedo_color = c.lightened(0.1)
				nt = "n_" + n
				ns = 1.0
				if n in ["boots", "oxfords"]: m.roughness = 0.5
	var nx := tex(nt) if nt != "" else null
	if nx:
		m.normal_enabled = true
		m.normal_texture = nx
		m.normal_scale = ns
	return m

func enter(f) -> void:
	if f in figs: return
	var i := figs.find(null)
	if i < 0:
		figs.append(f)
	else:
		figs[i] = f
	vp.add_child(f.node)

func leave(f) -> void:
	var i := figs.find(f)
	if i < 0: return
	figs[i] = null
	vp.remove_child(f.node)
	while not figs.is_empty() and figs[-1] == null: figs.pop_back()

## Runs after all actors: lays out the cells and asks for one picture.
func _process(_d: float) -> void:
	var n := figs.size()
	if n == 0:
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	cols = ceili(sqrt(n))
	rows = ceili(n / float(cols))
	var need := 0.0
	for f in figs:
		if f: need = maxf(need, f.zoom)
	var low: bool = Game.s.get("settings", {}).get("low3d", false)
	var want := clampf(need * PX * CELL * (0.8 if low else 1.15), 192, 1400)
	var size := mini(int(ceilf(want / 64.0)) * 64, LIMIT / cols)
	if size > cell or size < cell * 0.7 or cell * cols > LIMIT: cell = size
	var sz := Vector2i(cols * cell, rows * cell)
	if vp.size != sz: vp.size = sz
	cam.size = rows * CELL
	cam.position = Vector3(cols * CELL / 2.0, -rows * CELL / 2.0, 8)
	for i in n:
		if figs[i]:
			figs[i].cell = i
			figs[i].node.position = Vector3((i % cols + 0.5) * CELL, -(i / cols + 1) * CELL + FLOOR, 0)
	vp.msaa_3d = Viewport.MSAA_2X if low else Viewport.MSAA_4X
	_tick += 1
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE if not low or _tick % 2 == 0 else SubViewport.UPDATE_DISABLED

## Part of the stage texture that shows figure i, in pixels.
func region(i: int) -> Rect2:
	return Rect2((i % cols) * cell, (i / cols) * cell, cell, cell)
