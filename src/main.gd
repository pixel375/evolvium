extends Node2D

const Model = preload("res://src/organism.gd")
const Storage = preload("res://src/storage.gd")
const Monitor = preload("res://src/system_monitor.gd")
const CELL = 38.0
const Choice = preload("res://src/inline_choice.gd")
const DOCK_WIDTH = 340.0
const Items = preload("res://src/item_visuals.gd")
const HistoryGraph = preload("res://src/history_graph.gd")
const Spatial = preload("res://src/spatial_index.gd")
const OVERVIEW_ZOOM = 0.12
const CHIP_ART_ZOOM = 0.18
const CHIP_DETAIL_ZOOM = 0.55
var model = Model.new()
var camera: Camera2D
var hud: Label
var inspect: Label
var status: Label
var paused: bool = false
var follow: bool = true
var speed: float = 1.0
var accumulator: float = 0.0
var autosave: float = 0.0
var selected: int = -1
var elapsed: float = 0.0
var dragging: bool = false
var inventory_label: Label
var queue_label: Label
var craft_button: Button
var supply_button: Button
var return_raw_button: Button
var return_part_button: Button
var auto_button: Button
var power_plan_button: Button
var cancel_worker_button: Button
var place_button: Button
var replace_button: Button
var cancel_button: Button
var recycle_button: Button
var overlay: int = 0
var budget: int = 6000
var max_mode: bool = false
var ticks_window: int = 0
var window_time: float = 0.0
var measured_tps: float = 0.0
var performance_picker: Choice
var infection_picker: Choice
var mutation_button: Button
var care_button: Button
var sharing_button: Button
var growth_learning_button: Button
var demand_power_button: Button
var neural_button: Button
var slot_picker: Choice
var active_slot: int = 0
var allow_autosave: bool = true
var history_label: Label
var ui_elapsed: float = 0.0
var discovery_label: Label
var save_requested: bool = false
var last_tick_ms: float = 0.0
var tick_cpu_us: int = 0
var render_elapsed: float = 0.0
var draw_ms: float = 0.0
var drawn_items: int = 0
var neural_art_drawn: int = 0
var neural_glow_texture: Texture2D
var overview_mode: bool = false
var dock: PanelContainer
var tabs: TabContainer
var header: Label
var pause_button: Button
var follow_button: Button
var dock_button: Button
var damage_button: Button
var inject_button: Button
var details: Label
var growth_status: Label
var deferred_actions: Array[Callable] = []
var speed_buttons: Array[Button] = []
var top_panel: PanelContainer
var bottom_panel: PanelContainer
var workshop_pages: Array[VBoxContainer] = []
var workshop_nav: Array[Button] = []
var workshop_mode: int = 0
var chosen_kind: String = "processor"
var blueprint_cards: Dictionary = {}
var recipe_title: Label
var recipe_icon: TextureRect
var recipe_description: Label
var recipe_rows: Array[Label] = []
var craft_location: Label
var craft_location_button: Button
var craft_at_core: bool = false
var craft_hint: Label
var place_hint: Label
var replace_hint: Label
var supply_hint: Label
var site_button: Button
var socket_index: int = 0
var socket_preview: Variant = null
var region_controls: VBoxContainer
var stock_location: Label
var stock_switch: Button
var stock_hub_view: bool = false
var stock_materials: Array[Label] = []
var stock_parts: Dictionary = {}
var stock_summary: Label
var order_cards: Array[Dictionary] = []
var selection_card: Label
var craft_quantity: int = 1
var quantity_label: Label
var quantity_minus: Button
var quantity_plus: Button
var placement_mode: bool = false
var placement_button: Button
var catalog_filter: LineEdit
var catalog_groups: Array[Dictionary] = []
var stock_owned_only: bool = false
var owned_button: Button
var workshop_scroll: ScrollContainer
var stock_scroll: ScrollContainer
var stock_pages: Array[VBoxContainer] = []
var stock_nav: Array[Button] = []
var stock_mode: int = 0
var install_title: Label
var install_icon: TextureRect
var install_stock: Label
var install_cost: Label
var install_shortcut: Button
var orders_shortcut: Button
var empty_orders: Label
var stock_empty: Label
var stock_count_label: Label
var selection_icon: TextureRect
var selection_title: Label
var selection_health: ProgressBar
var selection_energy: ProgressBar
var selection_health_text: Label
var selection_energy_text: Label
var selected_card: VBoxContainer
var selection_build_button: Button
var history_graph: HistoryGraph
var history_summary: Label
var controller_cursor: bool = false
var controller_marker: Label
var ui_root: Control
var growth_picker: Choice
var growth_mode_hint: Label
var overview_values: Array[Label] = []
var copper_meter: ProgressBar
var copper_caption: Label
var power_caption: Label
var step_button: Button
var monitor_button: Button
var monitor_auto_button: Button
var monitor_label: Label
var monitor_folder_button: Button
var monitor_auto: bool = false
var monitor_elapsed: float = 0.0
var monitor_sample_elapsed: float = 0.0
var monitor_samples: Array = []
var monitor_last_tick: int = -1
var monitor_last_path: String = ""
var monitor_last_error: String = ""
var repair_button: Button
var repair_hint: Label
var reconnect_button: Button
var reconnect_next: Button
var reconnect_hint: Label
var reconnect_target: int = -1
var reconnect_index: int = 0
var reconnect_anchor: int = -1
var parent_button: Button
var center_button: Button
var overlay_legend: Label
var selection_actions: VBoxContainer

func _ready() -> void:
	_install_input_actions()
	var fresh = Model.new(int(Time.get_unix_time_from_system()))
	model = fresh
	var loaded: bool = Storage.load_into(model)
	allow_autosave = loaded or not Storage.slot_exists(Storage.SAVE_PATH)
	paused = not allow_autosave
	camera = Camera2D.new()
	add_child(camera)
	camera.make_current()
	var layer = CanvasLayer.new()
	add_child(layer)
	var root = Control.new()
	ui_root = root
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	var top = PanelContainer.new()
	top_panel = top
	root.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 56
	var toolbar = HBoxContainer.new()
	top.add_child(toolbar)
	var title_label = Label.new()
	title_label.text = "EVOLVIUM"
	title_label.add_theme_color_override("font_color",Color("#75f5df"))
	title_label.add_theme_font_size_override("font_size",22)
	toolbar.add_child(title_label)
	pause_button = _button(toolbar,"Pause",_toggle_pause)
	step_button = Button.new()
	step_button.text = "Step"
	step_button.custom_minimum_size.y = 36
	toolbar.add_child(step_button)
	step_button.pressed.connect(_single_tick)
	step_button.tooltip_text = "Pause and advance exactly one simulation tick"
	for rate in [1,4,16]:
		var b: Button = _button(toolbar,"%dx" % rate,_set_speed.bind(float(rate)))
		b.toggle_mode = true
		speed_buttons.append(b)
	var max_button: Button = _button(toolbar,"Max",_set_max)
	max_button.toggle_mode = true
	speed_buttons.append(max_button)
	follow_button = _button(toolbar,"Fit circuit",_fit_circuit)
	_button(toolbar,"−",_zoom_center.bind(1.0/1.2))
	_button(toolbar,"+",_zoom_center.bind(1.2))
	header = Label.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	toolbar.add_child(header)
	_button(toolbar,"Save",_save)
	dock_button = _button(toolbar,"Hide panel",_toggle_dock)
	var bottom = PanelContainer.new()
	bottom_panel = bottom
	root.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -38
	status = Label.new()
	status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	bottom.add_child(status)
	status.text = "Save restored" if loaded else ("New organism" if allow_autosave else "Existing save unreadable; saving disabled to preserve files")
	dock = PanelContainer.new()
	root.add_child(dock)
	dock.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	dock.offset_left = -DOCK_WIDTH
	dock.offset_top = 56
	dock.offset_bottom = -38
	tabs = TabContainer.new()
	dock.add_child(tabs)
	var overview = _page("Observe")
	_section(overview,"ORGANISM")
	var metrics = GridContainer.new()
	metrics.columns = 2
	overview.add_child(metrics)
	for caption in ["COMPONENTS","BITS","TICK","WORK"]:
		var tile: VBoxContainer = _card(metrics)
		var title: Label = _label(tile)
		title.text = caption
		title.add_theme_font_size_override("font_size",12)
		title.add_theme_color_override("font_color",Color("#8ea9b4"))
		var value: Label = _label(tile)
		value.add_theme_font_size_override("font_size",21)
		overview_values.append(value)
	var resource_card: VBoxContainer = _card(overview)
	var copper_row = HBoxContainer.new()
	resource_card.add_child(copper_row)
	var copper_icon: TextureRect = _item_icon(copper_row,"Cu")
	copper_icon.custom_minimum_size = Vector2(26,26)
	copper_caption = _label(copper_row)
	copper_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copper_meter = _meter(resource_card,Color("#d59163"))
	power_caption = _label(resource_card)
	_button(resource_card,"Open inventory",_open_inventory)
	_section(overview,"AUTONOMOUS GROWTH")
	growth_picker = Choice.new()
	for mode in Model.GROWTH_MODES:
		growth_picker.add_item(mode)
	growth_picker.item_selected.connect(func(index): _run_action(_set_growth_mode.bind(index)))
	overview.add_child(growth_picker)
	growth_mode_hint = _label(overview)
	growth_status = _label(overview)
	growth_status.add_theme_color_override("font_color",Color("#f3c96e"))
	hud = _label(overview)
	hud.hide()
	_section(overview,"VIEW")
	var overlay_picker = Choice.new()
	for name in ["Circuit","Heat","Energy","Health","Resources","Infection","Neural"]:
		overlay_picker.add_item(name)
	overlay_picker.item_selected.connect(func(index): overlay = index; render_elapsed = 1.0)
	overview.add_child(overlay_picker)
	overlay_legend = _label(overview)
	overlay_picker.item_selected.connect(func(_index): _refresh_if_ready())
	_section(overview,"SELECTED COMPONENT")
	selected_card = _card(overview)
	var selected_row = HBoxContainer.new()
	selected_card.add_child(selected_row)
	selection_icon = _item_icon(selected_row,"core")
	selection_title = _label(selected_row)
	selection_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selection_title.add_theme_font_size_override("font_size",18)
	selection_health_text = _label(selected_card)
	selection_health = _meter(selected_card,Color("#72d9a8"))
	selection_energy_text = _label(selected_card)
	selection_energy = _meter(selected_card,Color("#edc56d"))
	var navigation = HBoxContainer.new()
	selected_card.add_child(navigation)
	center_button = _button(navigation,"Center",_center_selection)
	parent_button = _button(navigation,"Upstream",_select_parent)
	center_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selection_build_button = _button(selected_card,"Build near selected chip",_open_install)
	selection_actions = _card(overview)
	_section(selection_actions,"MAINTENANCE")
	repair_hint = _label(selection_actions)
	repair_button = Button.new()
	repair_button.text = "Repair"
	repair_button.custom_minimum_size.y = 36
	selection_actions.add_child(repair_button)
	repair_button.pressed.connect(func(): _run_action(_repair_chip.bind(selected)))
	reconnect_hint = _label(selection_actions)
	reconnect_next = _button(selection_actions,"Choose alternate link",_cycle_reconnect)
	reconnect_button = Button.new()
	reconnect_button.text = "Reconnect"
	reconnect_button.custom_minimum_size.y = 36
	selection_actions.add_child(reconnect_button)
	reconnect_button.pressed.connect(func(): _run_action(_reconnect_chip.bind(selected,reconnect_target)))
	recycle_button = _button(selection_actions,"Dismantle leaf",_dismantle)
	power_plan_button = _button(overview,"Plan regional power",_toggle_power_plan)
	_section(overview,"COMPONENT DETAILS")
	inspect = _label(overview)
	_label(overview).text = "Mouse: click to inspect, wheel to zoom, right drag to pan. Controller: sticks/ triggers, Y selects at reticle, LB/RB switch tabs, D-pad/A operate menus."
	_make_workshop(_fixed_page("Build"))
	var lab = _page("Lab")
	_section(lab,"SAVED ORGANISMS")
	slot_picker = Choice.new()
	for name in ["Main","Lab A","Lab B"]:
		slot_picker.add_item(name)
	lab.add_child(slot_picker)
	_button(lab,"Open slot",_open_slot)
	_button(lab,"Clone to empty laboratory",_clone_slot)
	_section(lab,"EXPERIMENTS")
	damage_button = _button(lab,"Disable selected component",_damage_selected)
	infection_picker = Choice.new()
	infection_picker.add_item("Parasite",1)
	infection_picker.add_item("Thermal",2)
	infection_picker.add_item("Signal disruption",3)
	lab.add_child(infection_picker)
	inject_button = _button(lab,"Inject simulated infection",_inject)
	mutation_button = _button(lab,"Variation off",_toggle_mutation)
	care_button = _button(lab,"Adaptive care off",_toggle_care)
	sharing_button = _button(lab,"Peer learning off",_toggle_sharing)
	growth_learning_button = _button(lab,"Construction learning on",_toggle_growth_learning)
	demand_power_button = _button(lab,"Power sharing: demand",_toggle_power_distribution)
	neural_button = _button(lab,"Neural network: on",_toggle_neural)
	_label(lab).text = "Neural mode shares local activity, demand and distress along real links."
	_label(lab).text = "Clone Main before destructive experiments. Select a chip in the circuit first."
	var data = _page("Data")
	_section(data,"SYSTEM MONITOR")
	var monitor_card: VBoxContainer = _card(data)
	_label(monitor_card).text = "Export the entire circuit and statistics for troubleshooting."
	monitor_button = _button(monitor_card,"Export full monitor report",_export_monitor.bind(false))
	monitor_auto_button = _button(monitor_card,"Auto report: off",_toggle_monitor)
	monitor_folder_button = _button(monitor_card,"Open monitor folder",_open_monitor_folder)
	monitor_label = _label(monitor_card)
	monitor_label.text = "JSON reports stay local. Share a report manually."
	_section(data,"RECENT GROWTH")
	var history_card: VBoxContainer = _card(data)
	history_summary = _label(history_card)
	history_graph = HistoryGraph.new()
	history_card.add_child(history_graph)
	_section(data,"PERFORMANCE")
	performance_picker = Choice.new()
	for name in ["Eco","Balanced","Performance","High"]:
		performance_picker.add_item(name)
	performance_picker.select(1)
	performance_picker.item_selected.connect(func(index): budget = [2000,6000,10000,14000][index])
	data.add_child(performance_picker)
	_section(data,"DIAGNOSTICS")
	details = _label(data)
	_section(data,"BLUEPRINT CATALOG")
	discovery_label = _label(data)
	_section(data,"HISTORY")
	history_label = _label(data)
	_make_stock(_fixed_page("Stock"))
	controller_marker = Label.new()
	controller_marker.text = "+"
	controller_marker.add_theme_font_size_override("font_size",26)
	controller_marker.add_theme_color_override("font_color",Color("#f3c96e"))
	controller_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(controller_marker)
	controller_marker.hide()
	tabs.tab_changed.connect(func(index):
		if index != 1:
			placement_mode = false
		_refresh_if_ready())
	_refresh()
	pause_button.grab_focus()

func _card(parent: Control) -> VBoxContainer:
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#192b36")
	style.border_color = Color("#304955")
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel",style)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var content = VBoxContainer.new()
	panel.add_child(content)
	return content

func _item_icon(parent: Control, kind: String) -> TextureRect:
	var image = TextureRect.new()
	image.texture = Items.texture(kind)
	image.custom_minimum_size = Vector2(36,36)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(image)
	return image

func _item_button(parent: Control, kind: String, action: Callable) -> Button:
	var b: Button = _button(parent,Items.NAMES.get(kind,kind),action)
	b.icon = Items.texture(kind)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 48
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b

# Header/navigation is outside the scrolling content so returning from
# the bottom of a long recipe does not require another long scroll.
func _fixed_page(page_name: String) -> VBoxContainer:
	var column = VBoxContainer.new()
	column.name = page_name
	tabs.add_child(column)
	return column

func _inner_scroll(parent: VBoxContainer) -> ScrollContainer:
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	parent.add_child(scroll)
	return scroll

func _scroll_content(scroll: ScrollContainer) -> VBoxContainer:
	var column = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(column)
	return column

func _meter(parent: Control, color: Color) -> ProgressBar:
	var meter = ProgressBar.new()
	meter.custom_minimum_size.y = 9
	meter.show_percentage = false
	var fill = StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(3)
	var back = StyleBoxFlat.new()
	back.bg_color = Color("#0e1b23")
	back.set_corner_radius_all(3)
	meter.add_theme_stylebox_override("fill",fill)
	meter.add_theme_stylebox_override("background",back)
	parent.add_child(meter)
	return meter

func _open_inventory() -> void:
	tabs.current_tab = 4
	_show_stock(0)

func _set_growth_mode(mode: int) -> void:
	if mode < 0 or mode >= Model.GROWTH_MODES.size():
		return
	model.growth_mode = mode
	status.text = "Growth policy: "+Model.GROWTH_MODES[mode]

func _single_tick() -> void:
	paused = true
	accumulator = 0.0
	if not model.step_pending:
		model.begin_step()
	status.text = "Advancing one tick"

func _open_install() -> void:
	tabs.current_tab = 1
	_show_workshop(3)

func _stock_select(kind: String) -> void:
	chosen_kind = kind
	tabs.current_tab = 1
	_show_workshop(3 if model.total_parts(kind) > 0 else 1)

func _workshop_page(parent: VBoxContainer) -> VBoxContainer:
	var page = VBoxContainer.new()
	parent.add_child(page)
	workshop_pages.append(page)
	return page

func _show_workshop(mode: int) -> void:
	if mode != 3:
		placement_mode = false
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused != null and workshop_pages[workshop_mode].is_ancestor_of(focused):
		focused.release_focus()
	workshop_mode = mode
	for i in range(workshop_pages.size()):
		workshop_pages[i].visible = i == mode
		workshop_nav[i].set_pressed_no_signal(i == mode)
	workshop_scroll.set_deferred("scroll_vertical",0)
	_refresh_if_ready()

func _choose_blueprint(kind: String) -> void:
	chosen_kind = kind
	tabs.current_tab = 1
	_show_workshop(1)

func _make_workshop(parent: VBoxContainer) -> void:
	var nav = HBoxContainer.new()
	parent.add_child(nav)
	for i in [0,1,3,2]:
		var button: Button = _button(nav,["Catalog","Craft","Orders","Install"][i],_show_workshop.bind(i))
		button.toggle_mode = true
		button.add_theme_font_size_override("font_size",13)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		workshop_nav.append(button)
	# Physical display order is Catalog, Craft, Install, Orders; stable
	# internal modes preserve the tested order index.
	var install_nav: Button = workshop_nav[2]
	workshop_nav[2] = workshop_nav[3]
	workshop_nav[3] = install_nav
	workshop_scroll = _inner_scroll(parent)
	var content: VBoxContainer = _scroll_content(workshop_scroll)
	var catalog = _workshop_page(content)
	_section(catalog,"CHOOSE A BLUEPRINT")
	catalog_filter = LineEdit.new()
	catalog_filter.placeholder_text = "Find a component…"
	catalog_filter.clear_button_enabled = true
	catalog_filter.custom_minimum_size.y = 38
	catalog.add_child(catalog_filter)
	catalog_filter.text_changed.connect(_filter_catalog)
	for group in [["COMPUTING",["processor","processor_mk2","security"]],["POWER & COOLING",["collector","generator","capacitor","battery","regulator","resistor","cooler"]],["RESOURCES & LOGISTICS",["extractor","hub"]]]:
		var group_box = VBoxContainer.new()
		catalog.add_child(group_box)
		_section(group_box,group[0])
		catalog_groups.append({"box":group_box,"kinds":group[1]})
		for kind in group[1]:
			var b: Button = _item_button(group_box,kind,_choose_blueprint.bind(kind))
			b.tooltip_text = Items.DESCRIPTION[kind]
			blueprint_cards[kind] = b
	var craft = _workshop_page(content)
	var intro: VBoxContainer = _card(craft)
	var row = HBoxContainer.new()
	intro.add_child(row)
	recipe_icon = _item_icon(row,"processor")
	recipe_title = _label(row)
	recipe_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	recipe_title.add_theme_font_size_override("font_size",19)
	recipe_description = _label(intro)
	inventory_label = _label(intro)
	_section(craft,"1   FABRICATE A PART")
	craft_location = _label(craft)
	craft_location_button = _button(craft,"Switch fabrication location",_toggle_craft_location)
	var ingredients = _card(craft)
	for i in range(Model.MATERIALS.size()):
		var ingredient = HBoxContainer.new()
		ingredients.add_child(ingredient)
		var icon: TextureRect = _item_icon(ingredient,Model.SYMBOLS[i])
		icon.custom_minimum_size = Vector2(26,26)
		var value: Label = _label(ingredient)
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		recipe_rows.append(value)
	var quantity_row = HBoxContainer.new()
	craft.add_child(quantity_row)
	quantity_minus = _button(quantity_row,"−",_change_quantity.bind(-1))
	quantity_label = _label(quantity_row)
	quantity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quantity_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quantity_plus = _button(quantity_row,"+",_change_quantity.bind(1))
	craft_hint = _label(craft)
	craft_button = _order_button(craft,"Craft one part","fabricate")
	install_shortcut = _button(craft,"Install finished part",_open_install)
	region_controls = VBoxContainer.new()
	craft.add_child(region_controls)
	_section(region_controls,"REGIONAL SUPPLY HUB")
	supply_hint = _label(region_controls)
	supply_button = _button(region_controls,"Ship recipe materials here",_supply_hub)
	return_raw_button = _button(region_controls,"Return raw materials to core",_return_hub.bind(false))
	return_part_button = _button(region_controls,"Return selected part to core",_return_hub.bind(true))
	auto_button = _button(region_controls,"Auto stock",_toggle_hub_auto)
	var orders = _workshop_page(content)
	_section(orders,"MANUFACTURING & CONSTRUCTION")
	queue_label = _label(orders)
	empty_orders = _label(_card(orders))
	empty_orders.text = "No active orders. Craft a component to get started."
	orders_shortcut = _button(orders,"Install finished part",_open_install)
	for i in range(Model.MAX_JOBS):
		var card: VBoxContainer = _card(orders)
		var name: Label = _label(card)
		name.add_theme_color_override("font_color",Color("#75f5df"))
		var progress: ProgressBar = _meter(card,Color("#71cfc0"))
		var info: Label = _label(card)
		var cancel = Button.new()
		cancel.text = "Cancel order"
		cancel.custom_minimum_size.y = 36
		card.add_child(cancel)
		cancel.pressed.connect(func(): _request_cancel_card(i))
		order_cards.append({"panel":card.get_parent(),"name":name,"progress":progress,"info":info,"cancel":cancel,"job":null})
	# Individual cancellation controls are enough; avoid competing actions.
	cancel_button = _button(orders,"Cancel oldest order",_cancel_job)
	cancel_button.hide()
	cancel_worker_button = _button(orders,"Cancel selected worker's order",_cancel_worker_job)
	cancel_worker_button.hide()
	var install = _workshop_page(content)
	var intro_install: VBoxContainer = _card(install)
	var install_row = HBoxContainer.new()
	intro_install.add_child(install_row)
	install_icon = _item_icon(install_row,"processor")
	install_title = _label(install_row)
	install_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	install_title.add_theme_font_size_override("font_size",18)
	install_stock = _label(intro_install)
	install_cost = _label(intro_install)
	_section(install,"INSTALL ON CIRCUIT")
	selection_card = _label(install)
	site_button = _button(install,"Next empty socket",_next_socket)
	placement_button = _button(install,"Pick socket on circuit",_toggle_placement)
	place_hint = _label(install)
	place_button = _order_button(install,"Install part","place")
	_section(install,"PROCESSOR UPGRADE")
	replace_hint = _label(install)
	replace_button = _order_button(install,"Upgrade / replace processor","replace")
	# Keep only the visible workshop page in the scroll layout.
	for i in range(workshop_pages.size()):
		workshop_pages[i].visible = i == 0
		workshop_nav[i].set_pressed_no_signal(i == 0)

func _make_stock(parent: VBoxContainer) -> void:
	_section(parent,"INVENTORY")
	stock_location = _label(parent)
	stock_switch = _button(parent,"View selected hub",_toggle_stock_location)
	stock_summary = _label(parent)
	var nav = HBoxContainer.new()
	parent.add_child(nav)
	for i in range(2):
		var b: Button = _button(nav,["Materials","Parts"][i],_show_stock.bind(i))
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stock_nav.append(b)
	stock_scroll = _inner_scroll(parent)
	var content: VBoxContainer = _scroll_content(stock_scroll)
	var raw_page = VBoxContainer.new()
	content.add_child(raw_page)
	stock_pages.append(raw_page)
	var grid = GridContainer.new()
	grid.columns = 2
	raw_page.add_child(grid)
	for i in range(Model.MATERIALS.size()):
		var tile: VBoxContainer = _card(grid)
		var row = HBoxContainer.new()
		tile.add_child(row)
		_item_icon(row,Model.SYMBOLS[i])
		var label: Label = _label(row)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stock_materials.append(label)
	var part_page = VBoxContainer.new()
	content.add_child(part_page)
	stock_pages.append(part_page)
	owned_button = _button(part_page,"Show owned parts only",_toggle_owned)
	stock_count_label = _label(part_page)
	stock_empty = _label(_card(part_page))
	stock_empty.text = "No finished parts here. Open Build to craft components."
	for kind in Model.COST:
		var b: Button = _item_button(part_page,kind,_stock_select.bind(kind))
		stock_parts[kind] = b
	for i in range(stock_pages.size()):
		stock_pages[i].visible = i == 0
		stock_nav[i].set_pressed_no_signal(i == 0)

func _show_stock(mode: int) -> void:
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused != null and stock_pages[stock_mode].is_ancestor_of(focused):
		focused.release_focus()
	stock_mode = mode
	for i in range(stock_pages.size()):
		stock_pages[i].visible = i == mode
		stock_nav[i].set_pressed_no_signal(i == mode)
	stock_scroll.set_deferred("scroll_vertical",0)
	_refresh_if_ready()

func _filter_catalog(query: String) -> void:
	var needle: String = query.strip_edges().to_lower()
	for group in catalog_groups:
		var any: bool = false
		for kind in group.kinds:
			var match_text: bool = needle.is_empty() or Items.NAMES[kind].to_lower().contains(needle) or Items.DESCRIPTION[kind].to_lower().contains(needle)
			blueprint_cards[kind].visible = match_text
			any = any or match_text
		group.box.visible = any

func _toggle_owned() -> void:
	stock_owned_only = not stock_owned_only

func _change_quantity(delta: int) -> void:
	craft_quantity = clampi(craft_quantity+delta,1,Model.MAX_JOBS)

func _toggle_placement() -> void:
	placement_mode = not placement_mode
	if placement_mode:
		status.text = "Click a green adjacent socket; then confirm Install"
	else:
		status.text = "Socket picking cancelled"
	queue_redraw()

func _order_button(parent: Control, caption: String, mode: String) -> Button:
	var b = Button.new()
	b.text = caption
	b.custom_minimum_size.y = 36
	parent.add_child(b)
	b.pressed.connect(func():
		# Freeze the actual selection shown at the moment of click.
		var site = socket_preview if mode == "place" else null
		_run_action(_submit_order.bind(mode,chosen_kind,_craft_worker(),selected,site,craft_quantity)))
	return b

func _toggle_stock_location() -> void:
	stock_hub_view = not stock_hub_view

func _toggle_craft_location() -> void:
	craft_at_core = not craft_at_core

func _craft_worker() -> int:
	return selected if not craft_at_core and model.hub_stock.has(selected) else 0

func _next_socket() -> void:
	if selected < 0 or selected >= model.nodes.size():
		return
	if socket_preview != null:
		var direction: Vector2i = socket_preview-model.nodes[selected].pos
		var index: int = Model.DIRECTIONS.find(direction)
		socket_index = (index+1)%4
	else:
		socket_index = (socket_index+1)%4

func _socket() -> Variant:
	if selected < 0 or selected >= model.nodes.size() or model.nodes[selected].retired:
		return null
	for offset in range(4):
		var pos: Vector2i = model.nodes[selected].pos+Model.DIRECTIONS[(socket_index+offset)%4]
		if not model.occupied.has(pos) and not model._reserved_position(pos):
			return pos
	return null

func _request_cancel_card(index: int) -> void:
	var job = order_cards[index].job
	if job != null:
		_run_action(_cancel_order.bind(job))

func _cancel_order(job: Dictionary) -> void:
	if not _at_boundary():
		return
	for i in range(model.jobs.size()):
		if is_same(model.jobs[i],job):
			model.cancel_job(i)
			status.text = "Order cancelled; applicable reservations returned"
			return
	status.text = "Order already completed"

func _refresh_workshop() -> void:
	var kind: String = chosen_kind
	var cost: Array = Model.COST[kind]
	var worker: int = _craft_worker()
	var source: Array = model.stock if worker == 0 else model.hub_stock[worker]
	for key in blueprint_cards:
		var available: bool = model.blueprint_unlocked(key)
		var button: Button = blueprint_cards[key]
		var caption: String = "%s\n%s" % [Items.NAMES[key],"%d parts available" % model.total_parts(key) if available else "Research required"]
		if button.text != caption:
			button.text = caption
		button.tooltip_text = Items.DESCRIPTION[key]
	recipe_title.text = Items.NAMES[kind]
	recipe_icon.texture = Items.texture(kind)
	recipe_description.text = Items.DESCRIPTION[kind]
	var total: int = model.total_parts(kind)
	inventory_label.text = "%d finished parts available" % total
	install_title.text = Items.NAMES[kind]
	install_icon.texture = Items.texture(kind)
	install_stock.text = "%d finished parts available across circuit" % total
	install_cost.text = "%d Bits per installation · %d spendable" % [cost[0],maxi(0,model.bits-Model.REPAIR_BITS)]
	install_shortcut.disabled = total == 0
	orders_shortcut.disabled = total == 0
	orders_shortcut.text = "Install %s (%d ready)" % [Items.NAMES[kind],total]
	craft_location.text = "Factory: %s · %d powered ticks / part" % ["Core" if worker == 0 else "Hub #%d" % worker,Model.FABRICATE_TICKS]
	craft_location_button.visible = model.hub_stock.has(selected)
	craft_location_button.text = "Use selected hub instead" if worker == 0 else "Use core instead"
	for i in range(recipe_rows.size()):
		var needed: int = cost[i+1]*craft_quantity if i+1 < cost.size() else 0
		var row: Control = recipe_rows[i].get_parent()
		row.visible = needed > 0
		var available: int = maxi(0,source[i]-(Model.REPAIR_COPPER if worker == 0 and i == 0 else 0))
		recipe_rows[i].text = "%s  %d / %d%s" % [Model.MATERIALS[i],available,needed,"   Ready" if available >= needed else "   Missing %d" % (needed-available)]
		recipe_rows[i].modulate = Color("#b6edd2") if available >= needed else Color("#ffb2a5")
	quantity_label.text = "%d part%s" % [craft_quantity,"s" if craft_quantity != 1 else ""]
	quantity_minus.disabled = craft_quantity <= 1
	quantity_plus.disabled = craft_quantity >= Model.MAX_JOBS
	var blocker: String = model.fabrication_blocker(kind,worker,craft_quantity)
	craft_hint.text = "%d work units · materials reserved now" % (Model.FABRICATE_TICKS*craft_quantity) if blocker.is_empty() else blocker
	craft_button.disabled = not blocker.is_empty()
	craft_button.text = "Craft %d × %s" % [craft_quantity,Items.NAMES[kind]]
	socket_preview = _socket()
	var plan: Dictionary = model.installation_preview(kind,selected,false,socket_preview)
	var swap: Dictionary = model.installation_preview(kind,selected,true)
	selection_card.text = "Select an anchor chip on the circuit." if selected < 0 or selected >= model.nodes.size() else "Anchor #%d · %s" % [selected,Items.NAMES.get(model.nodes[selected].kind,"Core")]
	site_button.disabled = socket_preview == null
	placement_button.disabled = socket_preview == null
	placement_button.text = "Cancel socket picking" if placement_mode else "Pick socket on circuit"
	site_button.text = "Socket %s · change" % str(socket_preview) if socket_preview != null else "No empty adjacent socket"
	place_hint.text = "%d Bits + one part · %d work units · source #%d" % [cost[0],plan.total,plan.source] if plan.reason.is_empty() else "%d Bits + one part · %s" % [cost[0],plan.reason]
	replace_hint.text = "%d Bits + one part · %d work units" % [cost[0],swap.total] if swap.reason.is_empty() else swap.reason
	place_button.disabled = not plan.reason.is_empty()
	replace_button.disabled = not swap.reason.is_empty()
	region_controls.visible = model.hub_stock.has(selected)
	var supply_reason: String = model.supply_blocker(kind,selected)
	supply_hint.text = "Reserve one recipe from core; shipment needs power." if supply_reason.is_empty() else supply_reason
	supply_button.disabled = not supply_reason.is_empty()
	return_raw_button.disabled = not model._live_hub(selected) or model._stock_count(model.hub_stock.get(selected,[])) == 0 or model.jobs.size() >= Model.MAX_JOBS
	return_part_button.disabled = not model._live_hub(selected) or model.hub_parts.get(selected,{}).get(kind,0) == 0 or model.jobs.size() >= Model.MAX_JOBS
	auto_button.text = "Stop auto stock" if model.hub_auto.has(selected) else "Auto stock this blueprint"
	auto_button.disabled = not model.hub_stock.has(selected) or (not model.hub_auto.has(selected) and (not model._live_hub(selected) or not model.blueprint_unlocked(kind)))
	queue_label.text = "%d / %d orders · %d worker lanes" % [model.jobs.size(),Model.MAX_JOBS,model.active_workers()]
	empty_orders.get_parent().get_parent().visible = model.jobs.is_empty()
	workshop_nav[2].text = "Orders %d" % model.jobs.size()
	for i in range(order_cards.size()):
		var card: Dictionary = order_cards[i]
		card.panel.visible = i < model.jobs.size()
		card.job = null
		if i >= model.jobs.size():
			continue
		var job: Dictionary = model.jobs[i]
		card.job = job
		var mode: String = {"fabricate":"Craft","place":"Install","replace":"Replace","supply":"Supply","return":"Return materials","return_part":"Return part"}.get(job.mode,job.mode)
		card.name.text = "%s · %s" % [mode,Items.NAMES.get(job.kind,job.kind)]
		card.progress.max_value = job.total
		card.progress.value = job.done
		var lane: String = "Waiting for earlier order" if model.first_worker_job(job.worker) != i else ("Needs power / repair" if model.nodes[job.worker].health <= 0.0 or model.nodes[job.worker].energy < Model.BUILD_ENERGY or model.nodes[job.worker].isolated else "Ready worker · power permitting")
		if job.mode in ["place","replace"] and job.source > 0 and (not model._live_hub(job.source) or model.nodes[job.source].isolated):
			lane = "Source hub unavailable"
		card.info.text = "#%d · %s\n%d / %d work · %d%%" % [job.worker,lane,job.done,job.total,int(100.0*job.done/job.total)]
		card.cancel.text = "Cancel & refund" if job.done == 0 else ("Scrap started craft" if job.mode == "fabricate" else "Cancel shipment" if job.mode in ["supply","return","return_part"] else "Cancel (return part)")
		card.cancel.tooltip_text = "Unstarted craft refunds materials; started craft is scrapped. Installation returns the part; Bits refunded only before work starts."
	cancel_button.disabled = model.jobs.is_empty()
	cancel_worker_button.disabled = model.first_worker_job(selected) < 0

func _refresh_stock() -> void:
	var local: bool = stock_hub_view and model.hub_stock.has(selected)
	var materials: Array = model.hub_stock[selected] if local else model.stock
	var parts: Dictionary = model.hub_parts[selected] if local else model.inventory
	stock_location.text = "Regional hub #%d" % selected if local else "Central inventory"
	stock_switch.visible = model.hub_stock.has(selected)
	stock_switch.text = "View core inventory" if local else "View selected hub"
	stock_summary.text = "%d / %d raw committed · %d / %d parts committed" % [model.hub_committed(selected),Model.HUB_CAPACITY,model.hub_parts_committed(selected),Model.HUB_PART_CAPACITY] if local else "%d Bits · %d raw units · %d finished parts\n%d Cu and %d Bits reserved for repairs" % [model.bits,model._stock_count(materials),model._part_count(parts),Model.REPAIR_COPPER,Model.REPAIR_BITS]
	for i in range(stock_materials.size()):
		stock_materials[i].text = "%s\n%d" % [Model.MATERIALS[i],materials[i]]
	stock_count_label.text = "%d finished parts at this location" % model._part_count(parts)
	stock_empty.get_parent().get_parent().visible = model._part_count(parts) == 0
	owned_button.text = "Show all components" if stock_owned_only else "Show owned parts only"
	stock_nav[1].text = "Parts %d" % model._part_count(parts)
	for key in stock_parts:
		var button: Button = stock_parts[key]
		button.text = "%s\n%d here · %d total" % [Items.NAMES[key],parts.get(key,0),model.total_parts(key)]
		button.visible = not stock_owned_only or parts.get(key,0) > 0

func _install_input_actions() -> void:
	var actions: Array = ["circuit_left","circuit_right","circuit_up","circuit_down","circuit_zoom_in","circuit_zoom_out"]
	var keys: Array = [KEY_A,KEY_D,KEY_W,KEY_S,KEY_E,KEY_Q]
	var axes: Array = [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y,JOY_AXIS_LEFT_Y,JOY_AXIS_TRIGGER_RIGHT,JOY_AXIS_TRIGGER_LEFT]
	for i in range(actions.size()):
		var name: String = actions[i]
		if InputMap.has_action(name):
			continue
		InputMap.add_action(name,0.25)
		var key = InputEventKey.new()
		key.physical_keycode = keys[i]
		InputMap.action_add_event(name,key)
		var axis = InputEventJoypadMotion.new()
		axis.axis = axes[i]
		axis.axis_value = -1.0 if i in [0,2] else 1.0
		InputMap.action_add_event(name,axis)

func _make_theme() -> Theme:
	var theme = Theme.new()
	theme.default_font_size = 15
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#101b25")
	panel_style.border_color = Color("#2a424c")
	panel_style.set_border_width_all(1)
	panel_style.content_margin_left = 12
	panel_style.content_margin_right = 12
	panel_style.content_margin_top = 6
	panel_style.content_margin_bottom = 6
	theme.set_stylebox("panel","PanelContainer",panel_style)
	theme.set_stylebox("panel","TabContainer",panel_style)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style = StyleBoxFlat.new()
		style.bg_color = Color("#20323f") if state == "normal" else (Color("#23564f") if state == "pressed" else Color("#29444d") if state in ["hover","focus"] else Color("#15212a"))
		style.border_color = Color("#65ddc8") if state == "focus" else Color("#34505b")
		style.set_border_width_all(1)
		style.set_corner_radius_all(5)
		style.content_margin_left = 10
		style.content_margin_right = 10
		style.content_margin_top = 5
		style.content_margin_bottom = 5
		theme.set_stylebox(state,"Button",style)
	theme.set_color("font_color","Label",Color("#d7e7eb"))
	theme.set_color("font_color","Button",Color("#d7e7eb"))
	theme.set_color("font_disabled_color","Button",Color("#78868c"))
	theme.set_color("font_selected_color","TabContainer",Color("#82f2d4"))
	theme.set_color("font_unselected_color","TabContainer",Color("#9aabb5"))
	theme.set_color("font_hovered_color","TabContainer",Color("#e3fcf5"))
	theme.set_constant("separation","VBoxContainer",8)
	theme.set_constant("separation","HBoxContainer",5)
	theme.set_font_size("font_size","TabContainer",14)
	return theme

func _page(page_name: String) -> VBoxContainer:
	var scroll = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.name = page_name
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	tabs.add_child(scroll)
	var column = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(column)
	return column

func _label(parent: Control) -> Label:
	var label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func _section(parent: Control, title_text: String) -> void:
	var label: Label = _label(parent)
	label.text = title_text
	label.add_theme_color_override("font_color",Color("#75f5df"))
	label.add_theme_font_size_override("font_size",13)

func _toggle_pause() -> void:
	paused = not paused
	_refresh_if_ready()

func _set_max() -> void:
	max_mode = true
	paused = false
	_refresh_if_ready()

func _fit_circuit() -> void:
	follow = true

func _zoom_center(factor: float) -> void:
	follow = false
	camera.zoom = Vector2.ONE * clampf(camera.zoom.x*factor,0.015,5.0)
	camera.force_update_scroll()
	if not model.step_pending:
		queue_redraw()

func _toggle_dock() -> void:
	dock.visible = not dock.visible
	dock_button.text = "Hide panel" if dock.visible else "Show panel"

func _refresh_if_ready() -> void:
	if not model.step_pending and is_instance_valid(sharing_button):
		_refresh()
		queue_redraw()


func _refresh_catalog() -> void:
	var lines: PackedStringArray = ["COMPONENT BLUEPRINTS"]
	for kind in Model.COST:
		if not model.blueprint_unlocked(kind):
			lines.append("LOCKED — %s" % kind.capitalize())
			continue
		var cost: Array = Model.COST[kind]
		var materials: PackedStringArray = []
		for i in range(cost.size()-1):
			if cost[i+1] > 0:
				materials.append("%s:%d" % [Model.SYMBOLS[i],cost[i+1]])
		lines.append("%s | %d Bits | %s | Stock %d" % [kind.capitalize(),cost[0]," ".join(materials),model.total_parts(kind)])
	if model.blueprint_unlocked("processor_mk2"):
		lines.append("MK II discovered at tick %d by #%d" % [model.research.discovered_tick,model.research.inventor])
	else:
		lines.append("MK II trial progress: %d/%d" % [model.research.trial_samples,Model.RESEARCH_SAMPLES])
	discovery_label.text = "\n".join(lines)

func _refresh_history() -> void:
	history_graph.update_samples(model.history,"components")
	if model.history.size() >= 2:
		var first: Dictionary = model.history[maxi(0,model.history.size()-120)]
		var last: Dictionary = model.history.back()
		var dt: int = last.tick-first.tick
		history_summary.text = "%d components · %+d over %d ticks\n%.1f work/tick · %+d Bits" % [last.components,last.components-first.components,dt,float(last.work-first.work)/float(maxi(1,dt)),last.bits-first.bits]
	else:
		history_summary.text = "Collecting growth history…"
	var lines: PackedStringArray = ["ORGANISM HISTORY  |  Seed %d" % model.seed_value,"Tick      Nodes      Bits      Work      Infected"]
	for i in range(maxi(0,model.history.size()-12),model.history.size()):
		var s: Dictionary = model.history[i]
		lines.append("%d       %d       %d       %d       %d" % [s.tick,s.components,s.bits,s.work,s.infected])
	lines.append("Recent events:")
	for i in range(mini(8,model.events.size())):
		lines.append(model.events[i])
	history_label.text = "\n".join(lines)

func _button(parent: Control, caption: String, action: Callable) -> Button:
	var b = Button.new()
	b.text = caption
	b.custom_minimum_size.y = 36
	b.pressed.connect(func(): _run_action(action))
	parent.add_child(b)
	return b

func _run_action(action: Callable) -> void:
	# Queue model-changing clicks rather than dropping them during a slice.
	if model.step_pending:
		if deferred_actions.size() < 8:
			deferred_actions.append(action)
			status.text = "Action queued for tick boundary"
		else:
			status.text = "Action queue full; retry after this tick"
		return
	action.call()
	_refresh_if_ready()

func _at_boundary() -> bool:
	if model.step_pending:
		status.text = "Finishing simulation tick; retry at the next boundary"
		return false
	return true

func _center_selection() -> void:
	if selected < 0 or selected >= model.nodes.size() or model.nodes[selected].retired:
		return
	follow = false
	camera.zoom = Vector2.ONE*maxf(camera.zoom.x,0.8)
	var offset = Vector2(DOCK_WIDTH*0.5 if dock.visible else 0.0,-9.0)
	camera.position = Vector2(model.nodes[selected].pos)*CELL+offset/camera.zoom
	camera.force_update_scroll()

func _select_parent() -> void:
	if selected > 0 and selected < model.nodes.size() and not model.nodes[selected].retired:
		selected = model.nodes[selected].parent
		_center_selection()

func _repair_chip(id: int) -> void:
	var reason: String = model.repair_blocker(id)
	status.text = "Component repaired" if reason.is_empty() and model.repair_selected(id) else reason

func _cycle_reconnect() -> void:
	reconnect_index += 1

func _reconnect_chip(id: int, target: int) -> void:
	var reason: String = model.reconnect_blocker(id,target)
	status.text = "Connection changed to #%d" % target if reason.is_empty() and model.reconnect_selected(id,target) else reason

func _refresh_maintenance() -> void:
	var valid: bool = selected >= 0 and selected < model.nodes.size() and not model.nodes[selected].retired
	selection_actions.get_parent().visible = valid and selected > 0
	center_button.disabled = not valid
	parent_button.disabled = not valid or selected == 0
	var reason: String = model.repair_blocker(selected)
	repair_button.text = "Repair · %d Bits + %d Cu" % [Model.REPAIR_BITS,Model.REPAIR_COPPER]
	repair_button.disabled = not reason.is_empty()
	repair_hint.text = "Restore up to 35 health (failed chip to 65%)" if reason.is_empty() else reason
	if selected != reconnect_anchor:
		reconnect_anchor = selected
		reconnect_index = 0
	var options: Array[int] = model.reconnect_options(selected)
	reconnect_target = options[posmod(reconnect_index,options.size())] if not options.is_empty() else -1
	reconnect_next.visible = options.size() > 1
	reconnect_button.disabled = reconnect_target < 0
	reconnect_button.text = "Reconnect · %d Bits + %d Cu" % [Model.REROUTE_BITS,Model.REROUTE_COPPER]
	reconnect_hint.text = "New upstream #%d · supply %.1f (estimated)" % [reconnect_target,model.nodes[reconnect_target].energy] if reconnect_target >= 0 else "No affordable powered alternate link"

func _damage_selected() -> void:
	if _at_boundary():
		if selected <= 0 or selected >= model.nodes.size() or model.nodes[selected].health <= 0.0:
			status.text = "Select a living non-core component"
			return
		model.damage(selected)
		status.text = "Disabled component #%d" % selected

func _cancel_job() -> void:
	if _at_boundary():
		model.cancel_job(0)

func _cancel_worker_job() -> void:
	if _at_boundary():
		var index: int = model.first_worker_job(selected)
		if index >= 0:
			model.cancel_job(index)
			status.text = "Selected worker job cancelled"

func _toggle_power_plan() -> void:
	if not _at_boundary():
		return
	var enable: bool = not model.power_regions.has(selected)
	if model.set_power_region(selected,enable):
		status.text = "Regional planning enabled" if enable else "Regional planning disabled"
	else:
		status.text = "Select a working component; up to 32 anchors"

func _toggle_hub_auto() -> void:
	if not _at_boundary():
		return
	var kind: String = chosen_kind
	var enable: bool = not model.hub_auto.has(selected)
	if model.set_hub_auto(selected,kind if enable else ""):
		status.text = "Auto stock: %s (target 2)" % kind if enable else "Auto stock disabled; existing jobs retained"
	else:
		status.text = "Select a working hub and unlocked blueprint"

func _return_hub(part: bool) -> void:
	if not _at_boundary():
		return
	var kind: String = chosen_kind
	var ok: bool = model.queue_return_part(kind,selected) if part else model.queue_return(selected)
	status.text = "Return shipment queued" if ok else "Select a stocked hub; check queue"

func _supply_hub() -> void:
	if not _at_boundary():
		return
	var kind: String = chosen_kind
	var reason: String = model.supply_blocker(kind,selected)
	var ok: bool = reason.is_empty() and model.queue_supply(kind,selected)
	status.text = "Recipe materials in transit" if ok else reason

func _submit_order(mode: String, kind: String, worker: int, anchor: int, site: Variant, quantity: int) -> void:
	if not _at_boundary():
		return
	var reason: String = model.fabrication_blocker(kind,worker,quantity) if mode == "fabricate" else model.installation_preview(kind,anchor,mode == "replace",site).reason
	if not reason.is_empty():
		status.text = reason
		return
	# Never silently replace a clicked socket with a different site.
	if mode == "place" and site == null:
		status.text = "Choose an empty socket first"
		return
	var ok: bool = model.queue_fabrication(kind,worker,quantity) if mode == "fabricate" else model.queue_install(kind,anchor,mode == "replace",site)
	status.text = "%s queued · see Orders" % Items.NAMES[kind] if ok else "Order changed; review requirements"
	if ok:
		placement_mode = false
		craft_quantity = 1
		_show_workshop(2)

func _toggle_mutation() -> void:
	if _at_boundary():
		model.mutation_enabled = not model.mutation_enabled
		status.text = "Fictional variation enabled" if model.mutation_enabled else "New variation disabled; existing variants remain"

func _toggle_neural() -> void:
	if _at_boundary():
		model.set_neural_enabled(not model.neural_enabled)
		status.text = "Neural network enabled" if model.neural_enabled else "Neural network disabled (control mode)"

func _toggle_power_distribution() -> void:
	if _at_boundary():
		model.demand_power_enabled = not model.demand_power_enabled
		status.text = "Demand-weighted power sharing" if model.demand_power_enabled else "Equal power sharing"

func _toggle_growth_learning() -> void:
	if _at_boundary():
		model.growth_learning_enabled = not model.growth_learning_enabled
		status.text = "Construction preference enabled" if model.growth_learning_enabled else "Construction preference disabled; observations retained"

func _toggle_sharing() -> void:
	if _at_boundary():
		model.sharing_enabled = not model.sharing_enabled
		status.text = "Peer learning enabled" if model.sharing_enabled else "New peer learning disabled; prior experience retained"

func _toggle_care() -> void:
	if _at_boundary():
		model.adaptive_care = not model.adaptive_care
		status.text = "Adaptive recovery enabled" if model.adaptive_care else "Standard treatment enabled"

func _inject() -> void:
	if not _at_boundary():
		return
	var ok: bool = model.inject_infection(selected,infection_picker.get_selected_id())
	status.text = "Simulated infection injected" if ok else "Select a healthy, uninfected component"

func _set_speed(value: float) -> void:
	max_mode = false
	speed = value
	paused = false

func _dismantle() -> void:
	if not _at_boundary():
		return
	if model.dismantle(selected):
		selected = -1
		status.text = "Component dismantled"
	else:
		status.text = "Only unreserved leaf components can be dismantled"

func _monitor_runtime() -> Dictionary:
	return {"slot":["Main","Lab A","Lab B"][active_slot],"paused":paused,"speed_multiplier":speed,"max_mode":max_mode,"measured_ticks_per_second":measured_tps,"last_tick_cpu_ms":last_tick_ms,"draw_cpu_ms":draw_ms,"rendered_items":drawn_items,"frame_budget_us":budget,"fps":Engine.get_frames_per_second(),"viewport":[get_viewport_rect().size.x,get_viewport_rect().size.y],"zoom":camera.zoom.x,"overlay":overlay,"selected_component":selected,"last_completed_power_tick":monitor_last_tick,"godot_version":Engine.get_version_info().get("string","unknown"),"platform":OS.get_name(),"session_seconds":elapsed}

func _sample_monitor() -> void:
	# Small periodic aggregate, no full-circuit traversal or disk write.
	if not monitor_samples.is_empty() and monitor_samples.back().tick == model.tick:
		return
	monitor_samples.append({"tick":model.tick,"session_seconds":elapsed,"components":model.occupied.size(),"bits":model.bits,"stock":model.stock.duplicate(),"work":model.work_total,"recovery":model.recovery_active,"remote_trips":model.remote_trips,"remote_units":model.remote_units.duplicate(),"signal_ok":model.signals_ok,"signal_failed":model.signals_failed,"ticks_per_second":measured_tps,"tick_cpu_ms":last_tick_ms})
	if monitor_samples.size() > 120:
		monitor_samples.pop_front()

func _export_monitor(automatic: bool = false) -> void:
	if not _at_boundary():
		return
	_sample_monitor()
	var slot_name: String = ["main","lab-a","lab-b"][active_slot]
	var path: String = Monitor.DIRECTORY+"/evolvium-"+slot_name+("-latest.json" if automatic else "-tick-%d.json" % model.tick)
	var err: Error = Monitor.write(model,_monitor_runtime(),monitor_samples,path)
	monitor_elapsed = 0.0
	if err == OK:
		monitor_last_path = path
		monitor_last_error = ""
		if not automatic:
			status.text = "Monitor report exported at tick %d" % model.tick
	else:
		monitor_last_error = "Report could not be written: error %d" % err
		status.text = monitor_last_error
	_refresh_monitor_label()

func _toggle_monitor() -> void:
	monitor_auto = not monitor_auto
	monitor_elapsed = 0.0
	if monitor_auto:
		_export_monitor(true)
	_refresh_monitor_label()

func _open_monitor_folder() -> void:
	var path: String = ProjectSettings.globalize_path(Monitor.DIRECTORY)
	var err: Error = DirAccess.make_dir_recursive_absolute(path)
	if err == OK:
		err = OS.shell_open(path)
	status.text = "Monitor folder: "+path if err == OK else "Cannot open folder; path: "+path

func _refresh_monitor_label() -> void:
	monitor_auto_button.text = "Auto report: every 60s" if monitor_auto else "Auto report: off"
	if not monitor_last_error.is_empty():
		monitor_label.text = monitor_last_error
	elif not monitor_last_path.is_empty():
		monitor_label.text = "Last report: "+monitor_last_path.get_file()+"\nLocal only · use Open monitor folder"
	else:
		monitor_label.text = "JSON reports stay local. Share a report manually."

func _save_current() -> Error:
	if not allow_autosave:
		return ERR_UNAVAILABLE
	return Storage.write(model,Storage.slot_path(active_slot))

func _save() -> void:
	if not allow_autosave:
		status.text = "Save unavailable; existing files protected"
		return
	if model.step_pending:
		save_requested = true
		status.text = "Save queued for completed tick"
		return
	save_requested = false
	var err: Error = _save_current()
	status.text = "Saved at tick %d" % model.tick if err == OK else "Save unavailable/error %d" % err

func _activate_slot(slot: int, loaded_model) -> void:
	model = loaded_model
	active_slot = slot
	allow_autosave = true
	paused = true
	selected = -1
	follow = true
	accumulator = 0.0
	autosave = 0.0
	ticks_window = 0
	window_time = 0.0
	measured_tps = 0.0
	last_tick_ms = 0.0
	tick_cpu_us = 0
	save_requested = false
	monitor_samples.clear()
	monitor_last_tick = -1
	monitor_elapsed = 0.0
	monitor_sample_elapsed = 0.0
	monitor_last_path = ""
	monitor_last_error = ""
	_refresh_monitor_label()
	status.text = "Opened %s (paused)" % slot_picker.get_item_text(slot)

func _open_slot() -> void:
	if not _at_boundary():
		return
	var slot: int = slot_picker.selected
	if slot == active_slot:
		status.text = "This slot is already open"
		return
	var loaded_model = Model.new(0)
	if not Storage.load_into(loaded_model,Storage.slot_path(slot)):
		status.text = "Slot empty or unreadable; no files changed"
		return
	if allow_autosave and _save_current() != OK:
		status.text = "Current save failed; switch cancelled"
		return
	_activate_slot(slot,loaded_model)

func _clone_slot() -> void:
	if not _at_boundary():
		return
	var slot: int = slot_picker.selected
	if slot <= 0 or slot == active_slot or not allow_autosave:
		status.text = "Choose an unused laboratory slot"
		return
	var copy = Model.new(0)
	if not copy.restore(model.snapshot()):
		status.text = "Clone validation failed"
		return
	if Storage.slot_exists(Storage.slot_path(slot)):
		status.text = "Laboratory already exists; open it instead"
		return
	if _save_current() != OK:
		status.text = "Current save failed; clone cancelled"
		return
	if Storage.clone_new(copy,Storage.slot_path(slot)) != OK:
		status.text = "Clone save failed"
		return
	_activate_slot(slot,copy)

func _process(delta: float) -> void:
	elapsed += delta
	if not paused:
		accumulator = minf(1.0,accumulator+minf(delta,0.25)*speed)
	var start: int = Time.get_ticks_usec()
	var count: int = 0
	var resumed: bool = model.step_pending
	while (model.step_pending or (not paused and (max_mode or accumulator >= 0.2))) and count < 64 and Time.get_ticks_usec()-start < budget:
		var slice_start: int = Time.get_ticks_usec()
		if not model.step_pending:
			model.begin_step()
		var finished: bool = model.advance_step(64)
		tick_cpu_us += Time.get_ticks_usec()-slice_start
		if finished:
			last_tick_ms = float(tick_cpu_us)/1000.0
			monitor_last_tick = model.tick
			tick_cpu_us = 0
			accumulator = maxf(0.0,accumulator-0.2)
			count += 1
			ticks_window += 1
			if resumed or not deferred_actions.is_empty() or save_requested or (autosave >= 30.0 and allow_autosave):
				break
	window_time += delta
	if window_time >= 1.0:
		measured_tps = float(ticks_window)/window_time
		window_time = 0.0
		ticks_window = 0
	# Directional controls work outside GUI focus; joypad left stick pans
	# and triggers zoom. D-pad/accept retain normal GUI navigation.
	var stick: Vector2 = Input.get_vector("circuit_left","circuit_right","circuit_up","circuit_down",0.25)
	if stick.length_squared() > 0.0 and not (get_viewport().gui_get_focus_owner() is LineEdit):
		follow = false
		camera.position += stick*delta*520.0/camera.zoom
	var zoom_axis: float = Input.get_action_strength("circuit_zoom_in")-Input.get_action_strength("circuit_zoom_out")
	if absf(zoom_axis) > 0.1 and not (get_viewport().gui_get_focus_owner() is LineEdit):
		_zoom_center(pow(1.7,zoom_axis*delta))
	if follow:
		var view: Vector2 = get_viewport_rect().size
		var dock_width: float = DOCK_WIDTH if dock.visible else 0.0
		var target: float = clampf(minf(view.x-dock_width,view.y-94.0)*0.44/(maxf(3.0,model.radius+1.0)*CELL),0.015,2.2)
		camera.zoom = camera.zoom.lerp(Vector2.ONE*target,minf(delta*2.0,1.0))
		camera.position = camera.position.lerp(Vector2(dock_width/2.0,9.0)/camera.zoom,minf(delta*4.0,1.0))
	controller_marker.visible = controller_cursor
	if controller_cursor:
		controller_marker.position = _controller_point()-controller_marker.size*0.5
	autosave += delta
	monitor_elapsed += delta
	monitor_sample_elapsed += delta
	ui_elapsed += delta
	render_elapsed += delta
	if not model.step_pending:
		while not deferred_actions.is_empty():
			var action: Callable = deferred_actions.pop_front()
			action.call()
		if monitor_sample_elapsed >= 5.0:
			monitor_sample_elapsed = 0.0
			_sample_monitor()
		if monitor_auto and monitor_elapsed >= 60.0:
			_export_monitor(true)
		if (autosave >= 30.0 or save_requested) and allow_autosave:
			autosave = 0.0
			_save()
		if ui_elapsed >= 0.2 or resumed:
			ui_elapsed = 0.0
			_refresh()
		var large_view: bool = model.occupied.size() >= 800 and camera.zoom.x < 0.6
		var interval: float = 0.10 if large_view or (camera.zoom.x < OVERVIEW_ZOOM and overlay == 0) else 1.0/30.0
		if render_elapsed >= interval or (resumed and not large_view):
			render_elapsed = 0.0
			queue_redraw()

func _refresh() -> void:
	header.text = "%s  ·  %d chips  ·  %d Bits  ·  %.1f t/s" % ["Paused" if paused else ("MAX" if max_mode else "%.0fx" % speed),model.occupied.size(),model.bits,measured_tps]
	pause_button.text = "Resume" if paused else "Pause"
	for i in range(speed_buttons.size()):
		speed_buttons[i].set_pressed_no_signal((max_mode and i == 3) or (not max_mode and i < 3 and speed == [1.0,4.0,16.0][i]))
	for i in range(overview_values.size()):
		overview_values[i].text = str([model.occupied.size(),model.bits,model.tick,model.work_total][i])
	copper_caption.text = "Copper  %d · recovery target %d" % [model.stock[0],model.copper_target()]
	copper_meter.max_value = maxf(float(model.copper_target()),float(model.stock[0]))
	copper_meter.value = model.stock[0]
	power_caption.text = "Power %.1f generated · %.1f used\n%d infected" % [model.power.generated,model.power.used,model.infected_count()]
	growth_picker.select(model.growth_mode)
	growth_mode_hint.text = ["Steady growth · keeps 4 Cu for player builds","Fast growth · repair reserve only","Slow growth · keeps 12 Cu for player builds","No autonomous topology changes; repairs and mining continue"][model.growth_mode]
	growth_status.text = model.growth_decision
	if model._mature_reserve() > 0:
		growth_status.text += "\nProtected automatic reserves: %d Cu / %d Si / %d Al" % [model.automatic_floor(0),model.automatic_floor(1),model.automatic_floor(2)]
	var shortages: PackedStringArray = []
	for material in range(3):
		if model.stock[material] <= model._basic_target(material):
			shortages.append("%s %d" % [Model.MATERIALS[material],model.stock[material]])
	if not shortages.is_empty():
		growth_status.text += "\nLow stock: "+", ".join(shortages)
	if model.recovery_active:
		growth_status.text += "\nRecovery targets: %d Cu / %d Si / %d Al\nExpeditions: %d · %d Cu / %d Si / %d Al recovered" % [model.recovery_goal(0),model.recovery_goal(1),model.recovery_goal(2),model.remote_trips,model.remote_units[0],model.remote_units[1],model.remote_units[2]]
	details.text = "Tick CPU %.2f ms · Draw CPU %.2f ms\nRendered %d · Repairs %d\nProspected %d · Reroutes %d\nHubs %d · Auto orders %d\nPower plans %d · Built %d\nDetected %d · Recovered %d\nVariants %d · Extra care %d\nPeer lessons %d/%d" % [last_tick_ms,draw_ms,drawn_items,model.repairs,model.prospect_total,model.reroutes,model.hub_stock.size(),model.auto_orders,model.power_regions.size(),model.power_builds,model.outbreak.detected,model.outbreak.recovered,model.mutation_total,model.intensive_total,model.peer_learned,model.peer_sent]
	details.text += "\nCopper pressure %d · Surveys %d · Reclaimed %d\nTreasury target %d · Mapped sites %d" % [model.copper_drought,model.emergency_surveys,model.reclaimed_leaves,model.treasury_target(),model.diagnostic_surveys]
	details.text += "\nRemote expeditions: %d · collected %s" % [model.remote_trips,str(model.remote_units)]
	details.text += "\nUnissued work rewards %d · Preventive services %d" % [model.withheld_bits,model.service_total]
	details.text += "\nSignal checks: %d acknowledged / %d failed" % [model.signals_ok,model.signals_failed]
	details.text += "\nNeural messages: %d · paid relay attempts %d" % [model.neural_messages,model.neural_relay_attempts]
	details.text += "\nNeural paths: %d active · %d formed · %d pruned" % [model.neural_bridges.size(),model.neural_bridges_built,model.neural_bridges_pruned]
	details.text += "\nPower experiments: %d started · %d retained · %d reversed · %d interrupted" % [model.routes_started,model.routes_retained,model.routes_reversed,model.routes_interrupted]
	if not model.route_trial.is_empty():
		var rt: Dictionary = model.route_trial
		details.text += "\n#%d: %s %d/%d ticks" % [rt.id,"baseline" if rt.phase == 0 else "testing route",rt.samples,Model.ROUTE_WINDOW]
	details.text += "\nDeployment observations: %d active" % model.growth_trials.size()
	if tabs.current_tab == 3:
		for kind in Model.COST:
			if model.growth_experience.has(kind):
				var record: Dictionary = model.growth_experience[kind]
				details.text += "\n%s: %.0f%% reliable (%d trials)" % [Items.NAMES[kind],100.0*record.sum/float(record.count),record.count]
				if record.activity_count > 0:
					details.text += " · %.0f%% active (%d)" % [100.0*record.activity_sum/float(record.activity_count),record.activity_count]
	if tabs.current_tab == 3:
		_refresh_catalog()
		_refresh_history()
	mutation_button.text = "Variation on" if model.mutation_enabled else "Variation off"
	care_button.text = "Adaptive care on" if model.adaptive_care else "Adaptive care off"
	sharing_button.text = "Peer learning on" if model.sharing_enabled else "Peer learning off"
	growth_learning_button.text = "Experimental construction learning: on" if model.growth_learning_enabled else "Experimental construction learning: off"
	demand_power_button.text = "Power sharing: demand" if model.demand_power_enabled else "Power sharing: equal"
	neural_button.text = "Neural network: on" if model.neural_enabled else "Neural network: off"
	var chosen: String = chosen_kind
	overlay_legend.text = ["Teal: powered · dim: unpowered","Blue: cool · red: hot","Dark: low supply · gold: high supply","Red: damaged · green: healthy","Colored dots: mapped deposits · dim: exhausted","Red: infected · amber: isolated · green: immune","Teal: activity · gold: demand · magenta: distress · violet: trial path"][overlay]
	_refresh_maintenance()
	if tabs.current_tab == 1:
		_refresh_workshop()
	elif tabs.current_tab == 4:
		_refresh_stock()
	power_plan_button.text = "Stop regional power plan" if model.power_regions.has(selected) else "Plan regional power"
	power_plan_button.disabled = selected < 0 or selected >= model.nodes.size() or model.nodes[selected].retired
	recycle_button.disabled = not model.can_dismantle(selected)
	damage_button.disabled = selected <= 0 or selected >= model.nodes.size() or model.nodes[selected].health <= 0.0
	inject_button.disabled = selected < 0 or selected >= model.nodes.size() or model.nodes[selected].health <= 0.0 or model.nodes[selected].infection != 0
	inspect.text = "Select a component to inspect"
	selected_card.get_parent().visible = selected >= 0 and selected < model.nodes.size() and not model.nodes[selected].retired
	if selected >= 0 and selected < model.nodes.size():
		var n: Dictionary = model.nodes[selected]
		selection_title.text = "%s #%d" % [Items.NAMES.get(n.kind,"Core"),n.id]
		selection_icon.texture = Items.texture(n.kind)
		selection_health_text.text = "Health  %.0f%%" % n.health
		selection_health.value = n.health
		selection_energy_text.text = "Supply  %.2f energy" % n.energy
		selection_energy.max_value = maxf(18.0,n.energy)
		selection_energy.value = n.energy
		selection_build_button.disabled = n.retired or n.health <= 0.0
		inspect.text = "#%d %s | Health %.0f%% | Heat %.1f | Supply %.2f\nAge %d ticks | Work %d | Charge %.1f" % [
			n.id,n.kind,n.health,n.heat,n.energy,model.tick-n.born,n.work,n.charge]
		inspect.text += "\nNeural activity %.0f%% · demand %.0f%% · distress %.0f%%\nReceiver sensitivity %.0f%%" % [100.0*n.neural[0],100.0*n.neural[1],100.0*n.neural[2],100.0*n.neural_gain]
		inspect.text += "\nPersistent need %.0f%% · stress memory %.0f%%" % [100.0*n.neural_pressure,100.0*n.neural_stress]
		if not model.route_trial.is_empty() and model.route_trial.id == n.id:
			var rt: Dictionary = model.route_trial
			inspect.text += "\nPower experiment: #%d → #%d · %s %d/%d" % [rt.old,rt.candidate,"baseline" if rt.phase == 0 else "testing",rt.samples,Model.ROUTE_WINDOW]
		for peer_id in model.neural_bridge_peers.get(n.id,[]):
			var path_record: Dictionary = model.neural_bridges[model._bridge_key(n.id,peer_id)]
			inspect.text += "\nAdaptive path #%d · strength %.0f%% · %s" % [peer_id,100.0*path_record.weight,"testing" if path_record.windows == 0 else "retained"]
		inspect.text += "\n%s%s | Immune memory P:%d T:%d S:%d" % [Model.INFECTION_NAMES[n.infection]," / quarantined" if n.isolated else "",n.immunity[0],n.immunity[1],n.immunity[2]]
		if model.hub_stock.has(n.id):
			var local: PackedStringArray = []
			for i in range(Model.MATERIALS.size()):
				local.append("%s:%d" % [Model.SYMBOLS[i],model.hub_stock[n.id][i]])
			inspect.text += "\nHub %d/%d committed | %s" % [model.hub_committed(n.id),Model.HUB_CAPACITY," ".join(local)]
			inspect.text += "\nParts %d/%d committed | %s: %d" % [model.hub_parts_committed(n.id),Model.HUB_PART_CAPACITY,chosen,model.hub_parts[n.id].get(chosen,0)]
			inspect.text += "\nAuto stock: %s" % model.hub_auto.get(n.id,"off")
		if model.power_regions.has(n.id):
			var sample: Dictionary = model.power_regions[n.id]
			inspect.text += "\nPower plan %d/%d | %s" % [sample.samples,Model.POWER_WINDOW,sample.decision]
		if n.kind == "generator":
			inspect.text += "\nAmbient generation: %.1f / %.1f per tick" % [model.generator_output(n.pos) if n.health > 0.0 else 0.0,Model.GENERATOR_POWER]
		elif n.kind in ["battery","capacitor"]:
			inspect.text += "\nStored %.2f / %.0f energy" % [n.charge,Model.storage_capacity(n.kind)]
		elif n.kind == "regulator":
			inspect.text += "\nOutput cap %.2f per link | %.0f%% transfer efficiency" % [Model.REGULATOR_LIMIT*Model.REGULATOR_EFFICIENCY,100.0*Model.REGULATOR_EFFICIENCY]
		if n.kind == "cooler":
			inspect.text += "\nCooling: %s" % ("paid / active" if n.cooling_active else "inactive")
		if n.kind == "security":
			inspect.text += "\nSecurity monitoring: %s" % ("active" if n.security_active else "inactive")
		if n.infection > 0:
			inspect.text += "\nVariant %s | Treatment %d/%d" % [Model.PHENOTYPE_NAMES[n.phenotype],n.treatment,Model.treatment_target(n.phenotype)]
		inspect.text += "\nLearned recovery P:%.1f T:%.1f S:%.1f ticks" % [n.care_memory[0],n.care_memory[1],n.care_memory[2]]
		var vein: Array = model.deep_deposits.get(n.pos,model.deposits.get(n.pos,[]))
		if not vein.is_empty():
			inspect.text += "\nDeposit: %s (%d remaining)" % [Model.MATERIALS[vein[0]],vein[1]]
		if Model.is_processor(n.kind):
			var lessons: int = 0
			for slot in range(6):
				if (n.peer_mask & (1 << slot)) != 0:
					lessons += 1
			inspect.text += "\nPeer priors: %d/6 | Local trials: %d" % [lessons,model._stock_count(n.trials)]
			inspect.text += "\nTasks: %d diagnostic / %d signal pending | %s" % [n.tasks[0],n.tasks[1],Model.ACTION_NAMES[n.action]]
			inspect.text += "\nCompleted: %d diagnostic / %d signal" % [n.completed[0],n.completed[1]]
			inspect.text += "\nLink checks: %d acknowledged / %d failed" % [n.signal_ok,n.signal_failed]

func _controller_point() -> Vector2:
	var view: Vector2 = get_viewport_rect().size
	return Vector2((view.x-(DOCK_WIDTH if dock.visible else 0.0))*0.5,view.y*0.5+9.0)

func _controller_select() -> void:
	var pos: Vector2i = Vector2i(((get_canvas_transform().affine_inverse()*_controller_point())/CELL).round())
	_run_action(_select_cell.bind(pos))

func _controller_tab(delta: int) -> void:
	dock.show()
	dock_button.text = "Hide panel"
	tabs.current_tab = posmod(tabs.current_tab+delta,tabs.get_tab_count())
	tabs.grab_focus()

func _input(event: InputEvent) -> void:
	if not is_instance_valid(controller_marker):
		return
	if event is InputEventJoypadMotion and absf(event.axis_value) > 0.3:
		controller_cursor = true
	elif event is InputEventMouseMotion:
		controller_cursor = false
	elif event is InputEventJoypadButton and event.pressed:
		controller_cursor = true
		match event.button_index:
			JOY_BUTTON_LEFT_SHOULDER:
				_controller_tab(-1)
			JOY_BUTTON_RIGHT_SHOULDER:
				_controller_tab(1)
			JOY_BUTTON_Y:
				_controller_select()
			JOY_BUTTON_START:
				_toggle_pause()
			_:
				return
		get_viewport().set_input_as_handled()

func _select_cell(pos: Vector2i) -> void:
	if placement_mode and dock.visible and tabs.current_tab == 1 and workshop_mode == 3:
		if selected >= 0 and selected < model.nodes.size():
			var direction: Vector2i = pos-model.nodes[selected].pos
			var index: int = Model.DIRECTIONS.find(direction)
			if index >= 0 and not model.occupied.has(pos) and not model._reserved_position(pos):
				socket_index = index
				socket_preview = pos
				placement_mode = false
				status.text = "Socket selected · confirm Install"
				queue_redraw()
				return
		status.text = "Choose an empty adjacent socket"
		return
	selected = model.occupied.get(pos,-1)
	socket_index = 0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
			dragging = event.pressed
			if dragging:
				follow = false
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			follow = false
			var before: Vector2 = get_canvas_transform().affine_inverse()*event.position
			var factor: float = 1.2 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/1.2
			camera.zoom = Vector2.ONE * clampf(camera.zoom.x*factor,0.015,5.0)
			camera.force_update_scroll()
			camera.position += before-get_canvas_transform().affine_inverse()*event.position
			camera.force_update_scroll()
		elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var p: Vector2i = Vector2i(((get_canvas_transform().affine_inverse()*event.position)/CELL).round())
			_run_action(_select_cell.bind(p))
	elif event is InputEventMouseMotion and dragging:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
			dragging = false
		else:
			camera.position -= event.relative/camera.zoom
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: _toggle_pause()
			KEY_F: _fit_circuit()
			KEY_H: _toggle_dock()
			KEY_ESCAPE:
				if placement_mode:
					placement_mode = false
				else:
					selected = -1
				_refresh_if_ready()

func _draw() -> void:
	if camera == null or model.step_pending:
		return
	var half: Vector2 = get_viewport_rect().size / camera.zoom / 2.0 + Vector2.ONE*CELL*2
	var visible_rect = Rect2(camera.position-half,half*2.0)
	var start: int = Time.get_ticks_usec()
	drawn_items = 0
	neural_art_drawn = 0
	if camera.zoom.x >= 0.6:
		_draw_board_grid(visible_rect)
	# Expand by a cell so cardinal links entering the view are included.
	var lo: Vector2i = Vector2i((visible_rect.position/CELL).floor())-Vector2i.ONE
	var hi: Vector2i = Vector2i((visible_rect.end/CELL).ceil())+Vector2i.ONE
	overview_mode = camera.zoom.x < OVERVIEW_ZOOM and overlay == 0
	if overview_mode:
		_draw_density(lo,hi)
		draw_ms = float(Time.get_ticks_usec()-start)/1000.0
		return
	var visible_ids = model.spatial.query(lo,hi)
	# Small on-screen chips do not need multi-pass geometry or animation.
	var detail: bool = camera.zoom.x >= CHIP_DETAIL_ZOOM and visible_ids.size() <= 800
	var chip_art: bool = camera.zoom.x >= CHIP_ART_ZOOM
	if overlay == 4:
		for pos in model.deposit_spatial.positions(lo,hi):
			if model.occupied.has(pos):
				continue
			var point: Vector2 = Vector2(pos)*CELL
			if visible_rect.has_point(point):
				var vein: Array = model.deposits[pos]
				var colors = ["#cd8751","#a1b7f1","#c4cad4"]
				var tint = Color(colors[vein[0]]) if vein[1] > 0 else Color("#354652")
				draw_circle(point,5.0,tint)
	if dock.visible and tabs.current_tab == 1 and workshop_mode == 3 and socket_preview != null:
		var ghost: Vector2 = Vector2(socket_preview)*CELL
		var anchor: Vector2 = Vector2(model.nodes[selected].pos)*CELL if selected >= 0 and selected < model.nodes.size() else ghost
		if placement_mode and selected >= 0 and selected < model.nodes.size():
			for direction in Model.DIRECTIONS:
				var pos: Vector2i = model.nodes[selected].pos+direction
				if not model.occupied.has(pos) and not model._reserved_position(pos):
					draw_rect(Rect2(Vector2(pos)*CELL-Vector2.ONE*13.0,Vector2.ONE*26.0),Color("#78d8bc"),false,1.5)
		draw_line(anchor,ghost,Color("#78d8bc"),1.5,true)
		draw_rect(Rect2(ghost-Vector2.ONE*12.0,Vector2.ONE*24.0),Color("#78d8bc"),false,2.0)
	for job in model.jobs:
		if job.mode == "place":
			var marker: Vector2 = Vector2(job.pos)*CELL
			var ratio: float = float(job.done)/float(job.total)
			draw_rect(Rect2(marker-Vector2(10,10),Vector2(20,20)),Color("#2f342b"))
			draw_rect(Rect2(marker-Vector2(10,10),Vector2(20,20)),Color("#ffcf66"),false,1.5)
			draw_rect(Rect2(marker-Vector2(8,8),Vector2(16.0*ratio,16)),Color("#b58b4b"))
			if detail:
				draw_arc(marker,15.0,-PI/2.0,-PI/2.0+TAU*maxf(0.001,ratio),24,Color("#ffcf66"),2.0,true)
	# A physical route being evaluated is marked distinctly from
	# adaptive data links. The inactive alternative is a preview.
	if overlay in [0,6] and not model.route_trial.is_empty():
		var rt: Dictionary = model.route_trial
		var route_point: Vector2 = Vector2(model.nodes[rt.id].pos)*CELL
		var alternate: int = rt.candidate if rt.phase == 0 else rt.old
		var alt_point: Vector2 = Vector2(model.nodes[alternate].pos)*CELL
		if visible_rect.has_point(route_point) or visible_rect.has_point(alt_point):
			draw_dashed_line(route_point,alt_point,Color("#ffa85c"),2.5,5.0)
			draw_arc(route_point,20.0,0.0,TAU,24,Color("#ffa85c"),2.0,true)
	# Lateral neural traces are real data-only connections; draw
	# underneath chip artwork in both normal and neural views.
	if model.neural_enabled and overlay in [0,6]:
		for key in model.neural_bridges:
			var a: Dictionary = model.nodes[key.x]
			var b: Dictionary = model.nodes[key.y]
			if not model._bridge_eligible(a,b):
				continue
			var p1: Vector2 = Vector2(a.pos)*CELL
			var p2: Vector2 = Vector2(b.pos)*CELL
			if not visible_rect.has_point(p1) and not visible_rect.has_point(p2):
				continue
			var record: Dictionary = model.neural_bridges[key]
			var pulse_a: bool = model.neural_recent(key.x,key.y)
			var pulse_b: bool = model.neural_recent(key.y,key.x)
			var trace_color: Color = Color("#d1a1ff") if record.windows == 0 else Color("#69e9c4")
			if not model._bridge_usable(a,b):
				trace_color = Color("#53435f")
			else:
				trace_color = trace_color.darkened(0.35*(1.0-record.weight))
			draw_line(p1,p2,trace_color,1.6+2.0*record.weight,true)
			if pulse_a or pulse_b:
				var phase: float = fmod(elapsed*1.2,1.0)
				if pulse_a:
					draw_circle(p1.lerp(p2,phase),2.6,Color("#f6e6ff"))
				if pulse_b:
					draw_circle(p2.lerp(p1,phase),2.6,Color("#a2ffe5"))
	# Paint the entire activation field before any individual chip
	# artwork so a neighboring halo cannot obscure the component.
	if overlay == 6:
		for id in visible_ids:
			var glow_node: Dictionary = model.nodes[id]
			var glow_point: Vector2 = Vector2(glow_node.pos)*CELL
			if visible_rect.has_point(glow_point):
				_draw_neural_halo(glow_node,glow_point,_neural_color(glow_node))
	for id in visible_ids:
		var n: Dictionary = model.nodes[id]
		var p: Vector2 = Vector2(n.pos)*CELL
		if n.parent >= 0:
			var q: Vector2 = Vector2(model.nodes[n.parent].pos)*CELL
			if visible_rect.has_point(p) or visible_rect.has_point(q):
				var color = Color("#167b83") if n.energy > 0.5 else Color("#263741")
				var forward: bool = model.neural_recent(n.parent,n.id) if overlay == 6 else false
				var backward: bool = model.neural_recent(n.id,n.parent) if overlay == 6 else false
				if overlay == 6:
					color = Color("#526b6e") if forward or backward else Color("#27353e")
					if forward or backward:
						var emitter: Dictionary = model.nodes[n.parent] if forward else n
						color = _neural_color(emitter)
				if detail:
					draw_line(q,p,color.darkened(0.5),4.0,true)
				draw_line(q,p,color,1.8,detail)
				if not model.route_trial.is_empty() and model.route_trial.id == n.id:
					draw_line(q,p,Color("#ffa85c"),3.0,true)
				if selected == n.id or selected == n.parent:
					draw_line(q,p,Color("#e1b968"),2.3,true)
				if chip_art and n.health > 0.0 and model.nodes[n.parent].health > 0.0:
					var phase: float = fmod(elapsed*0.7+float(n.id)*0.17,1.0)
					if (forward if overlay == 6 else model.signal_recent(n.parent,n.id)):
						draw_circle(q.lerp(p,phase),2.1,_neural_color(model.nodes[n.parent]).lightened(0.25) if overlay == 6 else Color("#86ffeb"))
					if (backward if overlay == 6 else model.signal_recent(n.id,n.parent)):
						draw_circle(p.lerp(q,phase),2.1,_neural_color(n).lightened(0.25) if overlay == 6 else Color("#a5b4ff"))
		if not visible_rect.has_point(p):
			continue
		drawn_items += 1
		var color = Color("#30b4bd")
		match n.kind:
			"core": color = Color("#79ffe3")
			"capacitor": color = Color("#6c9ef2")
			"resistor": color = Color("#d2ac6a")
			"collector": color = Color("#83d58b")
			"processor_mk2": color = Color("#b28bff")
			"cooler": color = Color("#82e5ff")
			"security": color = Color("#63d7a0")
			"extractor": color = Color("#db9c5f")
			"hub": color = Color("#e4b5ff")
			"generator": color = Color("#f3c96e")
			"battery": color = Color("#a5d95d")
			"regulator": color = Color("#7ebdff")
		match overlay:
			1: color = Color("#36b7ec").lerp(Color("#ff5539"),clampf((n.heat-20.0)/35.0,0.0,1.0))
			2: color = Color("#263741").lerp(Color("#ffe58c"),clampf(n.energy/12.0,0.0,1.0))
			3: color = Color("#a32a42").lerp(Color("#58d69c"),clampf(n.health/100.0,0.0,1.0))
			4:
				var vein: Array = model.deep_deposits.get(n.pos,model.deposits.get(n.pos,[]))
				var colors = ["#cd8751","#a1b7f1","#c4cad4","#a27f69","#888888","#4775ed","#7fc6a0"]
				color = Color(colors[vein[0]]) if not vein.is_empty() and vein[1]>0 else Color("#354652")
			5:
				color = Color("#40535e") if n.infection == 0 else Color("#ef465b")
				if n.isolated:
					color = Color("#efb75b")
				elif n.infection == 0 and (n.immunity[0] > 0 or n.immunity[1] > 0 or n.immunity[2] > 0):
					color = Color("#5ce5aa")
			6: color = _neural_color(n)
		if n.health <= 0.0 and overlay != 3:
			color = Color("#8c3c42")
		var size: float = 30.0 if n.kind == "core" else 19.0
		var rect = Rect2(p-Vector2.ONE*size/2.0,Vector2.ONE*size)
		if overlay == 6 and chip_art:
			_draw_neural_chip(n,p,color)
		elif detail and overlay == 0:
			_draw_chip(n,p,rect,color)
		elif chip_art and overlay == 0:
			# Cached artwork remains legible in mature worlds without
			# issuing the expensive individual geometry calls.
			var art_size: float = 38.0 if n.kind == "core" else 32.0
			var art_tint: Color = Color.WHITE if n.health > 0.0 and n.energy >= 0.1 else Color(0.55,0.55,0.55)
			if n.health <= 0.0:
				art_tint = Color(1.0,0.4,0.4)
			draw_texture_rect(Items.texture(n.kind),Rect2(p-Vector2.ONE*art_size/2.0,Vector2.ONE*art_size),false,art_tint)
		elif detail:
			draw_rect(rect,color.darkened(0.70))
			draw_rect(rect,color,false,1.4)
		else:
			draw_rect(rect,color.darkened(0.55) if overlay == 0 and n.health > 0.0 and n.energy < 0.1 else color)
		if detail and overlay != 0 and overlay != 6:
			draw_rect(rect.grow(-3.0),color.darkened(0.50))
			if camera.zoom.x >= 0.6:
				for pin in [-1,0,1]:
					var off: float = float(pin)*size/4.0
					draw_line(p+Vector2(-size/2.0-3,off),p+Vector2(-size/2.0,off),color,1.5)
					draw_line(p+Vector2(size/2.0,off),p+Vector2(size/2.0+3,off),color,1.5)
				draw_circle(p+Vector2(size/4.0,-size/4.0),1.7,color.lightened(0.3) if n.energy > 0.5 else Color("#354652"))
		if selected == n.id:
			draw_rect(rect.grow(4.0),Color("#ffcf66"),false,2.0)
			if reconnect_target >= 0 and tabs.current_tab == 0 and dock.visible:
				var candidate_point: Vector2 = Vector2(model.nodes[reconnect_target].pos)*CELL
				draw_line(p,candidate_point,Color("#bda1ff"),2.0,true)
				draw_circle(candidate_point,3.0,Color("#bda1ff"))

	draw_ms = float(Time.get_ticks_usec()-start)/1000.0

func _neural_glow() -> Texture2D:
	if neural_glow_texture == null:
		var image: Image = Image.create(48,48,false,Image.FORMAT_RGBA8)
		for y in range(48):
			for x in range(48):
				var radius: float = Vector2(float(x)-23.5,float(y)-23.5).length()/23.5
				var alpha: float = pow(maxf(0.0,1.0-radius),1.6)
				image.set_pixel(x,y,Color(1.0,1.0,1.0,alpha))
		neural_glow_texture = ImageTexture.create_from_image(image)
	return neural_glow_texture

func _draw_neural_halo(n: Dictionary, p: Vector2, tint: Color) -> void:
	# The halo is driven by real activation, not random animation.
	var intensity: float = maxf(n.neural[1],maxf(n.neural[0]*0.65,n.neural[2]))
	if n.health > 0.0 and intensity > 0.04:
		var glow_size: float = 44.0+38.0*intensity
		var glow_color: Color = tint
		glow_color.a = 0.25+0.65*intensity
		draw_texture_rect(_neural_glow(),Rect2(p-Vector2.ONE*glow_size/2.0,Vector2.ONE*glow_size),false,glow_color)

func _draw_neural_chip(n: Dictionary, p: Vector2, tint: Color) -> void:
	var intensity: float = maxf(n.neural[1],maxf(n.neural[0]*0.65,n.neural[2]))
	var art_size: float = 38.0 if n.kind == "core" else 32.0
	var art_tint: Color = Color.WHITE if n.health > 0.0 and n.energy >= 0.1 else Color(0.55,0.55,0.55)
	if n.health <= 0.0:
		art_tint = Color(1.0,0.4,0.4)
	draw_texture_rect(Items.texture(n.kind),Rect2(p-Vector2.ONE*art_size/2.0,Vector2.ONE*art_size),false,art_tint)
	if n.health > 0.0 and intensity > 0.2:
		draw_rect(Rect2(p-Vector2.ONE*11.0,Vector2.ONE*22.0),tint,false,1.5)
	neural_art_drawn += 1

func _neural_color(n: Dictionary) -> Color:
	var color = Color("#24363f").lerp(Color("#63f5d2"),n.neural[0])
	color = color.lerp(Color("#ffce53"),n.neural[1])
	return color.lerp(Color("#e97bdc"),n.neural[2])

# Subtle board vias are drawn only at close zoom, with bounded visible
# grid work; functional chips get distinct silhouettes and status LEDs.
func _draw_board_grid(view: Rect2) -> void:
	var lo: Vector2i = Vector2i((view.position/CELL).floor())
	var hi: Vector2i = Vector2i((view.end/CELL).ceil())
	for y in range(lo.y,hi.y+1):
		for x in range(lo.x,hi.x+1):
			var p: Vector2 = Vector2(x,y)*CELL+Vector2.ONE*CELL*0.5
			draw_circle(p,0.9,Color("#20323c"))

func _draw_chip(n: Dictionary, p: Vector2, rect: Rect2, tint: Color) -> void:
	var powered: bool = n.health > 0.0 and n.energy > 0.5
	var color: Color = tint if powered else tint.darkened(0.50)
	draw_rect(rect.grow(2.0),Color("#080f15"))
	match n.kind:
		"capacitor","battery":
			var body: Rect2 = rect.grow(-1.0)
			draw_rect(body,Color("#172c36"))
			draw_rect(body,color,false,1.3)
			var ratio: float = clampf(n.charge/Model.storage_capacity(n.kind),0.0,1.0)
			var inner: Rect2 = body.grow(-3.0)
			draw_rect(Rect2(inner.position+Vector2(0,inner.size.y*(1.0-ratio)),Vector2(inner.size.x,inner.size.y*ratio)),color)
			draw_line(p+Vector2(-4,-rect.size.y/2.0),p+Vector2(4,-rect.size.y/2.0),color.lightened(0.3),2.0)
		"collector","generator":
			draw_circle(p,rect.size.x*0.48,Color("#182d30"))
			draw_arc(p,rect.size.x*0.44,0.0,TAU,20,color,1.5,true)
			var phase: float = elapsed*2.0 if powered else 0.0
			for i in range(3):
				var angle: float = phase+TAU*float(i)/3.0
				draw_line(p,p+Vector2.from_angle(angle)*rect.size.x*0.33,color,2.0,true)
			draw_circle(p,2.0,color)
		"resistor","regulator":
			draw_rect(rect,Color("#2a2421"))
			draw_rect(rect,color,false,1.0)
			for i in [-1,0,1]:
				var x: float = p.x+float(i)*rect.size.x*0.24
				draw_line(Vector2(x,rect.position.y+2),Vector2(x,rect.end.y-2),color,2.5)
		"extractor","hub":
			draw_rect(rect,Color("#252b35"))
			draw_rect(rect,color,false,1.5)
			for x in [-1,1]:
				for y in [-1,1]:
					var q: Vector2 = p+Vector2(x,y)*rect.size.x*0.21
					draw_rect(Rect2(q-Vector2.ONE*2.4,Vector2.ONE*4.8),color.darkened(0.2))
		_:
			draw_rect(rect,Color("#14272d"))
			draw_rect(rect,color,false,1.4)
			draw_rect(rect.grow(-4.0),color.darkened(0.58))
			if n.kind == "core":
				draw_circle(p,rect.size.x*0.24,color.darkened(0.1))
				draw_arc(p,rect.size.x*(0.31+0.025*sin(elapsed*3.0)),0.0,TAU,24,color,1.2,true)
			elif n.kind == "security":
				draw_circle(p,4.5,color.darkened(0.25))
				draw_arc(p,6.0,0.0,TAU,18,color,1.1,true)
			elif n.kind == "cooler":
				for i in [-1,0,1]:
					draw_line(p+Vector2(-5,float(i)*3),p+Vector2(5,float(i)*3),color,1.0)
			else:
				for x in [-1,1]:
					for y in [-1,1]:
						draw_rect(Rect2(p+Vector2(x,y)*3-Vector2.ONE,Vector2.ONE*2),color.darkened(0.15))
	if camera.zoom.x >= 0.6:
		for pin in [-1,0,1]:
			var off: float = float(pin)*rect.size.x/4.0
			draw_line(Vector2(rect.position.x-3,p.y+off),Vector2(rect.position.x,p.y+off),color,1.3)
			draw_line(Vector2(rect.end.x,p.y+off),Vector2(rect.end.x+3,p.y+off),color,1.3)
	var led: Color = Color("#e66464") if n.infection > 0 else (Color("#79ffcf") if powered else Color("#45515a"))
	draw_circle(rect.position+Vector2(3,3),1.6,led)

func _draw_density(lo: Vector2i, hi: Vector2i) -> void:
	# One tile per occupied spatial chunk. Density is exact for the full
	# chunk, not a claim about power or health; overlays retain detail.
	var span: float = float(Spatial.SIDE)*CELL
	for key in model.spatial.visible_keys(lo,hi):
		var amount: int = model.spatial.buckets[key].size()
		var density: float = float(amount)/float(Spatial.SIDE*Spatial.SIDE)
		var tint: Color = Color("#12363b").lerp(Color("#65ffe2"),sqrt(density))
		var origin: Vector2 = Vector2(key)*span-Vector2.ONE*CELL*0.5
		draw_rect(Rect2(origin,Vector2.ONE*span).grow(-CELL*0.1),tint)
		drawn_items += 1
	# Keep the origin and selected component identifiable even in overview.
	draw_circle(Vector2.ZERO,maxf(10.0,3.0/camera.zoom.x),Color("#bcfff3"))
	if selected >= 0 and selected < model.nodes.size() and not model.nodes[selected].retired:
		draw_circle(Vector2(model.nodes[selected].pos)*CELL,maxf(10.0,3.0/camera.zoom.x),Color("#ffcf66"),false,2.0/camera.zoom.x)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(status) and allow_autosave:
		while model.step_pending:
			model.advance_step(4096)
		_save()
