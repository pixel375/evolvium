extends Control
var samples: Array = []
var low: float = 0.0
var high: float = 1.0

func _ready() -> void:
	custom_minimum_size = Vector2(0,112)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func update_samples(history: Array, field: String) -> void:
	var next: Array = []
	for i in range(maxi(0,history.size()-120),history.size()):
		next.append(float(history[i][field]))
	if next == samples:
		return
	samples = next
	low = 0.0
	high = 1.0
	for value in samples:
		high = maxf(high,value)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#0e1b23"))
	var pad: float = 8.0
	var area = Rect2(Vector2.ONE*pad,size-Vector2.ONE*pad*2.0)
	if area.size.x <= 0.0 or area.size.y <= 0.0:
		return
	for i in range(5):
		var y: float = area.position.y+area.size.y*float(i)/4.0
		draw_line(Vector2(area.position.x,y),Vector2(area.end.x,y),Color("#233844"))
	if samples.size() < 2:
		return
	var points = PackedVector2Array()
	for i in range(samples.size()):
		var x: float = area.position.x+area.size.x*float(i)/float(samples.size()-1)
		var y: float = area.end.y-area.size.y*(samples[i]-low)/(high-low)
		points.append(Vector2(x,y))
	draw_polyline(points,Color("#79e4c7"),2.0,true)
	draw_circle(points[-1],3.0,Color("#c3ffeb"))
