extends SceneTree
var failures: int = 0
var game
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("_run")

func _mouse(point: Vector2, button: int, pressed: bool) -> void:
	var event = InputEventMouseButton.new()
	event.position = point
	event.global_position = point
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame

func _run() -> void:
	root.size = Vector2i(1280,720)
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	await process_frame
	check(game.dock.get_global_rect().end.x <= 1281.0 and game.dock.get_global_rect().end.y <= 721.0,"Dock fits viewport")
	check(game.dock.size.x <= 360.0,"Dock width bounded")
	var pause_at: Vector2 = game.pause_button.get_global_rect().get_center()
	var prior: bool = game.paused
	await _mouse(pause_at,MOUSE_BUTTON_LEFT,true)
	await _mouse(pause_at,MOUSE_BUTTON_LEFT,false)
	check(game.paused != prior,"Actual pause button click toggles simulation")
	game.paused = true
	game.follow = false
	game.camera.position = Vector2.ZERO
	game.camera.zoom = Vector2.ONE
	game.camera.force_update_scroll()
	await process_frame
	var center: Vector2 = game.get_canvas_transform()*Vector2.ZERO
	await _mouse(center,MOUSE_BUTTON_LEFT,true)
	await _mouse(center,MOUSE_BUTTON_LEFT,false)
	check(game.selected == 0,"Canvas click selects core")
	var zoom: float = game.camera.zoom.x
	await _mouse(center,MOUSE_BUTTON_WHEEL_UP,true)
	check(game.camera.zoom.x > zoom,"Canvas wheel zoom works")
	game.tabs.current_tab = 1
	await process_frame
	await process_frame
	var scroll: ScrollContainer = game.tabs.get_current_tab_control()
	check(scroll.get_v_scroll_bar().max_value > scroll.get_v_scroll_bar().page,"Build page scrolls")
	var scroll_at: Vector2 = scroll.get_global_rect().get_center()
	await _mouse(scroll_at,MOUSE_BUTTON_WHEEL_DOWN,true)
	await process_frame
	check(scroll.scroll_vertical > 0,"Wheel scrolls sidebar")
	var current: int = game.blueprint_picker.selected
	game.blueprint_picker.next.pressed.emit()
	check(game.blueprint_picker.selected != current,"Inline blueprint selector changes selection")
	game.dock_button.pressed.emit()
	check(not game.dock.visible,"Panel collapses")
	game.dock_button.pressed.emit()
	check(game.dock.visible,"Panel reopens")
	game.paused = true
	game.follow = false
	var old_pos: Vector2 = game.camera.position
	Input.action_press("circuit_right")
	game._process(0.1)
	Input.action_release("circuit_right")
	check(game.camera.position.x > old_pos.x,"Directional pan action works")
	var old_zoom: float = game.camera.zoom.x
	Input.action_press("circuit_zoom_in")
	game._process(0.1)
	Input.action_release("circuit_zoom_in")
	check(game.camera.zoom.x > old_zoom,"Continuous zoom action works")
	game.speed_buttons[1].pressed.emit()
	check(game.speed == 4.0 and not game.paused and game.speed_buttons[1].button_pressed,"Speed selection updates mode and highlight")
	game.paused = true
	# Actual Steam Deck 16:10 desktop resolution; verify logical layout.
	root.size = Vector2i(1280,800)
	await process_frame
	await process_frame
	check(game.dock.get_global_rect().end.y <= game.get_viewport_rect().size.y+1.0,"16:10 dock fits logical viewport")
	print("Graphical input tests: ",failures," failures")
	quit(0 if failures == 0 else 1)
