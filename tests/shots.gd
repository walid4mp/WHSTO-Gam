extends Node
## Opens every screen with a sample profile and saves screenshots.
## Run: godot --path . res://tests/shots.tscn -- <output folder> [screen ...]

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0] if a.size() > 0 else "user://shots"
	var only := a.slice(1)
	DirAccess.make_dir_recursive_absolute(out)
	get_parent().remove_child.call_deferred(self)
	await get_tree().process_frame
	Game.get_tree().root.add_child.call_deferred(self)
	await tree_entered
	Game.s = Game._fresh()
	var s := Game.s
	s.name = "وليد"; s.birth = 1998; s.coins = 2685; s.lvl = 5; s.xp = 120
	s.friends = {"sara": 72, "khaled": 40, "zaki": 25}; s.requests = ["nini"]; s.best = "khaled"; s.party = ["sara", "khaled"]
	s.inv.merge({"o_royal": 1, "h_crown": 1, "h_wings": 1, "d_robot": 1, "cake": 2}); s.hat = "h_crown"
	s.done = {"forest1": 3, "forest2": 2, "desert1": 1, "desert2": 1, "ice1": 1, "ice2": 2, "cave1": 1, "cave2": 1}
	s.achv = ["first", "social"]; s.settings.romance = true; s.love.pref = "all"
	var jobs := [["splash", {}], ["login", {}], ["character_select", {}], ["main_menu", {}], ["world_map", {}], ["lobby", {}], ["friends", {}], ["chat", {"id": "sara"}], ["chat", {"id": "group"}, "chat_group"], ["love", {}], ["store", {}], ["inventory", {}], ["profile", {}], ["settings", {}], ["events", {}], ["minigames", {}], ["place", {"id": "plaza"}], ["place", {"id": "cafe"}, "place_cafe"],
		["adventure", {"region": "forest", "stage": 1}], ["adventure", {"region": "ice", "stage": 2}, "adventure_ice"], ["adventure", {"region": "fortress", "stage": 1}, "boss"], ["race", {}], ["dance", {}], ["jump", {}], ["pie", {}], ["date", {"id": "beach"}], ["date", {"id": "restaurant"}, "date_restaurant"], ["love", {}, "love_couple"]]
	for j in jobs:
		var n: String = j[2] if j.size() > 2 else j[0]
		if not only.is_empty() and not only.has(n): continue
		if n in ["date", "date_restaurant", "love_couple"]:
			s.love.partner = "sara"; s.love.since = int(Time.get_unix_time_from_system()) - 86400 * 4; s.love.memories = ["بداية القصة", "موعد على الشاطئ"]
		# Skips drawing while waiting (slow without a GPU); needs --fixed-fps, remove if GPU particles are added.
		RenderingServer.render_loop_enabled = false
		Nav.go(j[0], j[1])
		var wait: float = {"race": 6.5, "dance": 5.0, "pie": 2.6, "boss": 2.9, "adventure": 1.4, "adventure_ice": 1.4}.get(n, 0.9)
		await get_tree().create_timer(wait).timeout
		RenderingServer.render_loop_enabled = true
		for i in 5: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
	print("SHOTS DONE")
	get_tree().quit()
