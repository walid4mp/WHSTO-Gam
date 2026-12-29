extends Screen

func build() -> void:
	Snd.music("menu")
	bg("castle")
	var ship := img(root, Rect2(-240, 40, 210, 96), "art/airship.png")
	var fl := create_tween().set_loops()
	fl.tween_property(ship, "position:x", 1320.0, 26.0).from(-240.0)
	var logo := img(root, Rect2(380, 20, 520, 300), "art/logo.png")
	logo.pivot_offset = Vector2(260, 150)
	var tw := create_tween().set_loops()
	tw.tween_property(logo, "scale", Vector2(1.03, 1.03), 1.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(logo, "scale", Vector2.ONE, 1.4).set_trans(Tween.TRANS_SINE)
	label(root, Rect2(340, 322, 600, 40), "مغامرات  •  صداقة  •  ضحك  •  حب", 26, "#ffe3a0")
	btn(root, Rect2(480, 384, 320, 76), "ابدأ اللعب", "gold", _start, "play", 34)
	icon_btn(root, Vector2(560, 486), "volume-x" if Game.s.settings.music <= 0 else "volume-2", "navy", _mute, 54)
	icon_btn(root, Vector2(666, 486), "log-out", "navy", func(): Game.save(); get_tree().quit(), 54)
	label(root, Rect2(540, 546, 200, 26), "الإصدار " + str(ProjectSettings.get_setting("application/config/version")), 15, "#cdd6ff")
	for i in 4:
		var a := actor_at(root, Actor.make(["khaled", "reem", "zaki", "nini"][i]), Vector2([110, 240, 1050, 1180][i], 545), 1.25)
		a.anim = ["laugh", "cheer", "thumb", "heart"][i]
		a.face = 1 if i < 2 else -1

func _start() -> void:
	Nav.go("main_menu" if Game.has_profile() else "login", {}, false)

func _mute() -> void:
	var on: bool = Game.s.settings.music <= 0
	Game.s.settings.music = 0.7 if on else 0.0
	Snd.apply_volume()
	Game.save()
	rebuild()

func on_back() -> void:
	get_tree().quit()
