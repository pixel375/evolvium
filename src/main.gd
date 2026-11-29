extends Node2D

const Model = preload("res://src/organism.gd")
const Storage = preload("res://src/storage.gd")
const CELL = 38.0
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

func _ready() -> void:
	var fresh = Model.new(int(Time.get_unix_time_from_system()))
	model = fresh
	var loaded: bool = Storage.load_into(model)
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
	_button(bar, "1x", func(): speed = 1.0)
	_button(bar, "4x", func(): speed = 4.0)
	_button(bar, "16x", func(): speed = 16.0)
	_button(bar, "Follow", func(): follow = true)
	_button(bar, "Save", _save)
	inspect = Label.new()
	column.add_child(inspect)
	var experiment = HBoxContainer.new()
	column.add_child(experiment)
	_button(experiment, "Disable selected", func(): model.damage(selected))
	status = Label.new()
	column.add_child(status)
	status.text = "Save restored" if loaded else "New organism"
	var help = Label.new()
	help.text = "Wheel: zoom | Right drag: pan | Left click: inspect"
	column.add_child(help)
	_refresh()

func _button(parent: Control, caption: String, action: Callable) -> void:
	var b = Button.new()
	b.text = caption
	b.pressed.connect(action)
	parent.add_child(b)

func _save() -> void:
	var err: Error = Storage.write(model)
	status.text = "Saved at tick %d" % model.tick if err == OK else "Save error %d" % err

func _process(delta: float) -> void:
	elapsed += delta
	if not paused:
		accumulator += minf(delta, 0.25) * speed
		var start: int = Time.get_ticks_usec()
		var count: int = 0
		while accumulator >= 0.2 and count < 64 and Time.get_ticks_usec()-start < 6000:
			model.step()
			accumulator -= 0.2
			count += 1
		accumulator = minf(accumulator, 1.0)
	if follow:
		camera.position = camera.position.lerp(Vector2.ZERO, minf(delta*4.0,1.0))
		var view: Vector2 = get_viewport_rect().size
		var target: float = clampf(minf(view.x,view.y)*0.40/(maxf(3.0,model.radius+1.0)*CELL),0.015,2.2)
		camera.zoom = camera.zoom.lerp(Vector2.ONE*target,minf(delta*2.0,1.0))
	autosave += delta
	if autosave >= 30.0:
		autosave = 0.0
		_save()
	_refresh()
	queue_redraw()

func _refresh() -> void:
	hud.text = "Tick %d  |  Components %d  |  Bits %d\nCu %d  Si %d  Al %d  |  Work %d  |  Repairs %d\n%s  %.0fx  |  %s" % [
		model.tick,model.nodes.size(),model.bits,model.stock[0],model.stock[1],model.stock[2],
		model.work_total,model.repairs,"Paused" if paused else "Running",speed,
		model.events[0] if not model.events.is_empty() else "Core awakened"]
	hud.text += "\nPower %.1f generated | %.1f used | %.1f stored" % [model.power.generated,model.power.used,model.power.stored_after]
	hud.text += "\nBlueprints: %d | MK II research: %d/%d trials" % [5 if model.blueprint_unlocked("processor_mk2") else 4, model.research.trial_samples, Model.RESEARCH_SAMPLES]
	inspect.text = "Select a component to inspect"
	if selected >= 0 and selected < model.nodes.size():
		var n: Dictionary = model.nodes[selected]
		inspect.text = "#%d %s | Health %.0f%% | Heat %.1f | Supply %.2f\nAge %d ticks | Work %d | Charge %.1f" % [
			n.id,n.kind,n.health,n.heat,n.energy,model.tick-n.born,n.work,n.charge]
		if Model.is_processor(n.kind):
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
		elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var p: Vector2i = Vector2i((get_global_mouse_position()/CELL).round())
			selected = model.occupied.get(p,-1)
	elif event is InputEventMouseMotion and dragging:
		camera.position -= event.relative/camera.zoom
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		paused = not paused

func _draw() -> void:
	if camera == null:
		return
	var half: Vector2 = get_viewport_rect().size / camera.zoom / 2.0 + Vector2.ONE*CELL*2
	var visible_rect = Rect2(camera.position-half,half*2.0)
	var detail: bool = camera.zoom.x > 0.25
	for n in model.nodes:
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
		var color = Color("#30b4bd")
		match n.kind:
			"core": color = Color("#79ffe3")
			"capacitor": color = Color("#6c9ef2")
			"resistor": color = Color("#d2ac6a")
			"collector": color = Color("#83d58b")
			"processor_mk2": color = Color("#b28bff")
		if n.health <= 0.0:
			color = Color("#8c3c42")
		var size: float = 25.0 if n.kind == "core" else 13.0
		var rect = Rect2(p-Vector2.ONE*size/2.0,Vector2.ONE*size)
		draw_rect(rect,color.darkened(0.70))
		draw_rect(rect,color,false,1.4)
		if detail:
			draw_rect(rect.grow(-3.0),color.darkened(0.35))
		if selected == n.id:
			draw_rect(rect.grow(4.0),Color("#ffcf66"),false,2.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(status):
		_save()
