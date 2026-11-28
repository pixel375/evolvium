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
	check(a.stock[0] >= Model.REPAIR_COPPER, "Growth preserves copper reserve")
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
	var repair_model = Model.new(17)
	repair_model._add(Vector2i.RIGHT, 0, "processor")
	repair_model.damage(1)
	check(repair_model.nodes[1].health == 0.0, "Damage applied")
	for i in range(8):
		repair_model.step()
	check(repair_model.nodes[1].health > 0.0 and repair_model.repairs == 1, "Reachable damaged component repaired")
	var reserve = Model.new(88)
	reserve.stock[0] = Model.REPAIR_COPPER + 1
	check(not reserve._can_build("resistor"), "Cannot spend reserved copper")
	reserve.stock[0] = 60
	reserve.bits = Model.REPAIR_BITS + 7
	check(not reserve._can_build("resistor"), "Cannot spend reserved Bits")
	var grid = Model.new(71)
	grid._add(Vector2i.RIGHT, 0, "capacitor")
	grid._add(Vector2i.LEFT, 0, "resistor")
	grid._add(Vector2i(2,0), 1, "collector")
	grid._add(Vector2i(3,0), 3, "processor")
	for i in range(240):
		grid.step()
		var ledger: Dictionary = grid.power
		var error: float = ledger.generated + ledger.stored_before - ledger.used - ledger.lost - ledger.unused - ledger.stored_after
		check(absf(error) < 0.00001, "Energy conserved at tick %d: %f" % [grid.tick,error])
		check(grid.bits >= 0, "Stress: nonnegative Bits")
		for amount in grid.stock:
			check(amount >= 0, "Stress: nonnegative stock")
	grid.damage(1)
	grid.step()
	check(grid.nodes[1].energy == 0.0 or grid.nodes[1].health > 0.0, "Failed node has no supply")
	var restored = Model.new(0)
	check(restored.restore(grid.snapshot()), "Collector snapshot validates")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".bak"))
	print("Evolvium model tests: ", "PASS" if failures == 0 else "FAIL", " (",failures," failures)")
	quit(0 if failures == 0 else 1)
