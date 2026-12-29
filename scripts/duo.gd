class_name Duo
extends RefCounted
## Dances for two. Friend dances start with x_, dances for a couple start with l_.

const GAP := {"x_five": 74.0, "x_mirror": 104.0, "x_train": 58.0, "x_spin": 62.0, "x_bump": 66.0, "l_hands": 58.0, "l_hug": 45.0, "l_kiss": 50.0, "l_waltz": 50.0}

## Places both dancers around the point c for the moment t.
static func pose(a: Actor, b: Actor, kind: String, c: Vector2, sc: float, t: float) -> void:
	var g: float = GAP[kind] * sc
	a.anim = kind
	b.anim = "l_blush" if kind == "l_kiss" else kind
	a.t = t
	b.t = t
	a.speed = 1.0
	b.speed = 1.0
	a.face = 1
	b.face = -1
	var x := 0.0
	match kind:
		"x_train":
			x = sin(t * 0.8) * (130.0 if sc > 0.9 else 24.0) * sc
			b.face = 1 if cos(t * 0.8) > 0 else -1
			a.face = b.face
			a.position = c + Vector2(x - g / 2 * a.face, 0)
			b.position = c + Vector2(x + g / 2 * a.face, 0)
			return
		"x_spin", "l_waltz":
			var q := t * (3.4 if kind == "x_spin" else 1.3)
			var k := cos(q)
			if absf(k) < 0.3: k = 0.3 * (1.0 if k >= 0 else -1.0)
			x = sin(t * 0.5) * (60.0 if kind == "l_waltz" else 0.0) * sc
			a.position = c + Vector2(x - g / 2 * k, sin(q) * 7 * sc)
			b.position = c + Vector2(x + g / 2 * k, -sin(q) * 7 * sc)
			a.face = 1 if k > 0 else -1
			b.face = -a.face
			return
		"x_bump":
			g += (1.0 - absf(sin(t * 6.0))) * 26 * sc
		"l_kiss":
			g -= smoothstep(0.0, 1.0, sin(t * 1.5) * 0.5 + 0.5) * 9 * sc
	a.position = c - Vector2(g / 2, 0)
	b.position = c + Vector2(g / 2, 0)

static func is_love(kind: String) -> bool:
	return kind.begins_with("l_")
