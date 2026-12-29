class_name Autopilot
extends RefCounted
## Plays a battle by itself: used by the AUTO button and by the tests.

static func drive(g, pad: Pad) -> void:
	var near = null
	for f in g.foes:
		if absf(f.position.y - g.pos.y) < 260 and not g.walled(g.pos.x, f.position.x) and (near == null or absf(f.position.x - g.pos.x) < absf(near.position.x - g.pos.x)): near = f
	pad.dir = 1.0
	if g.hp < g.mhp * 0.4: pad._fire("potion")
	if g.boss and near:
		var dx: float = near.position.x - g.pos.x
		pad.dir = signf(dx) if absf(dx) > 175 else (0.0 if absf(dx) > 120 else -signf(dx))
		for z in g.zones:
			if absf(z.x - g.pos.x) < z.w + 40: pad.dir = signf(g.pos.x - z.x) if g.pos.x != z.x else 1.0
		for w in g.waves:
			if not w.has("ring") and absf(w.x - g.pos.x) < 95 and signf(w.v) == signf(g.pos.x - w.x) and g.on_floor: pad._fire("jump")
		if absf(dx) < 250 and g.zones.is_empty():
			g.pl.face = 1 if dx > 0 else -1
			for k in ["star", "skill", "attack"]: pad._fire(k)
	elif near and absf(near.position.x - g.pos.x) < (300 if Game.ITEMS[g.wid].kind != "melee" else 100):
		g.pl.face = 1 if near.position.x > g.pos.x else -1
		pad.dir = 0.0
		for k in ["attack", "skill"]: pad._fire(k)
	elif g.kills < g.need and not g.journey and g.pos.x > g.length - 150 and near: pad.dir = signf(near.position.x - g.pos.x)
	elif g.war and near: pad.dir = signf(near.position.x - g.pos.x)
	elif g.boss == null and not g.war: _maze(g, pad)
	if g.war or g.boss:
		for q in g.eshots:
			if g.on_floor and absf(q.p.x - g.pos.x) < 110 and signf(q.v.x) == signf(g.pos.x - q.p.x) and q.p.y > g.pos.y - 90: pad._fire("jump")
	else:
		for q in g.eshots:
			if q.k in ["ball", "dart"] and g.on_floor and absf(q.p.x - g.pos.x) < 125 and q.p.x > g.pos.x: pad._fire("jump")
		for t in g.traps:
			if t.k == "cage" and not t.open and g.pos.y > g.GY - 85 and absf(t.x - g.pos.x) < 105:
				pad.dir = 0.0
				pad._fire("attack")
	_traps(g, pad)
	if pad.dir == 0: return
	var ahead: float = g.pos.x + pad.dir * 46
	if g.on_floor:
		if g._floor_at(ahead, g.GY, g.GY) == INF: pad._fire("jump")
	elif g._floor_at(g.pos.x, g.GY, g.GY) == INF:
		var step = null                      # a moving or crumbling step to land on
		for i in g.plats.size():
			var r: Rect2 = g.plats[i]
			var dx: float = (r.get_center().x - g.pos.x) * pad.dir
			if g.pk[i].k in ["move", "crumble"] and dx > -40 and dx < 215 and g.pos.y < r.position.y and (g.jump_x < r.position.x - 14 or g.jump_x > r.end.x + 14): step = r
		if step != null:
			var off: float = step.get_center().x - g.pos.x
			pad.dir = 0.0 if absf(off) < 14 else signf(off)
		elif g.vel.y > 120: pad._fire("jump")

static func _maze(g, pad: Pad) -> void:
	for m in g.gates:
		if m.open or g.pos.x < m.x0 or g.pos.x > m.wall: continue
		var dx: float = m.doors[m.right] - g.pos.x
		pad.dir = 0.0 if absf(dx) < 24 else signf(dx)
		if absf(dx) < 24 and g.on_floor: g.enter_door(m, m.right)
		return

static func _traps(g, pad: Pad) -> void:
	for t in g.traps:
		var dx: float = (t.x - g.pos.x) * (pad.dir if pad.dir != 0 else float(g.pl.face))
		match t.k:
			"spikes":
				if g.on_floor and pad.dir != 0 and dx > 0 and dx < 100: pad._fire("jump")
				elif pad.dir == 0 and absf(t.x - g.pos.x) < 60: pad.dir = signf(g.pos.x - t.x) if g.pos.x != t.x else 1.0
			"saw":
				if g.on_floor and absf(t.x - g.pos.x) < 125 and signf(t.v) == signf(g.pos.x - t.x): pad._fire("jump")
				elif g.on_floor and dx > 0 and dx < 90: pad._fire("jump")
			"rock", "stal":
				if t.st in [1, 2] and absf(t.x - g.pos.x) < 75:
					pad.dir = signf(g.pos.x - t.x) if absf(g.pos.x - t.x) > 20 else float(g.pl.face)
					pad._fire("dash")
			"vent":
				if dx > 0 and dx < 95 and (g.flame_on(t) or g.flame_left(t) < 0.55): pad.dir = 0.0
				elif absf(t.x - g.pos.x) < 46 and pad.dir == 0: pad.dir = 1.0
