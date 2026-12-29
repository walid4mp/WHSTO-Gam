extends CanvasLayer
## Screen changes with a short fade, plus the Android back button.

var args := {}
var current := "splash"
var _stack: Array = []
var _fade := ColorRect.new()
var _busy := false

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade.color = Color(0.07, 0.05, 0.2, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)

func go(screen: String, a := {}, remember := true) -> void:
	if _busy:
		return
	if remember:
		_stack.append([current, args])
		if _stack.size() > 30:
			_stack.pop_front()
	_swap(screen, a)

func home() -> void:
	_stack.clear()
	_swap("main_menu", {})

func back() -> void:
	if _busy:
		return
	if _stack.is_empty():
		if current != "main_menu":
			home()
		return
	var p: Array = _stack.pop_back()
	if p[0] in ["splash", "login", "character_select"] and Game.has_profile():
		home()
	else:
		_swap(p[0], p[1])

func _swap(screen: String, a: Dictionary) -> void:
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.14)
	await tw.finished
	get_tree().paused = false
	Engine.time_scale = 1.0
	current = screen
	args = a
	get_tree().change_scene_to_file("res://scenes/%s.tscn" % screen)
	await get_tree().process_frame
	await get_tree().process_frame
	tw = create_tween()
	tw.tween_property(_fade, "color:a", 0.0, 0.18)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var sc := get_tree().current_scene
		if sc is Screen:
			sc.on_back()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		Game.save()
