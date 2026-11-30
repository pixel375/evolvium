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

func _click(control: Control, scroll: ScrollContainer = null) -> void:
	# Allow queued container layout and scroll animation to settle before
	# measuring the click. Never bypass the actual input path.
	if scroll != null:
		scroll.ensure_control_visible(control)
	await process_frame
	await process_frame
	var point: Vector2 = control.get_global_rect().get_center()
	check(control.is_visible_in_tree() and (scroll == null or scroll.get_global_rect().has_point(point)),"Clickable control lies in visible viewport: "+str(control.name))
	var motion = InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	Input.parse_input_event(motion)
	await process_frame
	await _mouse(point,MOUSE_BUTTON_LEFT,true)
	await _mouse(point,MOUSE_BUTTON_LEFT,false)
	await process_frame

# Control global rectangles are already in logical viewport coordinates.
# push_input(..., true) exercises the actual GUI event dispatch without
# reapplying the window's stretch/letterbox transformation at 16:10.
func _click_viewport(control: Control, scroll: ScrollContainer) -> void:
	await process_frame
	await process_frame
	scroll.ensure_control_visible(control)
	await process_frame
	await process_frame
	var point: Vector2 = control.get_global_rect().get_center()
	check(control.is_visible_in_tree() and scroll.get_global_rect().has_point(point),"Monitor control is in visible scroll area")
	var motion = InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion,true)
	await process_frame
	for pressed in [true,false]:
		var event = InputEventMouseButton.new()
		event.position = point
		event.global_position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event,true)
		await process_frame
	await process_frame

func _capture(name: String) -> void:
	var path: String = OS.get_environment("EVOLVIUM_UI_CAPTURE")
	if not path.is_empty():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(path+"/"+name+".png")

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
	var scroll: ScrollContainer = game.workshop_scroll
	check(scroll.get_v_scroll_bar().max_value > scroll.get_v_scroll_bar().page,"Build page scrolls")
	var nav_before: Vector2 = game.workshop_nav[0].get_global_rect().position
	var scroll_at: Vector2 = scroll.get_global_rect().get_center()
	await _mouse(scroll_at,MOUSE_BUTTON_WHEEL_DOWN,true)
	await _mouse(scroll_at,MOUSE_BUTTON_WHEEL_DOWN,false)
	await create_timer(0.25).timeout
	check(scroll.scroll_vertical > 0,"Wheel scrolls sidebar")
	check(game.workshop_nav[0].get_global_rect().position == nav_before,"Workshop navigation remains fixed while scrolling")
	# Complete the actual workshop journey: choose a blueprint, reserve
	# materials, view a queued order, cancel and then craft/install.
	scroll.scroll_vertical = 0
	await create_timer(0.25).timeout
	var processor: Button = game.blueprint_cards["processor"]
	await _capture("catalog")
	await _click(processor,scroll)
	check(game.chosen_kind == "processor" and game.workshop_mode == 1,"Blueprint card opens recipe")
	check(game.recipe_icon.texture != null and not game.craft_button.disabled,"Visual recipe available")
	var before_copper: int = game.model.stock[0]
	await _capture("recipe")
	await _click(game.craft_button,scroll)
	check(game.model.jobs.size() == 1 and game.workshop_mode == 2,"Craft queues order and opens tracker")
	check(game.order_cards[0].panel.visible and game.model.stock[0] == before_copper-4,"Order card and reserved inventory visible")
	await _capture("orders")
	await _click(game.order_cards[0].cancel,scroll)
	check(game.model.jobs.is_empty() and game.model.stock[0] == before_copper,"Specific order cancellation refunds materials")
	game._choose_blueprint("battery")
	check(game.craft_button.disabled and not game.craft_hint.text.is_empty(),"Missing recipe explained and disabled")
	game._choose_blueprint("processor")
	game._change_quantity(1)
	game._refresh()
	check(game.quantity_label.text == "2 parts" and game.recipe_rows[0].text.contains("/ 8"),"Batch quantity updates recipe")
	await _click(game.craft_button,scroll)
	check(game.model.jobs.size() == 2,"Batch reserves two independent orders")
	game.order_cards[1].cancel.pressed.emit()
	for i in range(game.model.FABRICATE_TICKS):
		game.model.step(false)
	game._choose_blueprint("processor")
	check(game.model.inventory.get("processor",0) == 1 and not game.install_shortcut.disabled,"Completed part enables installation shortcut")
	await _click(game.install_shortcut,scroll)
	check(game.workshop_mode == 3 and not game.place_button.disabled,"Separate install view enables placement")
	await _capture("installation")
	game._next_socket()
	game._refresh()
	var target = game.socket_preview
	game._toggle_placement()
	var point: Vector2 = game.get_canvas_transform()*(Vector2(target)*game.CELL)
	await _mouse(point,MOUSE_BUTTON_LEFT,true)
	await _mouse(point,MOUSE_BUTTON_LEFT,false)
	check(not game.placement_mode and game.socket_preview == target and game.selected == 0,"Canvas socket selection retains anchor")
	await _click(game.place_button,scroll)
	check(game.model.jobs.size() == 1 and game.model.jobs[0].pos == target,"Installation uses selected socket")
	game.order_cards[0].cancel.pressed.emit()
	game.tabs.current_tab = 4
	game._refresh()
	check(game.stock_parts["processor"].text.contains("1 here"),"Finished stock visual tile shows refunded part")
	check(game.stock_materials[0].text.contains("Copper"),"Raw material tile labelled")
	await _capture("inventory")
	await _click(game.stock_nav[1])
	check(game.stock_mode == 1 and game.stock_parts["processor"].is_visible_in_tree(),"Finished stock reachable without scrolling raw materials")
	await _capture("finished-parts")
	game._toggle_owned()
	game._refresh()
	check(game.stock_parts["processor"].visible and not game.stock_parts["battery"].visible,"Owned filter hides empty stock")
	await _click(game.stock_parts["processor"],game.stock_scroll)
	check(game.tabs.current_tab == 1 and game.workshop_mode == 3,"Owned part opens installation directly")
	game.tabs.current_tab = 1
	game._show_workshop(0)
	game.catalog_filter.text = "battery"
	game._filter_catalog("battery")
	check(game.blueprint_cards["battery"].visible and not game.blueprint_cards["processor"].visible,"Catalog search filters components")
	game.catalog_filter.text = ""
	game._filter_catalog("")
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
	check(game.workshop_nav[2].get_global_rect().end.x <= game.dock.get_global_rect().end.x,"Fixed workshop navigation fits dock")
	# Exercise dedicated controller shortcuts via real input events.
	var prior_tab: int = game.tabs.current_tab
	var shoulder = InputEventJoypadButton.new()
	shoulder.button_index = JOY_BUTTON_RIGHT_SHOULDER
	shoulder.pressed = true
	Input.parse_input_event(shoulder)
	await process_frame
	check(game.tabs.current_tab == (prior_tab+1)%game.tabs.get_tab_count(),"Controller shoulder navigates tabs")
	shoulder.pressed = false
	Input.parse_input_event(shoulder)
	await process_frame
	game.follow = false
	game.camera.zoom = Vector2.ONE
	game.camera.position = Vector2(game.DOCK_WIDTH*0.5, -9.0)
	game.camera.force_update_scroll()
	await process_frame
	var reticle_world: Vector2 = game.get_canvas_transform().affine_inverse()*game._controller_point()
	var reticle_cell: Vector2i = Vector2i((reticle_world/game.CELL).round())
	var select_event = InputEventJoypadButton.new()
	select_event.button_index = JOY_BUTTON_Y
	select_event.pressed = true
	Input.parse_input_event(select_event)
	await process_frame
	check(game.selected == game.model.occupied.get(reticle_cell,-1),"Controller reticle selects visible circuit cell")
	select_event.pressed = false
	Input.parse_input_event(select_event)
	for i in range(100):
		game.model.step(false)
	game.tabs.current_tab = 3
	game._refresh()
	await process_frame
	check(game.history_graph.samples.size() >= 2 and game.history_summary.text.contains("work/tick"),"History graph uses actual saved observations")
	await _capture("growth-history")
	game.tabs.current_tab = 0
	game._refresh()
	check(game.overview_values[0].text == str(game.model.occupied.size()),"Overview tiles use live population")
	game._set_growth_mode(3)
	game._refresh()
	check(game.growth_picker.selected == 3 and game.growth_mode_hint.text.contains("No autonomous"),"Growth policy reflected in UI")
	var tick_before_step: int = game.model.tick
	game.step_button.pressed.emit()
	while game.model.step_pending:
		await process_frame
	check(game.paused and game.model.tick == tick_before_step+1,"Single step finishes exactly one tick")
	await _capture("overview")
	# Isolated model fixture within the graphical scene; never touches
	# the user's saved organism or real hardware.
	game.model = game.Model.new(61)
	game.model.growth_mode = 3
	game.model._add(Vector2i.RIGHT,0,"processor")
	game.model._add(Vector2i.DOWN,0,"collector")
	game.model._add(Vector2i(1,1),1,"processor")
	game.model.nodes[0].energy = 18.0
	game.model.nodes[1].energy = 3.0
	game.model.nodes[2].energy = 8.0
	game.model.nodes[3].health = 50.0
	game.selected = 3
	game._refresh()
	check(not game.repair_button.disabled and game.reconnect_target == 2,"Maintenance offers valid actions")
	game.repair_button.pressed.emit()
	check(game.model.nodes[3].health == 85.0,"Repair button changes actual health")
	game.reconnect_button.pressed.emit()
	check(game.model.nodes[3].parent == 2,"Reconnect button changes actual topology")
	game.center_button.pressed.emit()
	check(not game.follow and game.camera.zoom.x >= 0.8,"Center selected component")
	game.parent_button.pressed.emit()
	check(game.selected == 2,"Upstream navigation selects parent")
	await _capture("maintenance")
	game.tabs.current_tab = 3
	game._refresh()
	var monitor_scroll: ScrollContainer = game.tabs.get_current_tab_control()
	var focus: Control = root.gui_get_focus_owner()
	if focus != null:
		focus.release_focus()
	await process_frame
	await process_frame
	monitor_scroll.scroll_vertical = 0
	await process_frame
	await _capture("system-monitor-before")
	await _click_viewport(game.monitor_button,monitor_scroll)
	var has_report: bool = not game.monitor_last_path.is_empty() and FileAccess.file_exists(game.monitor_last_path)
	check(has_report,"Real monitor export button writes report: "+game.status.text+" / "+game.monitor_last_error)
	if has_report:
		var report_data = JSON.parse_string(FileAccess.get_file_as_string(game.monitor_last_path))
		check(report_data is Dictionary and report_data.state.nodes.size() == game.model.nodes.size() and report_data.runtime.slot == "Main","GUI report includes current organism")
	await _click_viewport(game.monitor_auto_button,monitor_scroll)
	check(game.monitor_auto and game.monitor_last_path.ends_with("-latest.json") and FileAccess.file_exists(game.monitor_last_path),"Automatic monitor writes bounded latest report")
	await _click_viewport(game.monitor_auto_button,monitor_scroll)
	check(not game.monitor_auto,"Automatic monitor can be disabled")
	await _capture("system-monitor")
	game.tabs.current_tab = 0
	game.overlay = 6
	game._refresh()
	game.queue_redraw()
	await process_frame
	check(game.overlay_legend.text.contains("distress") and game.inspect.text.contains("Neural activity"),"Neural overlay and inspector use simulation state")
	await _capture("neural")
	game.camera.zoom = Vector2.ONE*0.36
	game.queue_redraw()
	await process_frame
	await process_frame
	check(game.neural_art_drawn > 0,"Neural view retains component art at medium zoom")
	await _capture("neural-medium-zoom")
	game.overlay = 0
	game.camera.zoom = Vector2.ONE*0.36
	game.queue_redraw()
	await process_frame
	await _capture("circuit-medium-zoom")
	game.overlay = 6
	game.camera.zoom = Vector2.ONE
	game.tabs.current_tab = 2
	game._refresh()
	var neural_scroll: ScrollContainer = game.tabs.get_current_tab_control()
	await _click_viewport(game.neural_button,neural_scroll)
	check(not game.model.neural_enabled,"Neural control toggle works")
	await _click_viewport(game.neural_button,neural_scroll)
	check(game.model.neural_enabled,"Neural control can restore activity")
	print("Graphical input tests: ",failures," failures")
	quit(0 if failures == 0 else 1)
