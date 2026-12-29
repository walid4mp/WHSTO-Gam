extends Node
## Presses every button on every screen, one at a time, and in the dialogs they open.
## Run: godot --headless --path . --fixed-fps 60 res://tests/buttons.tscn

const SKIP := ["log-out"]
var n := 0

func _ready() -> void:
	get_parent().remove_child.call_deferred(self)
	await get_tree().process_frame
	Game.get_tree().root.add_child.call_deferred(self)
	await tree_entered
	var jobs := [["login", {}], ["character_select", {}], ["main_menu", {}], ["world_map", {}], ["lobby", {}], ["friends", {}], ["chat", {"id": "sara"}], ["chat", {"id": "group"}], ["love", {}], ["love", {"p": 1}], ["store", {}], ["inventory", {}], ["profile", {}], ["settings", {}], ["events", {}], ["minigames", {}], ["place", {"id": "plaza"}], ["place", {"id": "house"}], ["date", {"id": "garden", "p": 1}], ["adventure", {"region": "forest", "stage": 1}]]
	jobs += [["world_map", {"tab": 1}], ["world_map", {"tab": 2}], ["store", {"tab": 1}], ["store", {"tab": 2}], ["store", {"tab": 4}], ["adventure", {"region": "city", "war": true}]]
	jobs += [["store", {"tab": 3}], ["wheel", {}], ["missions", {}], ["gems", {}], ["random", {}], ["room", {}], ["place", {"id": "party"}], ["store", {"tab": 4, "p": 1}]]
	jobs += [["world_map", {"page": 1}], ["quests", {}], ["gift", {}], ["gems", {"ad": 1}], ["wheel", {"ad": 0}], ["adventure", {"region": "space", "stage": 1}]]
	# Optional: "-- part parts" runs one share of the screens.
	var a := OS.get_cmdline_user_args()
	if a.size() > 1:
		var mine := []
		for q in jobs.size():
			if q % int(a[1]) == int(a[0]): mine.append(jobs[q])
		jobs = mine
	for j in jobs:
		var i := 0
		while true:
			_reset(j[1].has("p"))
			Ads.fake = j[1].get("ad", -1)
			if Ads.fake >= 0: Game.s.wheel.day = Game.today()
			var sc := await _open(j[0], j[1])
			var b := _buttons(sc)
			if i >= b.size(): break
			var t: String = b[i].text
			n += 1
			b[i].pressed.emit()
			for k in 4: await get_tree().process_frame
			var now := get_tree().current_scene
			if now == sc:
				# A dialog or a tab may be open: press what it added too.
				var extra := _buttons(sc).size()
				for q in mini(extra, 14):
					var c := _buttons(sc)
					var pick: Button = c[c.size() - 1 - q] if q < c.size() else null
					if pick == null or get_tree().current_scene != sc or Nav._busy: break
					n += 1
					pick.pressed.emit()
					for k in 3: await get_tree().process_frame
			for k in 70: await get_tree().process_frame
			i += 1
		print("SCREEN %s: %d buttons" % [j[0], i])
	print("PRESSED ", n)
	Game.wipe()
	get_tree().quit()

func _reset(couple: bool) -> void:
	Game.s = Game._fresh()
	var s := Game.s
	s.name = "اختبار"; s.birth = 1995; s.coins = 5000
	s.friends = {"sara": 80, "khaled": 40}; s.requests = ["nini"]; s.party = ["khaled"]; s.best = "sara"
	s.inv.merge({"cake": 1, "h_crown": 1}); s.done = {"forest1": 1, "forest2": 1}
	s.blocked = ["reem"]; s.settings.romance = true; s.love.pref = "all"
	if couple: s.love.partner = "sara"

func _open(a: String, b: Dictionary) -> Screen:
	while Nav._busy: await get_tree().process_frame
	Nav.go(a, b)
	for i in 34: await get_tree().process_frame
	return get_tree().current_scene

func _buttons(x: Node) -> Array:
	var o := []
	for b in x.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion() and not (b.icon and SKIP.any(func(k): return b.icon.resource_path.contains(k))) and not b.text in ["خروج", "حذف نهائي"]: o.append(b)
	return o
