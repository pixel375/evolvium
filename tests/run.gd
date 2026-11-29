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
	var trial_count: int = 0
	for n in a.nodes:
		for trial in n.trials:
			trial_count += trial
	check(trial_count > 0, "Local policies receive measured feedback")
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
	var legacy = grid.snapshot()
	legacy.version = 1
	for n in legacy.nodes:
		for field in ["tasks","completed","policy","trials","action"]:
			n.erase(field)
	check(restored.restore(legacy), "Legacy v1 save migrates")
	check(restored.snapshot().version == 2 and restored.work_total == grid.work_total, "Migration preserves work and upgrades schema")
	var worker = Model.new(3)
	worker._add(Vector2i.RIGHT, 0, "processor")
	var unit: Dictionary = worker.nodes[1]
	var initial_bits: int = worker.bits
	check(worker._complete_tasks(unit,2) == 0 and worker.bits == initial_bits, "No reward without queued work")
	unit.tasks = [1,1]
	check(worker._complete_tasks(unit,2) == 2 and worker.bits == initial_bits+2, "Only completed jobs earn Bits")
	check(worker._complete_tasks(unit,2) == 0, "Jobs cannot be paid twice")
	# Controlled hot/cool feedback fixture verifies learning values react to outcomes.
	unit.heat = 39.0
	for i in range(30):
		worker._learn(unit,3,1,1,0.7,39.0)
		unit.heat = 50.0
		worker._learn(unit,3,2,2,1.6,39.0)
		unit.heat = 39.0
	check(unit.policy[4] > unit.policy[5], "Hot policy prefers measured cooler outcome")
	check(unit.trials[4] == 30 and unit.trials[5] == 30, "Feedback sample counts retained")
	var invalid = worker.snapshot()
	invalid.nodes[1].policy = []
	check(not restored.restore(invalid), "Reject malformed policy state")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".bak"))
	print("Evolvium model tests: ", "PASS" if failures == 0 else "FAIL", " (",failures," failures)")
	quit(0 if failures == 0 else 1)
