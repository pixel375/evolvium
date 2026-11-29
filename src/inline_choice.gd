extends HBoxContainer
signal item_selected(index: int)
var items: Array = []
var selected: int = -1
var item_count: int:
	get: return items.size()
var value_label: Label
var back: Button
var next: Button

func _init() -> void:
	back = Button.new()
	back.text = "‹"
	back.custom_minimum_size.x = 34
	back.pressed.connect(func(): _cycle(-1))
	add_child(back)
	value_label = Label.new()
	value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(value_label)
	next = Button.new()
	next.text = "›"
	next.custom_minimum_size.x = 34
	next.pressed.connect(func(): _cycle(1))
	add_child(next)

func add_item(label: String, id: int = -1) -> void:
	items.append({"text":label,"id":items.size() if id == -1 else id,"meta":null,"disabled":false})
	if selected < 0:
		select(0)

func select(index: int) -> void:
	if index >= 0 and index < items.size() and not items[index].disabled:
		selected = index
		value_label.text = items[index].text

func _cycle(direction: int) -> void:
	for i in range(1,items.size()+1):
		var candidate: int = posmod(selected+i*direction,items.size())
		if not items[candidate].disabled:
			select(candidate)
			item_selected.emit(selected)
			return

func set_item_metadata(index: int, value: Variant) -> void:
	items[index].meta = value

func get_item_metadata(index: int) -> Variant:
	return items[index].meta

func get_item_text(index: int) -> String:
	return items[index].text

func get_selected_id() -> int:
	return items[selected].id

func set_item_disabled(index: int, disabled: bool) -> void:
	if items[index].disabled == disabled:
		return
	items[index].disabled = disabled
	if selected == index and disabled:
		_cycle(1)
