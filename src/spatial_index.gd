extends RefCounted
## Derived sparse spatial index, independent of simulation and rendering.
const SIDE = 16
var buckets: Dictionary = {}

static func key_for(pos: Vector2i) -> Vector2i:
	return Vector2i(floori(float(pos.x)/SIDE),floori(float(pos.y)/SIDE))

func put(pos: Vector2i, value: int) -> void:
	var key: Vector2i = key_for(pos)
	if not buckets.has(key):
		buckets[key] = {}
	buckets[key][pos] = value

func erase(pos: Vector2i) -> void:
	var key: Vector2i = key_for(pos)
	if not buckets.has(key):
		return
	buckets[key].erase(pos)
	if buckets[key].is_empty():
		buckets.erase(key)

func clear() -> void:
	buckets.clear()

# Inclusive cell bounds. Use the smaller of rectangle chunk count and
# occupied chunk count so sparse worlds do not scan huge empty regions.
func visible_keys(lo: Vector2i, hi: Vector2i) -> Array:
	var result: Array = []
	if lo.x > hi.x or lo.y > hi.y:
		return result
	var first: Vector2i = key_for(lo)
	var last: Vector2i = key_for(hi)
	var area: float = float(last.x-first.x+1)*float(last.y-first.y+1)
	if area <= buckets.size():
		for y in range(first.y,last.y+1):
			for x in range(first.x,last.x+1):
				var key = Vector2i(x,y)
				if buckets.has(key):
					result.append(key)
	else:
		for key in buckets:
			if key.x >= first.x and key.x <= last.x and key.y >= first.y and key.y <= last.y:
				result.append(key)
	return result

func query(lo: Vector2i, hi: Vector2i) -> Array:
	var result: Array = []
	for key in visible_keys(lo,hi):
		var bucket: Dictionary = buckets[key]
		for pos in bucket:
			if pos.x >= lo.x and pos.x <= hi.x and pos.y >= lo.y and pos.y <= hi.y:
				result.append(bucket[pos])
	return result

func positions(lo: Vector2i, hi: Vector2i) -> Array:
	var result: Array = []
	for key in visible_keys(lo,hi):
		for pos in buckets[key]:
			if pos.x >= lo.x and pos.x <= hi.x and pos.y >= lo.y and pos.y <= hi.y:
				result.append(pos)
	return result
