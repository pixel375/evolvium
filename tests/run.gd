extends SceneTree

const Model = preload("res://src/organism.gd")
const Storage = preload("res://src/storage.gd")
var failures: int = 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	var a = Model.new(12345)
	var b = Model.new(12345)
	for i in range(300):
		a.step()
		b.step()
	check(a.nodes.size() > 5, "Growth should occur")
	check(a.nodes[0].health == 100.0, "Starter core should be thermally stable")
	check(a.snapshot() == b.snapshot(), "Same seed should replay")
	check(a.bits >= 0, "Bits nonnegative")
	for amount in a.stock:
		check(amount >= 0, "Materials nonnegative")
	check(a.occupied.size() == a.nodes.size(), "Unique coordinates")
	for n in a.nodes:
		check(n.id == 0 or n.parent < n.id, "Parent ordering")
		check(n.health >= 0.0 and n.health <= 100.0, "Health bounds")
	var path = "user://test-organism.save"
	check(Storage.write(a,path) == OK, "Save write")
	var c = Model.new(0)
	check(Storage.load_into(c,path), "Save load")
	check(a.snapshot() == c.snapshot(), "Exact snapshot")
	for i in range(60):
		a.step()
		c.step()
	check(a.snapshot() == c.snapshot(), "Exact continuation")
	var bad = a.snapshot()
	bad.bits = -1
	check(not c.restore(bad), "Reject negative balance")
	check(a.snapshot() == c.snapshot(), "Reject without mutation")
	a.damage(1)
	check(a.nodes[1].health == 0.0, "Damage applied")
	for i in range(80):
		a.step()
	check(a.repairs > 0, "Reachable damaged component repaired")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".bak"))
	print("Evolvium model tests: ", "PASS" if failures == 0 else "FAIL", " (",failures," failures)")
	quit(0 if failures == 0 else 1)
