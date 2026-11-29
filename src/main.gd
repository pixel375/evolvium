extends Node2D

const Model = preload("res://src/organism.gd")
const Storage = preload("res://src/storage.gd")
const CELL = 38.0
const Spatial = preload("res://src/spatial_index.gd")
const OVERVIEW_ZOOM = 0.12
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
var blueprint_picker: OptionButton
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
var performance_picker: OptionButton
var infection_picker: OptionButton
var mutation_button: Button
var care_button: Button
var sharing_button: Button
var slot_picker: OptionButton
var active_slot: int = 0
var allow_autosave: bool = true
var history_label: Label
var history_panel: PanelContainer
var ui_elapsed: float = 0.0
var discovery_panel: PanelContainer
var discovery_label: Label
var save_requested: bool = false
var last_tick_ms: float = 0.0
var tick_cpu_us: int = 0
var render_elapsed: float = 0.0
var draw_ms: float = 0.0
var drawn_items: int = 0
var overview_mode: bool = false

func _ready() -> void:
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
	var panel = PanelContainer.new()
	layer.add_child(panel)
	panel.position = Vector2(16,16)
	var column = VBoxContainer.new()
	panel.add_child(column)
	var heading = Label.new()
	heading.text = "E V O L V I U M\nP R O J E C T   L I V I N G   C I R C U I T"
	heading.add_theme_color_override("font_color", Color("#66f5e0"))
	column.add_child(heading)
	hud = Label.new()
	column.add_child(hud)
	var bar = HBoxContainer.new()
	column.add_child(bar)
	_button(bar, "Pause", func(): paused = not paused)
	_button(bar, "1x", func(): _set_speed(1.0))
	_button(bar, "4x", func(): _set_speed(4.0))
	_button(bar, "16x", func(): _set_speed(16.0))
	_button(bar, "Max", func(): max_mode = true)
	_button(bar, "Follow", func(): follow = true)
	_button(bar, "Save", _save)
	_button(bar, "History", _toggle_history)
	_button(bar, "Catalog", _toggle_catalog)
	var lab_row = HBoxContainer.new()
	column.add_child(lab_row)
	slot_picker = OptionButton.new()
	for name in ["Main","Lab A","Lab B"]:
		slot_picker.add_item(name)
	lab_row.add_child(slot_picker)
	_button(lab_row,"Open slot",_open_slot)
	_button(lab_row,"Clone to empty lab",_clone_slot)
	inspect = Label.new()
	column.add_child(inspect)
	var experiment = HBoxContainer.new()
	column.add_child(experiment)
	_button(experiment, "Disable selected", _damage_selected)
	recycle_button = _button(experiment,"Dismantle leaf",_dismantle)
	var infection_row = HBoxContainer.new()
	column.add_child(infection_row)
	infection_picker = OptionButton.new()
	infection_picker.add_item("Parasite",1)
	infection_picker.add_item("Thermal",2)
	infection_picker.add_item("Signal disruption",3)
	infection_row.add_child(infection_picker)
	_button(infection_row,"Inject simulation virus",_inject)
	var immune_row = HBoxContainer.new()
	column.add_child(immune_row)
	mutation_button = _button(immune_row,"Variation off",_toggle_mutation)
	care_button = _button(immune_row,"Adaptive care off",_toggle_care)
	sharing_button = _button(immune_row,"Peer learning off",_toggle_sharing)
	var controls = HBoxContainer.new()
	column.add_child(controls)
	performance_picker = OptionButton.new()
	for name in ["Eco","Balanced","Performance","High"]:
		performance_picker.add_item(name)
	performance_picker.select(1)
	performance_picker.item_selected.connect(func(index): budget = [2000,6000,10000,14000][index])
	controls.add_child(performance_picker)
	var overlay_picker = OptionButton.new()
	for name in ["Circuit","Heat","Energy","Health","Resources","Infection"]:
		overlay_picker.add_item(name)
	overlay_picker.item_selected.connect(func(index): overlay = index)
	controls.add_child(overlay_picker)
	var fab_row = HBoxContainer.new()
	column.add_child(fab_row)
	blueprint_picker = OptionButton.new()
	for kind in Model.COST:
		blueprint_picker.add_item(kind.replace("_"," ").capitalize())
		blueprint_picker.set_item_metadata(blueprint_picker.item_count-1,kind)
	fab_row.add_child(blueprint_picker)
	craft_button = _button(fab_row,"Fabricate",func(): _fabrication_request("fabricate"))
	supply_button = _button(fab_row,"Supply hub",_supply_hub)
	place_button = _button(fab_row,"Place nearby",func(): _fabrication_request("place"))
	replace_button = _button(fab_row,"Replace",func(): _fabrication_request("replace"))
	var logistics_row = HBoxContainer.new()
	column.add_child(logistics_row)
	return_raw_button = _button(logistics_row,"Return hub materials",func(): _return_hub(false))
	return_part_button = _button(logistics_row,"Return selected part",func(): _return_hub(true))
	auto_button = _button(logistics_row,"Auto stock",_toggle_hub_auto)
	power_plan_button = _button(column,"Plan regional power",_toggle_power_plan)
	inventory_label = Label.new()
	column.add_child(inventory_label)
	queue_label = Label.new()
	column.add_child(queue_label)
	var cancel_row = HBoxContainer.new()
	column.add_child(cancel_row)
	cancel_button = _button(cancel_row,"Cancel oldest job",_cancel_job)
	cancel_worker_button = _button(cancel_row,"Cancel selected worker job",_cancel_worker_job)
	status = Label.new()
	column.add_child(status)
	status.text = "Save restored" if loaded else ("New organism" if allow_autosave else "Existing save unreadable; saving disabled to preserve files")
	var help = Label.new()
	help.text = "Wheel: zoom | Right drag: pan | Left click: inspect"
	column.add_child(help)
	history_panel = PanelContainer.new()
	layer.add_child(history_panel)
	history_panel.position = Vector2(16,16)
	var timeline = VBoxContainer.new()
	history_panel.add_child(timeline)
	history_label = Label.new()
	timeline.add_child(history_label)
	_button(timeline,"Close history",_toggle_history)
	history_panel.hide()
	discovery_panel = PanelContainer.new()
	layer.add_child(discovery_panel)
	discovery_panel.position = Vector2(16,16)
	var catalog = VBoxContainer.new()
	discovery_panel.add_child(catalog)
	discovery_label = Label.new()
	catalog.add_child(discovery_label)
	_button(catalog,"Close catalog",_toggle_catalog)
	discovery_panel.hide()
	_refresh()

func _toggle_catalog() -> void:
	if not _at_boundary():
		return
	discovery_panel.visible = not discovery_panel.visible
	history_panel.hide()
	hud.text += "\nHubs %d | Delivered %d | Returned %d materials / %d parts" % [model.hub_stock.size(),model.delivered_total,model.returned_total,model.returned_parts]
	if discovery_panel.visible:
		_refresh_catalog()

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

func _toggle_history() -> void:
	if not _at_boundary():
		return
	history_panel.visible = not history_panel.visible
	discovery_panel.hide()
	if history_panel.visible:
		_refresh_history()

func _refresh_history() -> void:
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
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _at_boundary() -> bool:
	if model.step_pending:
		status.text = "Finishing simulation tick; retry at the next boundary"
		return false
	return true

func _damage_selected() -> void:
	if _at_boundary():
		model.damage(selected)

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
	var kind: String = blueprint_picker.get_item_metadata(blueprint_picker.selected)
	var enable: bool = not model.hub_auto.has(selected)
	if model.set_hub_auto(selected,kind if enable else ""):
		status.text = "Auto stock: %s (target 2)" % kind if enable else "Auto stock disabled; existing jobs retained"
	else:
		status.text = "Select a working hub and unlocked blueprint"

func _return_hub(part: bool) -> void:
	if not _at_boundary():
		return
	var kind: String = blueprint_picker.get_item_metadata(blueprint_picker.selected)
	var ok: bool = model.queue_return_part(kind,selected) if part else model.queue_return(selected)
	status.text = "Return shipment queued" if ok else "Select a stocked hub; check queue"

func _supply_hub() -> void:
	if not _at_boundary():
		return
	var kind: String = blueprint_picker.get_item_metadata(blueprint_picker.selected)
	var ok: bool = model.queue_supply(kind,selected)
	status.text = "Recipe materials in transit" if ok else "Select a supply hub; check stock, capacity and queue"

func _fabrication_request(mode: String) -> void:
	if not _at_boundary():
		return
	var kind: String = blueprint_picker.get_item_metadata(blueprint_picker.selected)
	var worker: int = selected if model.hub_stock.has(selected) else 0
	var ok: bool = model.queue_fabrication(kind,worker) if mode == "fabricate" else model.queue_install(kind,selected,mode == "replace")
	status.text = "Job queued" if ok else "Cannot queue: check resources, blueprint, selection and compatibility"

func _toggle_mutation() -> void:
	if _at_boundary():
		model.mutation_enabled = not model.mutation_enabled
		status.text = "Fictional variation enabled" if model.mutation_enabled else "New variation disabled; existing variants remain"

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

func _dismantle() -> void:
	if not _at_boundary():
		return
	if model.dismantle(selected):
		selected = -1
		status.text = "Component dismantled"
	else:
		status.text = "Only unreserved leaf components can be dismantled"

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
	status.text = "Opened %s (paused)" % slot_picker.get_item_text(slot)

func _open_slot() -> void:
	if not _at_boundary():
		return
	var slot: int = slot_picker.selected
	if slot == active_slot:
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
			tick_cpu_us = 0
			accumulator = maxf(0.0,accumulator-0.2)
			count += 1
			ticks_window += 1
			if resumed or save_requested or (autosave >= 30.0 and allow_autosave):
				break
	window_time += delta
	if window_time >= 1.0:
		measured_tps = float(ticks_window)/window_time
		window_time = 0.0
		ticks_window = 0
	if follow:
		camera.position = camera.position.lerp(Vector2.ZERO, minf(delta*4.0,1.0))
		var view: Vector2 = get_viewport_rect().size
		var target: float = clampf(minf(view.x,view.y)*0.40/(maxf(3.0,model.radius+1.0)*CELL),0.015,2.2)
		camera.zoom = camera.zoom.lerp(Vector2.ONE*target,minf(delta*2.0,1.0))
	autosave += delta
	ui_elapsed += delta
	render_elapsed += delta
	if not model.step_pending:
		if (autosave >= 30.0 or save_requested) and allow_autosave:
			autosave = 0.0
			_save()
		if ui_elapsed >= 0.2 or resumed:
			ui_elapsed = 0.0
			_refresh()
		var interval: float = 0.10 if camera.zoom.x < OVERVIEW_ZOOM and overlay == 0 else 1.0/30.0
		if render_elapsed >= interval or resumed:
			render_elapsed = 0.0
			queue_redraw()

func _refresh() -> void:
	hud.text = "Tick %d  |  Components %d  |  Bits %d\nCu %d  Si %d  Al %d  |  Work %d  |  Repairs %d\n%s  %.0fx  |  %s" % [
		model.tick,model.occupied.size(),model.bits,model.stock[0],model.stock[1],model.stock[2],
		model.work_total,model.repairs,"Paused" if paused else "Running",speed,
		model.events[0] if not model.events.is_empty() else "Core awakened"]
	hud.text += "\nFe %d C %d Co %d Ni %d | %.1f ticks/s%s" % [model.stock[3],model.stock[4],model.stock[5],model.stock[6],measured_tps," MAX" if max_mode else ""]
	hud.text += "\nLast tick CPU %.2f ms | Draw CPU %.2f ms" % [last_tick_ms,draw_ms]
	hud.text += "\nRendered %d %s" % [drawn_items,"density tiles (zoom in for chips)" if overview_mode else "components"]
	hud.text += "\nPower %.1f generated | %.1f used | %.1f stored" % [model.power.generated,model.power.used,model.power.stored_after]
	hud.text += "\nSlot: %s | Blueprints: %d | MK II: %d/%d trials" % [slot_picker.get_item_text(active_slot),Model.COST.size() if model.blueprint_unlocked("processor_mk2") else Model.COST.size()-1, model.research.trial_samples, Model.RESEARCH_SAMPLES]
	hud.text += "\nProspected %d (extractor %d) | Failover %d" % [model.prospect_total,model.extractor_total,model.reroutes]
	hud.text += "\nAuto orders %d | Locally mined %d" % [model.auto_orders,model.local_mined]
	hud.text += "\nPower plans %d | Modules built %d" % [model.power_regions.size(),model.power_builds]
	if discovery_panel.visible:
		_refresh_catalog()
	if history_panel.visible:
		_refresh_history()
	hud.text += "\nInfected %d | Detected %d | Recovered %d | Last peak %d" % [model.infected_count(),model.outbreak.detected,model.outbreak.recovered,model.outbreak.last_peak]
	hud.text += "\nVariations %d | Extra treatment units %d" % [model.mutation_total,model.intensive_total]
	mutation_button.text = "Variation on" if model.mutation_enabled else "Variation off"
	care_button.text = "Adaptive care on" if model.adaptive_care else "Adaptive care off"
	sharing_button.text = "Peer learning on" if model.sharing_enabled else "Peer learning off"
	hud.text += "\nPeer lessons %d/%d delivered" % [model.peer_learned,model.peer_sent]
	for i in range(blueprint_picker.item_count):
		var kind: String = blueprint_picker.get_item_metadata(i)
		blueprint_picker.set_item_disabled(i,not model.blueprint_unlocked(kind))
	var chosen: String = blueprint_picker.get_item_metadata(blueprint_picker.selected)
	var cost: Array = Model.COST[chosen]
	var ingredients: PackedStringArray = []
	for i in range(cost.size()-1):
		if cost[i+1] > 0:
			ingredients.append("%s %d" % [Model.SYMBOLS[i],cost[i+1]])
	inventory_label.text = "Parts: %d total / %d core | %d Bits\nCraft: %s" % [model.total_parts(chosen),model.inventory.get(chosen,0),cost[0],"  ".join(ingredients)]
	queue_label.text = "Queue %d/%d | %d worker lanes" % [model.jobs.size(),Model.MAX_JOBS,model.active_workers()]
	if not model.jobs.is_empty():
		var shown: int = 0
		for i in range(model.jobs.size()):
			var job: Dictionary = model.jobs[i]
			if model.first_worker_job(job.worker) != i:
				continue
			if shown >= 3:
				break
			queue_label.text += "\n#%d %s %s: %d/%d" % [job.worker,job.mode,job.kind,job.done,job.total]
			if job.mode in ["place","replace"]:
				queue_label.text += " from #%d" % job.source
			shown += 1
		var hidden: int = model.active_workers()-shown
		if hidden > 0:
			queue_label.text += "\n+%d other lanes" % hidden
		var selected_job: int = model.first_worker_job(selected)
		if selected_job >= 0:
			var job: Dictionary = model.jobs[selected_job]
			queue_label.text += "\nSelected #%d: %s %d/%d" % [selected,job.mode,job.done,job.total]
	craft_button.text = "Fabricate here" if model.hub_stock.has(selected) else "Fabricate at core"
	craft_button.disabled = not model.blueprint_unlocked(chosen) or model.jobs.size() >= Model.MAX_JOBS
	supply_button.disabled = not model._live_hub(selected) or not model.blueprint_unlocked(chosen) or model.jobs.size() >= Model.MAX_JOBS
	return_raw_button.disabled = not model._live_hub(selected) or model._stock_count(model.hub_stock.get(selected,[])) == 0 or model.jobs.size() >= Model.MAX_JOBS
	return_part_button.disabled = not model._live_hub(selected) or model.hub_parts.get(selected,{}).get(chosen,0) == 0 or model.jobs.size() >= Model.MAX_JOBS
	place_button.disabled = selected < 0 or model.total_parts(chosen) <= 0
	replace_button.disabled = selected <= 0 or model.total_parts(chosen) <= 0
	cancel_button.disabled = model.jobs.is_empty()
	cancel_worker_button.disabled = model.first_worker_job(selected) < 0
	auto_button.text = "Stop auto stock" if model.hub_auto.has(selected) else "Auto stock selected"
	auto_button.disabled = not model.hub_stock.has(selected) or (not model.hub_auto.has(selected) and (not model._live_hub(selected) or not model.blueprint_unlocked(chosen)))
	power_plan_button.text = "Stop regional power plan" if model.power_regions.has(selected) else "Plan regional power"
	power_plan_button.disabled = selected < 0 or selected >= model.nodes.size() or model.nodes[selected].retired
	recycle_button.disabled = not model.can_dismantle(selected)
	inspect.text = "Select a component to inspect"
	if selected >= 0 and selected < model.nodes.size():
		var n: Dictionary = model.nodes[selected]
		inspect.text = "#%d %s | Health %.0f%% | Heat %.1f | Supply %.2f\nAge %d ticks | Work %d | Charge %.1f" % [
			n.id,n.kind,n.health,n.heat,n.energy,model.tick-n.born,n.work,n.charge]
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

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			dragging = event.pressed
			if dragging:
				follow = false
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			follow = false
			var before: Vector2 = get_global_mouse_position()
			var factor: float = 1.2 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/1.2
			camera.zoom = Vector2.ONE * clampf(camera.zoom.x*factor,0.015,5.0)
			camera.force_update_scroll()
			camera.position += before-get_global_mouse_position()
		elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not model.step_pending:
			var p: Vector2i = Vector2i((get_global_mouse_position()/CELL).round())
			selected = model.occupied.get(p,-1)
	elif event is InputEventMouseMotion and dragging:
		camera.position -= event.relative/camera.zoom
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		paused = not paused

func _draw() -> void:
	if camera == null or model.step_pending:
		return
	var half: Vector2 = get_viewport_rect().size / camera.zoom / 2.0 + Vector2.ONE*CELL*2
	var visible_rect = Rect2(camera.position-half,half*2.0)
	var start: int = Time.get_ticks_usec()
	drawn_items = 0
	var detail: bool = camera.zoom.x > 0.25
	# Expand by a cell so cardinal links entering the view are included.
	var lo: Vector2i = Vector2i((visible_rect.position/CELL).floor())-Vector2i.ONE
	var hi: Vector2i = Vector2i((visible_rect.end/CELL).ceil())+Vector2i.ONE
	overview_mode = camera.zoom.x < OVERVIEW_ZOOM and overlay == 0
	if overview_mode:
		_draw_density(lo,hi)
		draw_ms = float(Time.get_ticks_usec()-start)/1000.0
		return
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
	for job in model.jobs:
		if job.mode == "place":
			var marker: Vector2 = Vector2(job.pos)*CELL
			draw_rect(Rect2(marker-Vector2(9,9),Vector2(18,18)),Color("#ffcf66"),false,1.5)
	for id in model.spatial.query(lo,hi):
		var n: Dictionary = model.nodes[id]
		var p: Vector2 = Vector2(n.pos)*CELL
		if n.parent >= 0:
			var q: Vector2 = Vector2(model.nodes[n.parent].pos)*CELL
			if visible_rect.has_point(p) or visible_rect.has_point(q):
				var color = Color("#167b83") if n.energy > 0.5 else Color("#263741")
				draw_line(q,p,color,2.0,true)
				if detail and n.energy > 0.5:
					draw_circle(q.lerp(p,fmod(elapsed*0.7+float(n.id)*0.17,1.0)),2.1,Color("#86ffeb"))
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
		if n.health <= 0.0 and overlay != 3:
			color = Color("#8c3c42")
		var size: float = 25.0 if n.kind == "core" else 13.0
		var rect = Rect2(p-Vector2.ONE*size/2.0,Vector2.ONE*size)
		if detail:
			draw_rect(rect,color.darkened(0.70))
			draw_rect(rect,color,false,1.4)
		else:
			draw_rect(rect,color)
		if detail:
			draw_rect(rect.grow(-3.0),color.darkened(0.35))
		if selected == n.id:
			draw_rect(rect.grow(4.0),Color("#ffcf66"),false,2.0)

	draw_ms = float(Time.get_ticks_usec()-start)/1000.0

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
