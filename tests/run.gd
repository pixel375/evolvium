extends SceneTree

const Model = preload("res://src/organism.gd")
const Storage = preload("res://src/storage.gd")
const Monitor = preload("res://src/system_monitor.gd")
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
	var emergency = Model.new(17)
	emergency._add(Vector2i.RIGHT, 0, "processor")
	emergency.damage(1)
	emergency.stock = [Model.REPAIR_COPPER,0,0,0,0,0,0]
	emergency.deposits[Vector2i.ZERO] = [0,0]
	emergency.bits = Model.REPAIR_BITS
	emergency.tick = 7
	emergency.step()
	check(emergency.repairs == 1 and emergency.stock[0] == 0, "Repairs may spend the protected reserve")
	var reserve = Model.new(88)
	reserve.stock[0] = Model.REPAIR_COPPER + 1
	check(not reserve._can_build("resistor"), "Cannot spend reserved copper")
	reserve.stock[0] = 60
	reserve.bits = Model.REPAIR_BITS + 7
	check(not reserve._can_build("resistor"), "Cannot spend reserved Bits")
	reserve.bits = Model.REPAIR_BITS + 8
	reserve.stock = [Model.REPAIR_COPPER + 2,1,0,0,0,0,0]
	check(reserve._can_build("resistor"), "Can build exactly above reserves")
	reserve._pay("resistor")
	check(reserve.bits == Model.REPAIR_BITS and reserve.stock[0] == Model.REPAIR_COPPER, "Construction leaves reserves intact")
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
	var migration = Model.new(7)
	migration._add(Vector2i.RIGHT,0,"processor")
	migration.nodes[1].tasks = [1,0]
	migration._complete_tasks(migration.nodes[1],1)
	var legacy = migration.snapshot()
	legacy.version = 1
	legacy.stock = legacy.stock.slice(0,3)
	legacy.erase("deep_deposits")
	legacy.erase("research")
	for n in legacy.nodes:
		for field in ["tasks","completed","policy","trials","action"]:
			n.erase(field)
	check(restored.restore(legacy), "Legacy v1 save migrates")
	check(restored.snapshot().version == Model.VERSION and restored.work_total == migration.work_total, "Migration preserves work and upgrades schema")
	var v2 = migration.snapshot()
	v2.version = 2
	v2.stock = v2.stock.slice(0,3)
	v2.erase("deep_deposits")
	v2.erase("research")
	check(restored.restore(v2), "Legacy v2 save migrates")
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
	worker._add(Vector2i(2,0),1,"processor")
	check(is_equal_approx(worker.nodes[2].policy[4],unit.policy[4]*0.75), "Child inherits measured policy estimate")
	check(worker.nodes[2].trials[4] == 0 and worker.nodes[2].work == 0, "Child does not inherit observations or work")
	var experiment = Model.new(10)
	experiment._add(Vector2i.RIGHT,0,"processor")
	check(not experiment._can_build("processor_mk2"), "Prototype locked before measured discovery")
	for i in range(Model.RESEARCH_SAMPLES):
		experiment._record_trial(experiment.nodes[1],false,0.7)
		experiment._record_trial(experiment.nodes[1],true,Model.MK2_COST)
	check(experiment.blueprint_unlocked("processor_mk2"), "Measured energy improvement unlocks blueprint")
	check(experiment._can_build("processor_mk2"), "Discovered blueprint is buildable")
	experiment._pay("processor_mk2")
	experiment._add(Vector2i(2,0),1,"processor_mk2")
	check(experiment._action_cost(experiment.nodes[2],1) < experiment._action_cost(experiment.nodes[1],1), "New design has real modeled energy advantage")
	check(restored.restore(experiment.snapshot()) and restored.blueprint_unlocked("processor_mk2"), "Discovery survives restore")
	var live_trial = Model.new(11)
	live_trial._add(Vector2i.RIGHT,0,"processor")
	for i in range(180):
		live_trial.tick += 1
		live_trial._power_tick(false,true)
	check(live_trial.blueprint_unlocked("processor_mk2"), "Completed simulated jobs can discover blueprint autonomously")
	# Fixed topology and identical demand; report outcomes, do not assume learning wins.
	for world_seed in [11,29,71]:
		var adaptive = Model.new(world_seed)
		var fixed = Model.new(world_seed)
		for sim in [adaptive,fixed]:
			sim._add(Vector2i.RIGHT,0,"processor")
			sim._add(Vector2i(2,0),1,"processor")
		var adaptive_energy: float = 0.0
		var fixed_energy: float = 0.0
		for i in range(300):
			adaptive.tick += 1
			fixed.tick += 1
			adaptive._power_tick(true,false)
			fixed._power_tick(false,false)
			adaptive_energy += adaptive.power.used
			fixed_energy += fixed.power.used
		print("Baseline seed ",world_seed,": learned work=",adaptive.work_total," energy=",adaptive_energy," fixed work=",fixed.work_total," energy=",fixed_energy)
		check(adaptive.work_total > 0 and fixed.work_total > 0, "Both benchmark policies do useful work")
	var factory = Model.new(42)
	check(not factory.queue_fabrication("processor_mk2"), "Locked design cannot be fabricated")
	var starting: Array = factory.stock.duplicate()
	var balance: int = factory.bits
	check(factory.queue_fabrication("processor"), "Reserve fabrication materials")
	check(factory.stock[0] == starting[0]-4 and factory.bits == balance, "Materials reserved once, installation Bits separate")
	check(factory.cancel_job(0) and factory.stock == starting, "Unstarted fabrication refunds materials")
	check(factory.queue_fabrication("processor"), "Queue fabrication again")
	for i in range(Model.FABRICATE_TICKS):
		factory.step(false)
	check(factory.inventory.get("processor",0) == 1 and factory.jobs.is_empty(), "Energy-paid fabrication yields stock")
	balance = factory.bits
	check(factory.queue_install("processor",0), "Reserve adjacent installation")
	check(factory.bits == balance-18 and factory.inventory["processor"] == 0, "Install reserves part and Bits")
	var target_pos: Vector2i = factory.jobs[0].pos
	check(factory._reserved_position(target_pos), "Reserved coordinate cannot be used by growth")
	check(not factory.queue_install("processor",0), "No duplicate use of reserved component")
	factory.step(false)
	var copy = Model.new(0)
	check(copy.restore(factory.snapshot()), "Queued job restores")
	check(copy.snapshot() == factory.snapshot(), "Queue snapshot exact")
	var install_ticks: int = factory.jobs[0].total
	for i in range(install_ticks):
		factory.step(false)
		copy.step(false)
	check(factory.snapshot() == copy.snapshot(), "Construction continuation deterministic")
	check(factory.occupied.has(target_pos) and factory.jobs.is_empty(), "Installation completed in reserved position")
	check(Model._install_duration(Vector2i(10,0)) > Model._install_duration(Vector2i.RIGHT), "Distant installation requires more work")
	factory.inventory["capacitor"] = 1
	check(factory.queue_install("capacitor",1), "Remote installation queued")
	factory.nodes[1].health = 0.0
	factory.tick = 1
	factory.step(false)
	check(factory.jobs[0].done == 0, "Unpowered worker stalls construction")
	check(factory.cancel_job(0) and factory.inventory["capacitor"] == 1, "Cancelled installation returns uninstalled part")
	var v3 = migration.snapshot()
	v3.version = 3
	v3.stock = v3.stock.slice(0,3)
	v3.erase("deep_deposits")
	v3.erase("inventory")
	v3.erase("jobs")
	check(restored.restore(v3) and restored.jobs.is_empty(), "v3 migrates empty inventory and queue")
	var ore = Model.new(19)
	ore.deposits[Vector2i.ZERO] = [0,0]
	ore._mine(Vector2i.ZERO)
	var vein: Array = ore.deep_deposits[Vector2i.ZERO]
	check(vein[0] >= 3 and vein[0] <= 6 and ore.stock[vein[0]] == 1, "Deep vein produces new material")
	var remaining_ore: int = vein[1]
	for i in range(remaining_ore+5):
		ore._mine(Vector2i.ZERO)
	check(vein[1] == 0 and ore.stock[vein[0]] == remaining_ore+1, "Deep deposits finite")
	check(not ore.queue_fabrication("cooler"), "Cooler requires advanced materials")
	ore.stock = [60,40,30,1,2,1,1]
	check(ore.queue_fabrication("cooler"), "Advanced recipe can be reserved")
	check(ore.stock.slice(3) == [0,0,0,0], "All advanced ingredients charged")
	check(ore.cancel_job(0) and ore.stock.slice(3) == [1,2,1,1], "Advanced ingredients refunded before work")
	var thermal = Model.new(24)
	var control = Model.new(24)
	thermal._add(Vector2i.RIGHT,0,"cooler")
	control._add(Vector2i.RIGHT,0,"capacitor")
	# At steady state, powered cooler reduces parent heat despite its load.
	for i in range(60):
		thermal.step(false)
		control.step(false)
		var ledger: Dictionary = thermal.power
		check(absf(ledger.generated+ledger.stored_before-ledger.used-ledger.lost-ledger.unused-ledger.stored_after)<0.00001,"Cooling energy accounted")
	check(thermal.nodes[0].heat < control.nodes[0].heat,"Powered cooler reduces parent heat")
	var recycle = Model.new(9)
	recycle._add(Vector2i.RIGHT,0,"processor")
	recycle._add(Vector2i(2,0),1,"capacitor")
	check(not recycle.dismantle(0) and not recycle.dismantle(1), "Core and live branch protected")
	var before_recycle: int = recycle.stock[0]
	var before_bits: int = recycle.bits
	check(recycle.dismantle(2), "Leaf dismantled")
	check(recycle.stock[0] == before_recycle+1 and recycle.bits == before_bits, "Partial material recovery, no Bits refund")
	check(not recycle.dismantle(2) and not recycle.occupied.has(Vector2i(2,0)), "No repeat salvage, slot freed")
	recycle._add(Vector2i(2,0),1,"resistor")
	check(recycle.nodes[3].id == 3 and recycle.nodes[2].retired, "Reused site has fresh ID")
	check(restored.restore(recycle.snapshot()) and restored.occupied[Vector2i(2,0)] == 3, "Retired ID and reused coordinate survive save")
	for i in range(16):
		recycle.step(false)
	check(recycle.nodes[2].health == 0.0 and recycle.nodes[2].retired, "Retired component not repaired")
	var replacement = Model.new(14)
	replacement._add(Vector2i.RIGHT,0,"processor")
	for i in range(Model.RESEARCH_SAMPLES):
		replacement._record_trial(replacement.nodes[1],false,0.7)
		replacement._record_trial(replacement.nodes[1],true,Model.MK2_COST)
	replacement.inventory["processor_mk2"] = 1
	check(replacement.queue_install("processor_mk2",1,true), "Compatible replacement queued")
	check(not replacement.dismantle(1), "Queued replacement protects target")
	for i in range(Model._install_duration(Vector2i.RIGHT)):
		replacement.step(false)
	check(replacement.jobs.is_empty() and replacement.nodes[1].kind == "processor_mk2" and replacement.nodes[1].parent == 0, "Replacement retains identity and link")
	var v4 = migration.snapshot()
	v4.version = 4
	v4.stock = v4.stock.slice(0,3)
	v4.erase("deep_deposits")
	check(restored.restore(v4) and restored.stock.size() == 7 and restored.stock.slice(3) == [0,0,0,0], "v4 resource migration preserves original balances")
	var epidemic = Model.new(51)
	epidemic._add(Vector2i.RIGHT,0,"processor")
	epidemic._add(Vector2i(2,0),1,"processor")
	check(not epidemic.inject_infection(-1,1) and not epidemic.inject_infection(1,9), "Invalid injection rejected")
	check(epidemic.inject_infection(1,1) and not epidemic.inject_infection(1,2), "One infection per component")
	for i in range(4):
		epidemic.step(false)
	var infected_copy = Model.new(0)
	check(infected_copy.restore(epidemic.snapshot()), "Infection save roundtrip")
	for i in range(60):
		epidemic.step(false)
		infected_copy.step(false)
		var ledger: Dictionary = epidemic.power
		check(absf(ledger.generated+ledger.stored_before-ledger.used-ledger.lost-ledger.unused-ledger.stored_after)<0.00001,"Infection and treatment energy conserved")
	check(epidemic.snapshot() == infected_copy.snapshot(), "Outbreak continuation deterministic")
	check(epidemic.infected_count() == 0 and epidemic.outbreak.recovered > 0 and epidemic.outbreak.last_duration > 0, "Autonomous outbreak recovery")
	check(epidemic.nodes[1].immunity[0] > 0, "Recovered component retains strain memory")
	var known = Model.new(10)
	known._add(Vector2i.RIGHT,0,"processor")
	known.nodes[1].immunity[0] = 3
	known.inject_infection(1,1)
	known.step(false)
	known.step(false)
	check(known.nodes[1].isolated and known.outbreak.detected == 1, "Prior strain memory accelerates recognition")
	known.tick = 3
	known._infection_tick()
	check(known.nodes[0].infection == 0, "Quarantine blocks link spread")
	var parasite = Model.new(4)
	var clean = Model.new(4)
	parasite.inject_infection(0,1)
	parasite._power_tick(false,false)
	clean._power_tick(false,false)
	check(parasite.power.used > clean.power.used, "Parasite consumes actual simulated energy")
	var heat_attack = Model.new(4)
	heat_attack.inject_infection(0,2)
	heat_attack._power_tick(false,false)
	check(heat_attack.nodes[0].heat > clean.nodes[0].heat, "Thermal infection raises temperature")
	var old_v5 = migration.snapshot()
	old_v5.version = 5
	old_v5.erase("outbreak")
	for n in old_v5.nodes:
		for field in ["infection","infection_age","isolated","treatment","immunity"]:
			n.erase(field)
	check(restored.restore(old_v5) and restored.infected_count() == 0, "v5 migrates clean immune state")
	var v6 = epidemic.snapshot()
	v6.version = 6
	for n in v6.nodes:
		n.immunity = n.immunity.slice(0,2)
		n.erase("security_active")
	check(restored.restore(v6) and restored.nodes[1].immunity[0] == epidemic.nodes[1].immunity[0] and restored.nodes[1].immunity[2] == 0,"v6 retains existing immunity and adds new strain slot")
	var disrupted = Model.new(4)
	var signal_control = Model.new(4)
	disrupted.inject_infection(0,3)
	disrupted.tick = 2
	signal_control.tick = 2
	disrupted.nodes[0].tasks = [1,1]
	signal_control.nodes[0].tasks = [1,1]
	disrupted._power_tick(false,false)
	signal_control._power_tick(false,false)
	check(disrupted.work_total < signal_control.work_total,"Signal strain interrupts simulated work")
	var guard = Model.new(32)
	guard._add(Vector2i.RIGHT,0,"security")
	guard.step(false)
	check(guard.nodes[1].security_active and guard.security_coverage().has(0),"Powered security protects parent")
	var ledger_guard: Dictionary = guard.power
	check(absf(ledger_guard.generated+ledger_guard.stored_before-ledger_guard.used-ledger_guard.lost-ledger_guard.unused-ledger_guard.stored_after)<0.00001,"Security energy conserved")
	guard.inject_infection(0,1)
	guard.nodes[0].infection_age = 4
	guard._infection_tick()
	check(guard.nodes[0].isolated,"Security accelerates recognition")
	guard.damage(1)
	check(not guard.security_coverage().has(0),"Failed security provides no protection")
	var invalid_infection = epidemic.snapshot()
	invalid_infection.nodes[1].immunity = [9,0,0]
	check(not restored.restore(invalid_infection), "Malformed immune memory rejected")
	# Controlled comparison: same topology, no growth, defense on/off.
	for world_seed in [11,29,71]:
		var protected_sim = Model.new(world_seed)
		var unprotected_sim = Model.new(world_seed)
		for sim in [protected_sim,unprotected_sim]:
			for i in range(1,5):
				sim._add(Vector2i(i,0),i-1,"processor")
			sim.inject_infection(1,1)
		for i in range(100):
			protected_sim.step(false,true)
			unprotected_sim.step(false,false)
		print("Immune baseline seed ",world_seed,": defended active=",protected_sim.infected_count()," peak=",protected_sim.outbreak.peak," cleared=",protected_sim.outbreak.recovered," unprotected active=",unprotected_sim.infected_count()," peak=",unprotected_sim.outbreak.peak)
	var backup_path: String = "user://test-recovery.save"
	var backup_model = Model.new(90)
	check(Storage.write(backup_model,backup_path) == OK, "Initial recovery save")
	var expected_backup: Dictionary = backup_model.snapshot()
	backup_model.step(false)
	check(Storage.write(backup_model,backup_path) == OK, "Rotated valid backup")
	var broken = FileAccess.open(backup_path,FileAccess.WRITE)
	broken.store_var({"version":-1},false)
	broken.close()
	check(Storage.load_into(restored,backup_path) and restored.snapshot() == expected_backup, "Invalid primary falls back to backup")
	check(Storage.write(backup_model,backup_path) == OK, "Write after primary corruption")
	check(Storage._load_one(restored,backup_path+".bak") and restored.snapshot() == expected_backup, "Corrupt primary never overwrites good backup")
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(backup_path+suffix))
	var lab_path: String = "user://test-laboratory-clone.save"
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(lab_path+suffix))
	var original = Model.new(87)
	original.step(false)
	var original_state: Dictionary = original.snapshot()
	check(Storage.clone_new(original,lab_path) == OK,"Clone saved to unused slot")
	check(Storage.clone_new(original,lab_path) == ERR_ALREADY_EXISTS,"Existing lab cannot be overwritten")
	var lab = Model.new(0)
	check(Storage.load_into(lab,lab_path) and lab.snapshot() == original_state,"Clone exact initial state")
	lab.inject_infection(0,3)
	lab.step(false)
	check(Storage.write(lab,lab_path) == OK and original.snapshot() == original_state,"Lab experiment leaves main model unchanged")
	check(Storage.slot_path(0) != Storage.slot_path(1) and Storage.slot_path(1) != Storage.slot_path(2) and Storage.slot_path(99).is_empty(),"Fixed isolated save paths")
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(lab_path+suffix))
	var stress = Model.new(2026)
	var start_us: int = Time.get_ticks_usec()
	for i in range(2000):
		stress.step()
		if i % 100 == 0:
			var ledger: Dictionary = stress.power
			check(absf(ledger.generated+ledger.stored_before-ledger.used-ledger.lost-ledger.unused-ledger.stored_after)<0.00001,"Stress energy ledger")
			check(stress.bits >= 0,"Stress Bits balance")
			for amount in stress.stock:
				check(amount >= 0,"Stress material balance")
	check(restored.restore(stress.snapshot()) and restored.snapshot() == stress.snapshot(),"Longer run save roundtrip")
	print("Stress 2000 ticks: nodes=",stress.occupied.size()," work=",stress.work_total," elapsed_us=",Time.get_ticks_usec()-start_us)
	var scout = Model.new(33)
	scout.stock = [3,1,0,0,0,0,0]
	for direction in Model.DIRECTIONS:
		scout.deposits[direction] = [0,0]
	scout.deposits[Vector2i.RIGHT] = [1,2]
	check(scout._prospect(scout.nodes[0]),"Adjacent finite vein accessible")
	check(scout.stock[1] == 2 and scout.prospect_total == 1,"Prospecting credits one extracted unit")
	check(scout._prospect(scout.nodes[0]) and not scout._prospect(scout.nodes[0]),"Exhaustion prevents resource duplication")
	var route = Model.new(61)
	route._add(Vector2i.RIGHT,0,"processor")
	route._add(Vector2i.DOWN,0,"collector")
	route._add(Vector2i(1,1),1,"processor")
	route.damage(1)
	route.nodes[2].energy = 4.0
	var route_bits: int = route.bits
	var route_copper: int = route.stock[0]
	check(route.try_reroute(3) and route.nodes[3].parent == 2,"Alternative adjacent older parent reconnects node")
	check(route.bits == route_bits-Model.REROUTE_BITS and route.stock[0] == route_copper-Model.REROUTE_COPPER,"Reroute cost paid exactly once")
	check(not route.try_reroute(3),"Healthy route not replaced")
	check(restored.restore(route.snapshot()) and restored.nodes[3].parent == 2,"Rerouted topology persists")
	route.step(false)
	check(route.nodes[3].energy > 0.0,"Alternative parent restores power")
	var old_v7 = route.snapshot()
	old_v7.version = 7
	for field in ["history","prospected","reroutes"]:
		old_v7.erase(field)
	check(restored.restore(old_v7) and restored.history.is_empty() and restored.reroutes == 0,"v7 migrates with empty history")
	var chronicle = Model.new(17)
	for i in range(150):
		chronicle.step(false)
	check(chronicle.history.size() == 3 and chronicle.history.back().tick == 150,"Periodic history samples")
	check(restored.restore(chronicle.snapshot()) and restored.history == chronicle.history,"History roundtrip")
	var bad_history = chronicle.snapshot()
	bad_history.history[1].tick = 0
	check(not restored.restore(bad_history),"Reject nonmonotonic history")
	print("Growth diagnostic 2000 ticks: materials=",stress.stock," prospected=",stress.prospect_total," reroutes=",stress.reroutes)
	# Synthetic fixed topologies isolate tick cost; not organic growth or render performance.
	for size in [1000,10000,100000]:
		var large = Model.new(57)
		var width: int = 100
		for i in range(1,size):
			var x: int = i % width
			var y: int = floori(float(i)/width)
			var parent: int = i-1 if x > 0 else i-width
			large._add(Vector2i(x,y),parent,"collector" if i%5 == 0 else "processor")
		var clock: int = Time.get_ticks_usec()
		var rounds: int = 3 if size == 100000 else 20
		for i in range(rounds):
			large.step(false)
		var duration: int = Time.get_ticks_usec()-clock
		check(large.occupied.size() == size,"Synthetic topology count")
		var ledger_large: Dictionary = large.power
		check(absf(ledger_large.generated+ledger_large.stored_before-ledger_large.used-ledger_large.lost-ledger_large.unused-ledger_large.stored_after)<0.001,"Large topology energy conserved")
		print("Scale benchmark nodes=",size," ticks=",rounds," elapsed_us=",duration," work=",large.work_total)
	var digger = Model.new(14)
	digger._add(Vector2i.RIGHT,0,"extractor")
	digger.stock = [3,100,100,10,10,10,10]
	for direction in Model.DIRECTIONS+Model.EXTRACTOR_RANGE:
		digger.deposits[Vector2i.RIGHT+direction] = [0,0]
	digger.deposits[Vector2i(3,0)] = [0,2]
	check(not digger._prospect(digger.nodes[1]),"Ordinary prospect cannot reach distant vein")
	check(digger._prospect(digger.nodes[1],true),"Extractor reaches distance two")
	check(digger.stock[0] == 4 and digger.extractor_total == 1,"Extractor credits finite ore once")
	check(digger._prospect(digger.nodes[1],true) and not digger._prospect(digger.nodes[1],true),"Extractor respects depletion")
	check(restored.restore(digger.snapshot()) and restored.extractor_total == 2,"Extractor counter persists")
	var v8 = route.snapshot()
	v8.version = 8
	v8.erase("extracted")
	check(restored.restore(v8) and restored.extractor_total == 0,"v8 migration initializes extraction count")
	var invalid_extraction = digger.snapshot()
	invalid_extraction.extracted = invalid_extraction.prospected+1
	check(not restored.restore(invalid_extraction),"Impossible extraction count rejected")
	# Equal share check: a dead child must not consume any parent share.
	var branch = Model.new(19)
	branch._add(Vector2i.RIGHT,0,"processor")
	branch._add(Vector2i.LEFT,0,"processor")
	branch.damage(2)
	branch._power_tick(false,false)
	check(is_equal_approx(branch.nodes[1].energy,(Model.CORE_POWER-0.15-0.7-0.25)*Model.LINK_EFFICIENCY),"Single live child gets all remaining parent energy")
	check(branch.nodes[2].energy == 0.0,"Dead child receives no power")
	# Cooperative execution must preserve exact simulation order, including
	# RNG, energy accounting, growth, infection, research and history.
	var sync_sim = Model.new(715)
	var sliced_sim = Model.new(715)
	for sim in [sync_sim,sliced_sim]:
		sim._add(Vector2i.RIGHT,0,"processor")
		sim._add(Vector2i.DOWN,0,"capacitor")
		sim._add(Vector2i(2,0),1,"collector")
		sim.inject_infection(1,2)
		sim.queue_fabrication("processor")
	for round_index in range(180):
		sync_sim.step()
		check(sliced_sim.begin_step(),"Start sliced tick")
		check(not sliced_sim.begin_step(),"No nested tick")
		var chunks: int = 0
		while not sliced_sim.advance_step(1+round_index%7):
			chunks += 1
		check(chunks > 0 and not sliced_sim.step_pending,"Tick completes across chunks")
		check(sliced_sim.snapshot() == sync_sim.snapshot(),"Sliced and synchronous state match")
		check(sliced_sim.power == sync_sim.power,"Sliced and synchronous power ledger match")
	var boundary_path: String = "user://test-tick-boundary.save"
	check(sliced_sim.begin_step(),"Begin pending save fixture")
	check(Storage.write(sliced_sim,boundary_path) == ERR_BUSY,"Reject partial tick save")
	check(not sliced_sim.restore(sync_sim.snapshot()),"Reject restore during active tick")
	while not sliced_sim.advance_step(2):
		pass
	check(Storage.write(sliced_sim,boundary_path) == OK,"Completed tick can be saved")
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(boundary_path+suffix))
	# Sparse spatial index correctness, including negative chunk boundaries.
	var Spatial = preload("res://src/spatial_index.gd")
	var grid_index = Spatial.new()
	grid_index.put(Vector2i(-16,-1),1)
	grid_index.put(Vector2i(-17,0),2)
	grid_index.put(Vector2i(0,0),3)
	grid_index.put(Vector2i(16,16),4)
	check(Spatial.key_for(Vector2i(-1,-17)) == Vector2i(-1,-2),"Negative spatial coordinates floor correctly")
	var nearby: Array = grid_index.query(Vector2i(-16,-1),Vector2i.ZERO)
	nearby.sort()
	check(nearby == [1,3],"Exact viewport query across chunk boundary")
	check(grid_index.query(Vector2i(1000,1000),Vector2i(1100,1100)).is_empty(),"Empty view returns no items")
	check(grid_index.query(Vector2i(-100000,-100000),Vector2i(100000,100000)).size() == 4,"Sparse large view avoids empty grid enumeration")
	grid_index.erase(Vector2i(-17,0))
	check(not grid_index.buckets.has(Vector2i(-2,0)),"Empty chunks removed")
	var indexed = Model.new(12)
	indexed._add(Vector2i.LEFT,0,"processor")
	indexed._mine(Vector2i(-17,0))
	check(indexed.deposit_spatial.positions(Vector2i(-20,-2),Vector2i(-15,2)) == [Vector2i(-17,0)],"Deposit index tracks discovery")
	check(indexed.dismantle(1),"Indexed leaf removed")
	indexed._add(Vector2i.LEFT,0,"capacitor")
	check(indexed.spatial.query(Vector2i.LEFT,Vector2i.LEFT) == [2],"Index excludes retired ID and includes reused position")
	check(restored.restore(indexed.snapshot()),"Indexed save restore")
	check(restored.spatial.query(Vector2i.LEFT,Vector2i.LEFT) == [2],"Derived index rebuilt on restore")
	check(restored.deposit_spatial.positions(Vector2i(-20,-2),Vector2i(-15,2)) == [Vector2i(-17,0)],"Deposit index rebuilt")
	var viewport_model = Model.new(53)
	for i in range(1,10000):
		var x: int = i%100
		var y: int = floori(float(i)/100)
		viewport_model._add(Vector2i(x,y),i-1 if x>0 else i-100,"processor")
	var query_start: int = Time.get_ticks_usec()
	var visible: Array = []
	for i in range(100):
		visible = viewport_model.spatial.query(Vector2i(20,20),Vector2i(39,39))
	var query_time: int = Time.get_ticks_usec()-query_start
	check(visible.size() == 400,"Viewport returns 400 of 10000 components")
	check(viewport_model.spatial.visible_keys(Vector2i.ZERO,Vector2i(99,99)).size() == 49,"10000 dense components summarized into 49 chunks")
	print("Spatial benchmark: nodes=10000 visible=",visible.size()," queries=100 elapsed_us=",query_time," overview_chunks=49")
	# Regional storage and transport: stock moves only after paid work.
	var logistics = Model.new(882)
	logistics._add(Vector2i.RIGHT,0,"hub")
	var original_stock: Array = logistics.stock.duplicate()
	check(not logistics.queue_fabrication("processor",1),"Empty hub cannot fabricate")
	check(not logistics.queue_supply("processor",0),"Core is not a regional destination")
	check(logistics.queue_supply("processor",1),"Supply reserves central recipe")
	check(logistics.stock[0] == original_stock[0]-4 and logistics.hub_stock[1][0] == 0,"In-transit cargo not available at destination")
	check(logistics.hub_committed(1) == 8,"Reserved delivery occupies hub capacity")
	check(logistics.cancel_job(0) and logistics.stock == original_stock,"Cancelled shipment returns central materials")
	check(logistics.queue_supply("processor",1),"Requeue shipment")
	logistics.step(false)
	var delivery_copy = Model.new(0)
	check(delivery_copy.restore(logistics.snapshot()),"In-transit shipment persists")
	check(not logistics.can_dismantle(1),"Pending shipment protects hub")
	for i in range(Model._delivery_duration(Vector2i.RIGHT)):
		logistics.step(false)
		delivery_copy.step(false)
	check(logistics.snapshot() == delivery_copy.snapshot(),"Shipment continuation deterministic")
	check(logistics.jobs.is_empty() and logistics.hub_stock[1].slice(0,3) == [4,3,1] and logistics.delivered_total == 8,"Paid shipment delivered exactly once")
	check(not logistics.can_dismantle(1),"Nonempty warehouse cannot be dismantled")
	var before_fab: Array = logistics.stock.duplicate()
	check(logistics.queue_fabrication("processor",1),"Regional fabrication reserves local materials")
	check(logistics.stock == before_fab and logistics.hub_stock[1].slice(0,3) == [0,0,0],"Fabrication does not duplicate central charge")
	check(logistics.cancel_job(0) and logistics.hub_stock[1].slice(0,3) == [4,3,1],"Unstarted regional fabrication returns local cargo")
	check(logistics.queue_fabrication("processor",1),"Requeue local manufacturing")
	for i in range(Model.FABRICATE_TICKS):
		logistics.step(false)
		var energy_ledger: Dictionary = logistics.power
		check(absf(energy_ledger.generated+energy_ledger.stored_before-energy_ledger.used-energy_ledger.lost-energy_ledger.unused-energy_ledger.stored_after)<0.00001,"Regional manufacturing energy conserved")
	check(logistics.jobs.is_empty() and logistics.hub_parts[1].get("processor",0) == 1 and logistics.inventory.get("processor",0) == 0,"Hub manufactures local finished part")
	check(not logistics.can_dismantle(1),"Stocked finished part protects hub")
	check(logistics.queue_return_part("processor",1),"Return part reserves local inventory")
	check(logistics.hub_parts[1]["processor"] == 0 and logistics.inventory.get("processor",0) == 0,"Part unavailable in transit")
	check(logistics.cancel_job(0) and logistics.hub_parts[1]["processor"] == 1,"Return cancellation restores part")
	check(logistics.queue_return_part("processor",1),"Requeue part return")
	for i in range(Model._delivery_duration(Vector2i.RIGHT)):
		logistics.step(false)
	check(logistics.inventory.get("processor",0) == 1 and logistics.returned_parts == 1,"Part delivered to core exactly once")
	check(logistics.can_dismantle(1),"Empty unreserved hub may be dismantled")
	var warehouse = Model.new(8)
	warehouse._add(Vector2i.RIGHT,0,"hub")
	warehouse.hub_stock[1] = [56,0,0,0,0,0,0]
	check(warehouse.queue_supply("processor",1),"Exact remaining capacity usable")
	check(not warehouse.queue_supply("resistor",1),"Pending cargo prevents storage overcommit")
	warehouse.damage(1)
	warehouse.tick = 1
	warehouse.step(false)
	check(warehouse.jobs[0].done == 0,"Unpowered delivery stalls")
	var invalid_warehouse = warehouse.snapshot()
	invalid_warehouse.hub_stock[1][0] = 57
	check(not restored.restore(invalid_warehouse),"Overcommitted warehouse save rejected")
	check(restored.restore(warehouse.snapshot()),"Damaged hub with pending shipment can restore")
	var v9 = route.snapshot()
	v9.version = 9
	v9.erase("hub_stock")
	v9.erase("delivered")
	check(restored.restore(v9) and restored.hub_stock.is_empty() and restored.delivered_total == 0,"v9 migration initializes regional logistics")
	# Reverse raw cargo and installation supply source reservation.
	var regional = Model.new(123)
	regional._add(Vector2i.RIGHT,0,"hub")
	regional._add(Vector2i(2,0),1,"processor")
	regional.hub_stock[1] = [4,3,1,2,0,0,0]
	var before_return: int = regional.stock[0]
	check(regional.queue_return(1),"Return all hub raw materials")
	check(regional.hub_committed(1) == 10 and regional.hub_stock[1][0] == 0,"In-transit return reserves refund space")
	check(regional.cancel_job(0) and regional.hub_stock[1][0] == 4,"Return cargo cancellation preserves stock")
	check(regional.queue_return(1),"Requeue raw return")
	for i in range(Model._delivery_duration(Vector2i.RIGHT)):
		regional.step(false)
	check(regional.returned_total == 10 and regional.hub_stock[1][0] == 0 and regional.stock[0] >= before_return+4,"Return delivers reserved raw cargo")
	regional.inventory["resistor"] = 1
	regional.hub_parts[1]["resistor"] = 1
	check(regional.nearest_part_source("resistor",Vector2i(3,0)) == 1,"Nearest stocked hub preferred")
	check(regional.nearest_part_source("resistor",Vector2i.ZERO) == 0,"Core preferred when nearest")
	check(regional.queue_install("resistor",2),"Installation reserves regional finished part")
	check(regional.jobs[0].source == 1 and regional.hub_parts[1]["resistor"] == 0 and regional.inventory["resistor"] == 1,"Regional part consumed once from chosen source")
	check(regional.jobs[0].total == Model._install_duration(Vector2i(3,0),Vector2i.RIGHT),"Local distance determines installation duration")
	check(regional.hub_parts_committed(1) == 1,"Reserved part retains refund capacity")
	check(restored.restore(regional.snapshot()),"Regional installation source persists")
	check(regional.cancel_job(0) and regional.hub_parts[1]["resistor"] == 1,"Cancelled installation returns to origin")
	regional.hub_parts[1]["resistor"] = Model.HUB_PART_CAPACITY
	regional.hub_stock[1] = [4,3,1,0,0,0,0]
	check(not regional.queue_fabrication("processor",1),"Finished warehouse capacity protects pending output")
	check(regional.queue_return_part("resistor",1),"Part return can free space after delivery")
	check(not regional.queue_fabrication("processor",1),"Undelivered return reserves refund capacity")
	var invalid_parts = regional.snapshot()
	invalid_parts.hub_parts[1]["resistor"] = Model.HUB_PART_CAPACITY
	check(not restored.restore(invalid_parts),"Overcommitted part warehouse rejected")
	var legacy_hub = Model.new(62)
	legacy_hub._add(Vector2i.RIGHT,0,"hub")
	legacy_hub.hub_stock[1] = [4,3,1,0,0,0,0]
	check(legacy_hub.queue_fabrication("processor",1),"Legacy pending fabrication fixture")
	var v10 = legacy_hub.snapshot()
	v10.version = 10
	for field in ["hub_parts","returned","returned_parts"]:
		v10.erase(field)
	v10.jobs[0].erase("source")
	check(restored.restore(v10) and restored.jobs[0].source == 0 and restored.hub_parts[1].is_empty(),"v10 preserves central output for pending regional fabrication")
	for i in range(Model.FABRICATE_TICKS):
		restored.step(false)
	check(restored.inventory.get("processor",0) == 1,"Migrated pending fabrication completes to original inventory")
	# Independent workers process at most one job per tick. A damaged
	# worker must not stop another region's orders.
	var parallel = Model.new(45)
	parallel._add(Vector2i.RIGHT,0,"hub")
	parallel._add(Vector2i.LEFT,0,"hub")
	for id in [1,2]:
		parallel.hub_stock[id] = [8,6,2,0,0,0,0]
	check(parallel.queue_fabrication("processor",1),"First regional job")
	check(parallel.queue_fabrication("processor",1),"Second job on same worker")
	check(parallel.queue_fabrication("processor",2),"Other regional job")
	parallel.step(false)
	check(parallel.jobs[0].done == 1 and parallel.jobs[1].done == 0 and parallel.jobs[2].done == 1,"Independent workers advance in parallel, same worker FIFO")
	check(parallel.active_workers() == 2,"Two worker lanes")
	var parallel_copy = Model.new(0)
	check(parallel_copy.restore(parallel.snapshot()),"Concurrent progress restore")
	for i in range(Model.FABRICATE_TICKS-1):
		parallel.step(false)
		parallel_copy.step(false)
		var ledger_parallel: Dictionary = parallel.power
		check(absf(ledger_parallel.generated+ledger_parallel.stored_before-ledger_parallel.used-ledger_parallel.lost-ledger_parallel.unused-ledger_parallel.stored_after)<0.00001,"Concurrent manufacturing energy conserved")
	check(parallel.snapshot() == parallel_copy.snapshot(),"Concurrent replay exact")
	check(parallel.jobs.size() == 1 and parallel.jobs[0].done == 0 and parallel.hub_parts[1]["processor"] == 1 and parallel.hub_parts[2]["processor"] == 1,"Both independent jobs finish at same tick")
	var stalled = Model.new(46)
	stalled._add(Vector2i.RIGHT,0,"hub")
	stalled._add(Vector2i.LEFT,0,"hub")
	for id in [1,2]:
		stalled.hub_stock[id] = [4,3,1,0,0,0,0]
		stalled.queue_fabrication("processor",id)
	stalled.damage(1)
	stalled.step(false)
	check(stalled.jobs[0].done == 0 and stalled.jobs[1].done == 1,"Failed hub cannot block independent worker")
	var malformed_parallel = stalled.snapshot()
	malformed_parallel.jobs[1].worker = 1
	malformed_parallel.jobs[1].source = 1
	malformed_parallel.jobs[1].pos = Vector2i.RIGHT
	check(not restored.restore(malformed_parallel),"Reject progressed second job in same lane")
	# Opt-in logistics uses real paid queue operations, with bounded targets.
	var auto = Model.new(49)
	auto._add(Vector2i.RIGHT,0,"hub")
	auto.nodes[1].energy = 2.0
	check(auto.set_hub_auto(1,"processor"),"Enable hub restocking")
	auto._auto_logistics()
	check(auto.jobs.size() == 1 and auto.jobs[0].mode == "supply" and auto.auto_orders == 1,"Empty automated hub requests supply")
	auto._auto_logistics()
	check(auto.jobs.size() == 1,"No duplicate automatic order while worker busy")
	check(auto.cancel_job(0),"Cancel automatic supply")
	auto.hub_stock[1] = [4,3,1,0,0,0,0]
	auto._auto_logistics()
	check(auto.jobs.size() == 1 and auto.jobs[0].mode == "fabricate" and auto.auto_orders == 2,"Automation prefers local manufacturing")
	check(auto.cancel_job(0),"Cancel automatic fabrication")
	auto.hub_parts[1]["processor"] = Model.AUTO_STOCK_TARGET
	auto._auto_logistics()
	check(auto.jobs.is_empty(),"Restock stops at target")
	auto.deposits[Vector2i.RIGHT] = [0,2]
	var central_copper: int = auto.stock[0]
	var hub_copper: int = auto.hub_stock[1][0]
	auto._mine(Vector2i.RIGHT,1)
	check(auto.stock[0] == central_copper and auto.hub_stock[1][0] == hub_copper+1 and auto.local_mined == 1,"Opted-in hub mines into local store")
	check(restored.restore(auto.snapshot()) and restored.hub_auto == auto.hub_auto and restored.local_mined == 1,"Automation and local mining persist")
	auto.set_hub_auto(1,"")
	auto._mine(Vector2i.RIGHT,1)
	check(auto.stock[0] == central_copper+1,"Disabled hub mining returns to central store")
	var v11 = regional.snapshot()
	v11.version = 11
	for field in ["hub_auto","auto_orders","local_mined"]:
		v11.erase(field)
	check(restored.restore(v11) and restored.hub_auto.is_empty() and restored.auto_orders == 0,"v11 preserves inventory with automation off")
	print("Parallel fabrication benchmark: two ",Model.FABRICATE_TICKS,"-unit jobs completed; second same-worker job waiting")
	# Independent generation cannot be confused with stored-energy release.
	var microgrid = Model.new(76)
	microgrid._add(Vector2i.RIGHT,0,"processor")
	microgrid._add(Vector2i(2,0),1,"generator")
	microgrid._add(Vector2i(3,0),2,"processor")
	microgrid.damage(1)
	var generated_sum: float = 0.0
	var child_work: int = 0
	for i in range(Model.GENERATOR_PERIOD):
		microgrid.tick = i+1
		microgrid._power_tick(false,false)
		generated_sum += microgrid.power.generated-Model.CORE_POWER
		var ledger_micro: Dictionary = microgrid.power
		check(absf(ledger_micro.generated+ledger_micro.stored_before-ledger_micro.used-ledger_micro.lost-ledger_micro.unused-ledger_micro.stored_after)<0.00001,"Regional generation ledger")
		child_work = microgrid.nodes[3].work
	check(is_equal_approx(generated_sum,Model.GENERATOR_POWER*Model.GENERATOR_ON),"Independent generator follows finite duty cycle")
	check(child_work > 0,"Independent generator powers isolated downstream work")
	microgrid.damage(2)
	microgrid._power_tick(false,false)
	check(is_equal_approx(microgrid.power.generated,Model.CORE_POWER) and microgrid.nodes[3].energy == 0.0,"Failed generator cannot produce energy")
	# Charge through a real powered link, then bridge a parent failure.
	var reserve_grid = Model.new(88)
	reserve_grid._add(Vector2i.RIGHT,0,"processor")
	reserve_grid._add(Vector2i(2,0),1,"battery")
	reserve_grid._add(Vector2i(3,0),2,"processor")
	for i in range(30):
		reserve_grid.tick = i+1
		reserve_grid._power_tick(false,false)
		var ledger_battery: Dictionary = reserve_grid.power
		check(absf(ledger_battery.generated+ledger_battery.stored_before-ledger_battery.used-ledger_battery.lost-ledger_battery.unused-ledger_battery.stored_after)<0.00001,"Battery charge ledger")
	check(reserve_grid.nodes[2].charge > 8.0 and reserve_grid.nodes[2].charge <= Model.BATTERY_CAPACITY+0.000001,"Advanced battery charges within capacity")
	var battery_saved = Model.new(0)
	check(battery_saved.restore(reserve_grid.snapshot()),"Charged battery restores")
	reserve_grid.damage(1)
	var charge_before: float = reserve_grid.nodes[2].charge
	reserve_grid.tick += 1
	reserve_grid._power_tick(false,false)
	check(reserve_grid.nodes[2].charge < charge_before and reserve_grid.nodes[3].energy > 0.0,"Battery bridges upstream power failure")
	check(is_equal_approx(reserve_grid.power.generated,Model.CORE_POWER),"Battery discharge is not generation")
	var outage_ledger: Dictionary = reserve_grid.power
	check(absf(outage_ledger.generated+outage_ledger.stored_before-outage_ledger.used-outage_ledger.lost-outage_ledger.unused-outage_ledger.stored_after)<0.00001,"Battery discharge ledger")
	for i in range(20):
		reserve_grid.tick += 1
		reserve_grid._power_tick(false,false)
	check(is_zero_approx(reserve_grid.nodes[2].charge) and reserve_grid.nodes[3].energy == 0.0,"Depleted battery cannot create energy")
	var invalid_charge = battery_saved.snapshot()
	invalid_charge.nodes[2].charge = Model.BATTERY_CAPACITY+1.0
	check(not restored.restore(invalid_charge),"Reject overcharged battery save")
	var regulated = Model.new(81)
	regulated._add(Vector2i.RIGHT,0,"regulator")
	regulated._add(Vector2i(2,0),1,"processor")
	regulated._add(Vector2i(1,1),1,"processor")
	regulated.tick = 1
	regulated._power_tick(false,false)
	check(is_equal_approx(regulated.nodes[2].energy,Model.REGULATOR_LIMIT*Model.REGULATOR_EFFICIENCY) and is_equal_approx(regulated.nodes[3].energy,regulated.nodes[2].energy),"Regulator caps each downstream supply equally")
	check(regulated.power.unused > 0.0,"Unsent energy accounted as unused")
	var regulator_ledger: Dictionary = regulated.power
	check(absf(regulator_ledger.generated+regulator_ledger.stored_before-regulator_ledger.used-regulator_ledger.lost-regulator_ledger.unused-regulator_ledger.stored_after)<0.00001,"Regulated distribution ledger")
	var v12 = auto.snapshot()
	v12.version = 12
	check(restored.restore(v12) and restored.snapshot().version == Model.VERSION and restored.hub_auto == auto.hub_auto,"v12 preserves automation state")
	print("Regional power benchmark: independent generator cycle=",generated_sum," battery charged=",charge_before," regulated per-link=",regulated.nodes[2].energy)
	# A full observed outage window triggers paid frontier generation.
	var planner = Model.new(84)
	planner._add(Vector2i.RIGHT,0,"processor")
	planner._add(Vector2i(2,0),1,"processor")
	planner.damage(1)
	planner.stock = [60,60,60,60,60,60,60]
	planner.bits = 150
	check(planner.set_power_region(2,true),"Enable regional power planning")
	for i in range(Model.POWER_WINDOW-1):
		planner.tick += 1
		planner._power_tick(false,false)
		planner._plan_power()
	check(planner.power_builds == 0,"Power planning waits for observation window")
	var planned_copy = Model.new(0)
	check(planned_copy.restore(planner.snapshot()),"Partial planning window persists")
	for sim in [planner,planned_copy]:
		sim.tick += 1
		sim._power_tick(false,false)
	var copper_before: int = planner.stock[0]
	var bits_before: int = planner.bits
	planner._plan_power()
	planned_copy._plan_power()
	check(planner.snapshot() == planned_copy.snapshot(),"Planning deterministic after restore")
	check(planner.power_builds == 1 and planner.nodes[3].kind == "generator" and planner.nodes[3].parent == 2,"Observed low supply builds regional generator")
	check(planner.stock[0] == copper_before-Model.COST["generator"][1] and planner.bits == bits_before-Model.COST["generator"][0],"Regional plan pays real construction cost")
	for i in range(Model.POWER_WINDOW):
		planner.tick += 1
		planner._power_tick(false,false)
		planner._plan_power()
	check(planner.power_builds == 1,"Existing power child prevents repeated construction")
	var invalid_plan = planner.snapshot()
	invalid_plan.power_regions[2].samples = Model.POWER_WINDOW
	check(not restored.restore(invalid_plan),"Reject invalid planning window")
	# Cyclic independent generator can now charge its downstream battery.
	var cyclic = Model.new(82)
	cyclic._add(Vector2i.RIGHT,0,"processor")
	cyclic._add(Vector2i(2,0),1,"generator")
	cyclic._add(Vector2i(3,0),2,"battery")
	cyclic._add(Vector2i(4,0),3,"processor")
	cyclic.damage(1)
	var max_charge: float = 0.0
	var backup_ticks: int = 0
	for i in range(60):
		cyclic.tick += 1
		cyclic._power_tick(false,false)
		max_charge = maxf(max_charge,cyclic.nodes[3].charge)
		if cyclic.generator_output(cyclic.nodes[2].pos) == 0.0 and cyclic.nodes[4].energy > 0.0:
			backup_ticks += 1
		var ledger_cycle: Dictionary = cyclic.power
		check(absf(ledger_cycle.generated+ledger_cycle.stored_before-ledger_cycle.used-ledger_cycle.lost-ledger_cycle.unused-ledger_cycle.stored_after)<0.00001,"Cyclic microgrid conservation")
	check(max_charge > 0.0 and backup_ticks > 0,"Independent generator charges battery and supports some off-cycle work")
	var choices = Model.new(19)
	check(choices._power_plan_choice({"low":10,"high":20,"hot":0,"sum":120.0}) == "battery","Variable supply selects storage")
	check(choices._power_plan_choice({"low":0,"high":30,"hot":10,"sum":300.0}) == "regulator","Hot abundant supply selects regulation")
	check(choices._power_plan_choice({"low":0,"high":0,"hot":0,"sum":90.0}).is_empty(),"Stable moderate supply avoids construction")
	var v13 = auto.snapshot()
	v13.version = 13
	v13.erase("power_regions")
	v13.erase("power_builds")
	check(restored.restore(v13) and restored.power_regions.is_empty() and restored.power_builds == 0,"v13 migrates with planning off")
	print("Regional planning benchmark: built=",planner.power_builds," cyclic max_charge=",max_charge," backup_ticks=",backup_ticks)
	# Fictional phenotypes are inherited, bounded, and only modify recovery
	# workload, not real code or transmission rates.
	var variants = Model.new(27)
	for i in range(1,25):
		var x: int = i%5
		var y: int = floori(float(i)/5)
		variants._add(Vector2i(x,y),i-1 if x>0 else i-5,"processor")
	variants.mutation_enabled = true
	variants.inject_infection(0,1)
	for i in range(120):
		variants.step(false,false)
	check(variants.mutation_total > 0 and variants.mutation_total <= variants.outbreak.cases,"Fictional transmission produces bounded inherited variation")
	var variant_copy = Model.new(0)
	check(variant_copy.restore(variants.snapshot()),"Variant state persists")
	for i in range(20):
		variants.step(false,false)
		variant_copy.step(false,false)
	check(variants.snapshot() == variant_copy.snapshot(),"Variant evolution deterministic after restore")
	var invalid_variant = variants.snapshot()
	invalid_variant.nodes[0].phenotype = 99
	check(not restored.restore(invalid_variant),"Reject invalid phenotype")
	# Controlled recovery workloads and explicit energy ledger.
	var heavy = Model.new(52)
	check(heavy._infect(0,1,2),"Heavy fictional workload fixture")
	heavy.nodes[0].isolated = true
	for i in range(9):
		heavy.tick += 1
		heavy._power_tick(false,false)
	check(heavy.nodes[0].infection == 1 and heavy.nodes[0].treatment == 9,"Heavy phenotype takes more treatment work")
	heavy.tick += 1
	heavy._power_tick(false,false)
	check(heavy.nodes[0].infection == 0 and heavy.nodes[0].care_memory[0] == 10.0,"Actual recovery duration retained")
	# Learn from a first ordinary episode; compare second episode using
	# identical saved state, one arm standard and one adaptive.
	var care = Model.new(61)
	care.inject_infection(0,1)
	for i in range(30):
		care.step(false)
	check(care.infected_count() == 0 and care.nodes[0].care_memory[0] == 8.0,"First ordinary episode trains recovery estimate")
	var standard_care = Model.new(0)
	check(standard_care.restore(care.snapshot()),"Care comparison starts from same state")
	care.adaptive_care = true
	for sim in [care,standard_care]:
		sim.inject_infection(0,1)
	for i in range(30):
		care.step(false)
		standard_care.step(false)
		var ledger_care: Dictionary = care.power
		check(absf(ledger_care.generated+ledger_care.stored_before-ledger_care.used-ledger_care.lost-ledger_care.unused-ledger_care.stored_after)<0.00001,"Intensive recovery energy conserved")
	check(care.infected_count() == 0 and standard_care.infected_count() == 0 and care.intensive_total == 4,"Adaptive care pays four extra treatment units")
	check(care.outbreak.last_duration < standard_care.outbreak.last_duration and care.nodes[0].care_memory[0] < standard_care.nodes[0].care_memory[0],"Adaptive recovery reduces quarantine in powered core fixture")
	check(restored.restore(care.snapshot()) and restored.snapshot() == care.snapshot(),"Care policy and experience persist")
	var v14 = care.snapshot()
	v14.version = 14
	for field in ["mutation_enabled","adaptive_care","mutations","intensive"]:
		v14.erase(field)
	for n in v14.nodes:
		for field in ["phenotype","care_ticks","care_memory"]:
			n.erase(field)
	check(restored.restore(v14) and not restored.adaptive_care and not restored.mutation_enabled and restored.nodes[0].immunity == care.nodes[0].immunity,"v14 migration preserves existing immunity with new modes off")
	print("Fictional evolution benchmark: mutations=",variants.mutation_total," cases=",variants.outbreak.cases," adaptive_duration=",care.outbreak.last_duration," standard_duration=",standard_care.outbreak.last_duration," intensive=",care.intensive_total)
	# Peer priors use paid, compatible, directly linked teaching, not
	# fabricated recipient observations or same-tick policy cascades.
	var mentor_sim = Model.new(913)
	mentor_sim._add(Vector2i.RIGHT,0,"processor")
	mentor_sim._add(Vector2i(2,0),1,"processor")
	mentor_sim._add(Vector2i(3,0),2,"processor")
	mentor_sim.nodes[1].trials[3] = Model.SHARE_MIN_TRIALS
	mentor_sim.nodes[1].policy[3] = 2.0
	mentor_sim.tick = 14
	var isolated_learning = Model.new(0)
	check(isolated_learning.restore(mentor_sim.snapshot()),"Matched peer teaching fixture")
	mentor_sim.sharing_enabled = true
	mentor_sim._power_tick(false,false)
	isolated_learning._power_tick(false,false)
	check(mentor_sim.peer_sent == 1 and mentor_sim.peer_learned == 1,"Paid lesson delivered to compatible direct neighbor")
	check(is_equal_approx(mentor_sim.nodes[2].policy[3],0.5) and mentor_sim.nodes[2].trials[3] == 0,"Discounted prior without invented local observation")
	check(mentor_sim.nodes[3].peer_mask == 0,"Unobserved lesson does not cascade")
	check(is_equal_approx(mentor_sim.power.used-isolated_learning.power.used,Model.SHARE_ENERGY),"Lesson pays actual simulated energy")
	var teaching_ledger: Dictionary = mentor_sim.power
	check(absf(teaching_ledger.generated+teaching_ledger.stored_before-teaching_ledger.used-teaching_ledger.lost-teaching_ledger.unused-teaching_ledger.stored_after)<0.00001,"Teaching energy conservation")
	check(restored.restore(mentor_sim.snapshot()) and restored.snapshot() == mentor_sim.snapshot(),"Peer prior and counters persist")
	mentor_sim.tick += Model.SHARE_INTERVAL
	mentor_sim._power_tick(false,false)
	check(mentor_sim.peer_sent == 1,"Same recipient slot not taught repeatedly")
	var bad_peer = mentor_sim.snapshot()
	bad_peer.nodes[2].peer_mask = 64
	check(not restored.restore(bad_peer),"Reject invalid peer mask")
	var v15 = mentor_sim.snapshot()
	v15.version = 15
	for field in ["sharing_enabled","peer_sent","peer_learned"]:
		v15.erase(field)
	for n in v15.nodes:
		n.erase("peer_mask")
	check(restored.restore(v15) and not restored.sharing_enabled and restored.peer_sent == 0,"v15 migration leaves sharing disabled")
	# Matched regional experiments are observational, not assertions
	# that an optional policy must always outperform the control.
	for study_seed in [11,29,71]:
		var cohort = Model.new(study_seed)
		for i in range(1,36):
			var x: int = i%6
			var y: int = floori(float(i)/6)
			cohort._add(Vector2i(x,y),i-1 if x>0 else i-6,"collector" if i%5 == 0 else "processor")
		var independent = Model.new(0)
		check(independent.restore(cohort.snapshot()),"Matched regional learning seed")
		cohort.sharing_enabled = true
		var peer_energy: float = 0.0
		var independent_energy: float = 0.0
		for i in range(180):
			cohort.step(false)
			independent.step(false)
			peer_energy += cohort.power.used
			independent_energy += independent.power.used
		check(cohort.peer_learned <= cohort.peer_sent and independent.peer_sent == 0,"Regional learning counters valid")
		check(cohort.work_total > 0 and independent.work_total > 0,"Both regional arms perform useful work")
		print("Regional learning seed ",study_seed,": shared work=",cohort.work_total," energy=",peer_energy," lessons=",cohort.peer_learned," control work=",independent.work_total," energy=",independent_energy)
		# Three concurrent fictional strains in the same fixed topology;
		# compare adaptive and standard care from an identical snapshot.
		var mixed = Model.new(study_seed)
		for i in range(1,36):
			var x: int = i%6
			var y: int = floori(float(i)/6)
			mixed._add(Vector2i(x,y),i-1 if x>0 else i-6,"collector" if i%5 == 0 else "processor")
		var mixed_control = Model.new(0)
		check(mixed_control.restore(mixed.snapshot()),"Matched mixed-strain experiment")
		for sim in [mixed,mixed_control]:
			sim.sharing_enabled = false
			sim.mutation_enabled = true
			for pair in [[1,1],[13,2],[25,3]]:
				check(sim.inject_infection(pair[0],pair[1]),"Mixed-strain fixture injection")
		mixed.adaptive_care = true
		for i in range(160):
			mixed.step(false)
			mixed_control.step(false)
			var mixed_ledger: Dictionary = mixed.power
			check(absf(mixed_ledger.generated+mixed_ledger.stored_before-mixed_ledger.used-mixed_ledger.lost-mixed_ledger.unused-mixed_ledger.stored_after)<0.00001,"Regional mixed-strain energy conservation")
		check(restored.restore(mixed.snapshot()),"Mixed-strain final state validates")
		print("Mixed regional seed ",study_seed,": adaptive active=",mixed.infected_count()," peak=",mixed.outbreak.peak," recovered=",mixed.outbreak.recovered," intensive=",mixed.intensive_total," control active=",mixed_control.infected_count()," peak=",mixed_control.outbreak.peak," recovered=",mixed_control.outbreak.recovered)
	# Copper survey accesses only finite deterministic deposits.
	var survey = Model.new(31)
	survey._add(Vector2i.RIGHT,0,"extractor")
	var distant: Vector2i = Vector2i(4,0)
	for distance in range(3,Model.SURVEY_RADIUS+1):
		for dx in range(-distance,distance+1):
			var dy: int = distance-absi(dx)
			for sign_y in [-1,1] if dy > 0 else [1]:
				survey.deposits[Vector2i.RIGHT+Vector2i(dx,dy*sign_y)] = [0,0]
	survey.deposits[distant] = [0,2]
	var survey_before: int = survey.stock[0]
	check(survey._survey_copper(survey.nodes[1]) and survey._survey_copper(survey.nodes[1]),"Extended survey collects finite copper")
	check(not survey._survey_copper(survey.nodes[1]) and survey.stock[0] == survey_before+2,"Survey cannot invent copper after depletion")
	# Scarcity recovery spends no fabricated material; preserve active
	# loads and reserved infrastructure. Old saves start without debt.
	var scarce = Model.new(66)
	scarce._add(Vector2i.RIGHT,0,"processor")
	scarce._add(Vector2i(2,0),1,"processor")
	scarce._add(Vector2i.DOWN,0,"processor")
	scarce.nodes[1].energy = 0.0
	scarce.nodes[2].energy = 0.0
	scarce.nodes[3].energy = 2.0
	scarce.tick = 600
	scarce.stock[0] = 0
	scarce.copper_drought = Model.SCARCITY_WAIT
	check(scarce._reclaim_dormant_leaf(),"Old dormant leaf can be reclaimed")
	check(scarce.nodes[2].retired and not scarce.nodes[1].retired and not scarce.nodes[3].retired and scarce.stock[0] == 2,"Reclaim respects live load and returns existing recipe fraction")
	check(scarce.reclaimed_leaves == 1,"Reclaim counter")
	check(restored.restore(scarce.snapshot()) and restored.snapshot() == scarce.snapshot(),"Scarcity state persists")
	var old_v16 = scarce.snapshot()
	old_v16.version = 16
	for field in ["copper_drought","emergency_surveys","reclaimed_leaves"]:
		old_v16.erase(field)
	check(restored.restore(old_v16) and restored.copper_drought == 0 and restored.reclaimed_leaves == 0,"v16 scarcity migration")
	var bad_scarce = scarce.snapshot()
	bad_scarce.copper_drought = -1
	check(not restored.restore(bad_scarce),"Reject invalid drought")
	var empty_mine = Model.new(2)
	empty_mine.deposits[Vector2i.ZERO] = [0,0]
	empty_mine.deep_deposits[Vector2i.ZERO] = [3,0]
	check(not empty_mine._mine(Vector2i.ZERO),"Exhausted mine returns no work")
	empty_mine.tick = 3
	empty_mine._power_tick(false,false)
	var charged_mine = Model.new(2)
	charged_mine.deposits[Vector2i.ZERO] = [0,1]
	charged_mine.tick = 3
	charged_mine._power_tick(false,false)
	check(is_equal_approx(charged_mine.power.used-empty_mine.power.used,0.25),"Exhausted site no longer wastes mining energy")
	# Bounded treasury, genuine work, and paid service.
	var economy = Model.new(88)
	economy.bits = economy.treasury_target()-1
	economy.nodes[0].tasks = [1,1]
	var before_work: int = economy.work_total
	check(economy._complete_tasks(economy.nodes[0],2) == 2 and economy.work_total == before_work+2,"Work still completes at treasury target")
	check(economy.bits == economy.treasury_target() and economy.withheld_bits == 1,"Issue only available treasury headroom")
	economy.bits = 3105760
	economy.nodes[0].tasks = [1,0]
	economy._complete_tasks(economy.nodes[0],1)
	check(economy.bits == 3105760 and economy.withheld_bits == 2,"Legacy high balances never confiscated or inflated")
	economy.bits = economy.treasury_target()-2
	economy.nodes[0].tasks = [1,0]
	economy._complete_tasks(economy.nodes[0],1)
	check(economy.bits == economy.treasury_target()-1,"Spending reopens reward headroom")
	economy._add(Vector2i.RIGHT,0,"processor")
	economy._add(Vector2i(2,0),1,"processor")
	economy.damage(1)
	economy.tick = 1
	economy._queue_tasks(economy.nodes[2],0)
	check(economy.nodes[2].tasks[1] == 0,"Failed upstream link creates no recurring signal job")
	economy.nodes[2].health = 90.0
	economy.tick = 28
	var before_service_bits: int = economy.bits
	check(is_zero_approx(economy._service(economy.nodes[2],0.1)),"Service requires available energy")
	check(is_equal_approx(economy._service(economy.nodes[2],1.0),Model.SERVICE_ENERGY),"Preventive service pays energy")
	check(economy.nodes[2].health == 90.5 and economy.bits == before_service_bits-Model.SERVICE_BITS and economy.service_total == 1,"Actual minor wear restored for Bits")
	economy.bits = Model.REPAIR_BITS
	check(is_zero_approx(economy._service(economy.nodes[2],1.0)) and economy.bits == Model.REPAIR_BITS,"Service preserves emergency reserve")
	check(restored.restore(economy.snapshot()) and restored.snapshot() == economy.snapshot(),"Economy counters persist")
	var legacy_economy = economy.snapshot()
	legacy_economy.version = 17
	legacy_economy.bits = 3105760
	legacy_economy.erase("withheld_bits")
	legacy_economy.erase("service_total")
	check(restored.restore(legacy_economy) and restored.bits == 3105760 and restored.withheld_bits == 0,"v17 migration retains legacy balance")
	var bad_economy = economy.snapshot()
	bad_economy.withheld_bits = bad_economy.work+1
	check(not restored.restore(bad_economy),"Reject impossible withheld work count")
	var pressure = Model.new(23)
	pressure.growth_mode = 1
	pressure.tick = 1
	pressure.stock[0] = 5
	pressure._finish_step(true)
	check(pressure.copper_drought == 1,"Low stock accumulates pressure even above reserve")
	pressure.tick = 2
	pressure.stock[0] = 9
	pressure.copper_drought = 20
	pressure._finish_step(true)
	check(pressure.copper_drought == 19,"Brief recovery reduces rather than erases pressure")
	# Actual diagnostic completion maps one finite surface deposit.
	var mapping = Model.new(123)
	mapping.tick = Model.DIAGNOSTIC_SCAN_INTERVAL
	mapping.power_prospect = true
	mapping.nodes[0].tasks = [1,0]
	var before_map: Array = mapping.stock.duplicate()
	check(mapping._complete_tasks(mapping.nodes[0],1) == 1 and mapping.diagnostic_surveys == 1,"Completed diagnostic maps a site")
	check(mapping.deposits.size() == 1 and mapping.stock == before_map,"Mapping reveals a finite deposit without granting material")
	check(mapping._complete_tasks(mapping.nodes[0],1) == 0 and mapping.diagnostic_surveys == 1,"No mapping without work")
	# Controlled frontier choices use actual outgoing power, not input
	# energy alone. Force a known copper deposit without RNG dependence.
	var frontier = Model.new(44)
	frontier.growth_mode = 1
	frontier.stock = [8,40,40,40,40,40,40]
	frontier.bits = 150
	frontier.growth_outgoing.resize(1)
	frontier.growth_outgoing[0] = 5.0
	frontier.nodes[0].energy = 18.0
	frontier.deposits[Vector2i.RIGHT] = [0,3]
	var proposal: Dictionary = frontier._growth_candidate(frontier.nodes[0],Vector2i.RIGHT)
	check(not proposal.is_empty() and proposal.kind == "extractor" and proposal.reason == "copper shortage","Known copper and shortage prioritize extraction")
	frontier._add(Vector2i.LEFT,0,"processor")
	frontier.growth_outgoing[0] = 0.2
	check(frontier._growth_candidate(frontier.nodes[0],Vector2i.RIGHT).is_empty(),"Reject new load on already starved branch")
	frontier.growth_outgoing.resize(2)
	frontier.growth_outgoing[1] = 0.2
	frontier.nodes[1].energy = 1.0
	var independent_proposal: Dictionary = frontier._growth_candidate(frontier.nodes[1],Vector2i(-2,0))
	check(not independent_proposal.is_empty() and independent_proposal.kind == "generator","Low-powered unbranched frontier considers independent generation")
	frontier.stock[0] = Model.REPAIR_COPPER
	check(frontier._growth_candidate(frontier.nodes[1],Vector2i(-2,0)).is_empty(),"Planning cannot spend emergency reserve")
	check(restored.restore(mapping.snapshot()) and restored.snapshot() == mapping.snapshot(),"Mapped discovery counters persist")
	var v18 = mapping.snapshot()
	v18.version = 18
	v18.erase("diagnostic_surveys")
	v18.erase("growth_decision")
	check(restored.restore(v18) and restored.diagnostic_surveys == 0 and restored.deposits == mapping.deposits,"v18 migration preserves existing deposits")
	# Addressed checks acknowledge actual powered, live, non-quarantined
	# neighbors after the full power pass; no synthetic success on a cut.
	var comms = Model.new(551)
	comms._add(Vector2i.RIGHT,0,"processor")
	comms.tick = 1
	comms._power_tick(false,false)
	check(comms.signals_ok > 0 and comms.signals_failed == 0,"Powered linked components acknowledge addressed checks")
	check(comms.nodes[0].signal_last_target == 1 and comms.signal_recent(0,1),"Actual acknowledgement identifies recipient")
	var comms_copy = Model.new(0)
	check(comms_copy.restore(comms.snapshot()) and comms_copy.signals_ok == comms.signals_ok,"Communication counters reconstructed from saved node records")
	comms.inject_infection(1,1)
	comms.nodes[1].isolated = true
	var failed_before: int = comms.signals_failed
	comms.tick += 1
	comms._power_tick(false,false)
	check(comms.signals_failed > failed_before,"Quarantined recipient cannot acknowledge")
	comms.damage(1)
	check(comms._signal_target(comms.nodes[0]) == -1,"No new signal demand on failed neighbor")
	var comms_bad = comms.snapshot()
	comms_bad.nodes[0].signal_ok = comms_bad.nodes[0].completed[1]+1
	check(not restored.restore(comms_bad),"Reject impossible communication history")
	var v19 = comms.snapshot()
	v19.version = 19
	for n in v19.nodes:
		for field in ["signal_ok","signal_failed","signal_last_target","signal_last_tick"]:
			n.erase(field)
	check(restored.restore(v19) and restored.signals_ok == 0 and restored.work_total == comms.work_total,"v19 migration does not fabricate historical acknowledgements")
	var comms_sync = Model.new(811)
	comms_sync._add(Vector2i.RIGHT,0,"processor")
	comms_sync._add(Vector2i(2,0),1,"collector")
	var comms_sliced = Model.new(0)
	check(comms_sliced.restore(comms_sync.snapshot()),"Communication slice fixture")
	for i in range(60):
		comms_sync.step(false)
		comms_sliced.begin_step(false)
		while not comms_sliced.advance_step(1):
			pass
	check(comms_sliced.snapshot() == comms_sync.snapshot() and comms_sliced.signals_ok == comms_sync.signals_ok,"Addressed signal delivery preserves exact sliced replay")
	print("Signal benchmark: acknowledged=",comms_sync.signals_ok," failed=",comms_sync.signals_failed)
	# Order preview and mutation agree; preview never reserves resources.
	var workshop = Model.new(12)
	var workshop_before: Dictionary = workshop.snapshot()
	check(workshop.fabrication_blocker("processor").is_empty(),"Available recipe preview")
	check(not workshop.fabrication_blocker("battery").is_empty(),"Missing advanced ingredients explained")
	check(workshop.snapshot() == workshop_before,"Fabrication preview is read-only")
	check(workshop.queue_fabrication("processor"),"Available preview queues")
	check(workshop.cancel_job(0),"Unstarted crafting refunds")
	workshop.inventory["processor"] = 1
	var explicit_site: Vector2i = Vector2i.UP
	var plan: Dictionary = workshop.installation_preview("processor",0,false,explicit_site)
	check(plan.reason.is_empty() and plan.pos == explicit_site and plan.source == 0,"Explicit installation preview identifies source and site")
	check(not workshop.installation_preview("processor",0,false,Vector2i(4,4)).reason.is_empty(),"Remote socket rejected")
	check(workshop.queue_install("processor",0,false,explicit_site) and workshop.jobs[0].pos == explicit_site,"Installation commits chosen socket")
	check(not workshop.installation_preview("processor",0,false,explicit_site).reason.is_empty(),"Reserved socket cannot be double booked")
	check(workshop.cancel_job(0) and workshop.inventory["processor"] == 1,"Unstarted installation returns part")
	# Batch fabrication is atomic: exact materials, queue and hub capacity.
	var batches = Model.new(456)
	var batch_before: Dictionary = batches.snapshot()
	check(not batches.queue_fabrication("processor",0,9) and batches.snapshot() == batch_before,"Oversized batch cannot partially reserve")
	check(batches.fabrication_blocker("processor",0,3).is_empty(),"Three part preview")
	check(batches.queue_fabrication("processor",0,3) and batches.jobs.size() == 3 and batches.stock[0] == batch_before.stock[0]-12,"Batch reserves full recipe once per part")
	check(batches.cancel_job(1) and batches.stock[0] == batch_before.stock[0]-8,"Cancel one batch order independently")
	var batch_short: Dictionary = batches.snapshot()
	check(not batches.queue_fabrication("battery",0,2) and batches.snapshot() == batch_short,"Unaffordable batch is atomic")
	# Wider long-scarcity survey remains finite and charges actual energy.
	var long_survey = Model.new(331)
	long_survey.tick = 1200
	long_survey.copper_drought = Model.LONG_SCARCITY
	long_survey.stock[0] = 0
	long_survey.nodes[0].energy = 18.0
	for distance in range(0,Model.LONG_SURVEY_RADIUS+1):
		for dx in range(-distance,distance+1):
			var dy: int = distance-absi(dx)
			for sign_y in [-1,1] if dy > 0 else [1]:
				long_survey.deposits[Vector2i(dx,dy*sign_y)] = [0,0]
	var outer: Vector2i = Vector2i(8,0)
	long_survey.deposits[outer] = [0,1]
	check(not long_survey._survey_copper(long_survey.nodes[0]),"Ordinary survey cannot reach distant vein")
	check(long_survey._emergency_candidates().has(0),"Sustained shortage selects powered frontier")
	long_survey._power_tick(false,false,true)
	check(long_survey.emergency_surveys == 1 and long_survey.deposits[outer][1] == 0 and long_survey.stock[0] == 1,"Paid extended survey reaches finite distant copper")
	var long_ledger: Dictionary = long_survey.power
	check(absf(long_ledger.generated+long_ledger.stored_before-long_ledger.used-long_ledger.lost-long_ledger.unused-long_ledger.stored_after)<0.00001,"Extended survey conserves energy")
	long_survey.tick += 30
	long_survey._power_tick(false,false,true)
	check(long_survey.emergency_surveys == 1,"Depleted distant vein cannot be collected twice")
	# Actual deployment observations influence only a bounded score.
	var experience_model = Model.new(521)
	experience_model.growth_learning_enabled = true
	for i in range(1,9):
		experience_model._add(Vector2i(i,0),i-1,"processor" if i <= 4 else "resistor")
		experience_model._start_growth_trial(i)
		experience_model.nodes[i].energy = 2.0 if i <= 4 else 0.0
	check(experience_model.growth_prior("processor") == 0.0,"No preference before observations")
	for i in range(Model.GROWTH_TRIAL_SAMPLES-1):
		experience_model._observe_growth_trials()
	check(experience_model.growth_trials.size() == 8 and experience_model.growth_experience.is_empty(),"Incomplete observations do not count")
	var experience_copy = Model.new(0)
	check(experience_copy.restore(experience_model.snapshot()),"In-progress deployment observations restore")
	experience_model._observe_growth_trials()
	experience_copy._observe_growth_trials()
	check(experience_copy.snapshot() == experience_model.snapshot(),"Deployment learning resumes deterministically")
	check(is_equal_approx(experience_model.growth_prior("processor"),Model.GROWTH_LEARN_WEIGHT) and is_equal_approx(experience_model.growth_prior("resistor"),-Model.GROWTH_LEARN_WEIGHT),"Measured powered reliability yields bounded preference")
	var wrong_growth = experience_model.snapshot()
	wrong_growth.growth_experience.processor.sum = 5.0
	check(not restored.restore(wrong_growth),"Reject impossible deployment score")
	var old_v20 = experience_model.snapshot()
	old_v20.version = 20
	old_v20.erase("growth_trials")
	old_v20.erase("growth_experience")
	check(restored.restore(old_v20) and restored.growth_experience.is_empty() and restored.growth_trials.is_empty(),"v20 migration starts with no fabricated observations")
	# Reused signal target must preserve the actual target and queued work.
	var cached_signal = Model.new(87)
	cached_signal._add(Vector2i.RIGHT,0,"processor")
	cached_signal.tick = 1
	cached_signal.power_phase = 2
	var cached_target: int = cached_signal._queue_tasks(cached_signal.nodes[0],1)
	check(cached_target == 1 and cached_signal._complete_tasks(cached_signal.nodes[0],2,cached_target) == 1 and cached_signal.signal_pending[0] == Vector2i(0,1),"Reuse exact current addressed target")
	# A powered but inactive design is not rewarded as useful output.
	var activity = Model.new(651)
	check(not activity._deployment_active("processor",0,false,0.0,0.0,0.0,0.0,false,false,0.0,0.0),"Idle processor has no activity")
	check(activity._deployment_active("processor",1,false,0.0,0.0,0.0,0.0,false,false,0.0,0.0),"Completed computation counts")
	check(not activity._deployment_active("extractor",0,false,0.0,0.0,0.0,0.0,false,false,0.0,0.0),"Empty extraction not productive")
	check(activity._deployment_active("extractor",0,true,0.0,0.0,0.0,0.0,false,false,0.0,0.0),"Actual ore collected")
	check(not activity._deployment_active("generator",0,false,6.0,0.0,0.0,0.0,false,false,0.0,0.0),"Unused generation not counted as delivered")
	check(activity._deployment_active("generator",0,false,6.0,3.0,0.0,0.0,false,false,0.0,0.0),"Actual delivered generation")
	check(activity._deployment_active("battery",0,false,0.0,1.0,5.0,4.0,false,false,0.0,0.0),"Actual storage discharge into link")
	activity._add(Vector2i.RIGHT,0,"processor")
	activity._start_growth_trial(1)
	for i in range(60):
		activity.step(false)
	check(activity.growth_experience.has("processor") and activity.growth_experience.processor.activity_count == 1 and activity.growth_experience.processor.activity_sum > 0.0,"Real power ticks accumulate measured activity")
	var activity_copy = Model.new(0)
	check(activity_copy.restore(activity.snapshot()) and activity_copy.snapshot() == activity.snapshot(),"Activity evidence persists")
	var bad_activity = activity.snapshot()
	bad_activity.growth_experience.processor.activity_sum = 2.0
	check(not restored.restore(bad_activity),"Reject impossible activity ratio")
	var old_v21 = activity.snapshot()
	old_v21.version = 21
	old_v21.erase("growth_learning_enabled")
	for record in old_v21.growth_experience.values():
		record.erase("activity_count")
		record.erase("activity_sum")
	check(restored.restore(old_v21) and restored.growth_experience.processor.activity_count == 0 and restored.growth_experience.processor.count == 1,"v21 preserves reliability without inventing activity")
	for i in range(2,5):
		activity._add(Vector2i(i,0),i-1,"processor")
	activity.growth_learning_enabled = true
	activity.growth_experience["processor"] = {"count":4,"sum":4.0,"activity_count":4,"activity_sum":0.0}
	check(activity.growth_prior("processor") < 0.0,"Reliable but inactive design receives negative preference")
	activity.growth_learning_enabled = false
	check(activity.growth_prior("processor") == 0.0,"Control mode suppresses preference but retains observations")
	check(restored.restore(activity.snapshot()) and not restored.growth_learning_enabled,"Control choice persists")
	# Paired seed tests report outcomes, not assumed superiority.
	for study_seed in [11,29]:
		var learned_growth = Model.new(study_seed)
		learned_growth.growth_learning_enabled = true
		var fixed_growth = Model.new(study_seed)
		fixed_growth.growth_learning_enabled = false
		for i in range(600):
			learned_growth.step()
			fixed_growth.step()
		check(learned_growth.growth_experience.size() > 0 and fixed_growth.growth_experience.size() > 0,"Both arms collect real deployment observations")
		print("Growth policy comparison seed ",study_seed,": learned nodes=",learned_growth.occupied.size()," work=",learned_growth.work_total," Cu=",learned_growth.stock[0]," control nodes=",fixed_growth.occupied.size()," work=",fixed_growth.work_total," Cu=",fixed_growth.stock[0])
	# Player control: manual suppresses autonomous topology edits, while
	# paid manual orders and computation remain live.
	var gameplay = Model.new(492)
	gameplay.growth_mode = 3
	for i in range(120):
		gameplay.step()
	check(gameplay.nodes.size() == 1 and gameplay.work_total > 0,"Manual mode preserves topology and work")
	check(gameplay.queue_fabrication("processor"),"Manual crafting remains enabled")
	for i in range(Model.FABRICATE_TICKS):
		gameplay.step()
	check(gameplay.inventory.get("processor",0) == 1,"Manual fabrication finishes at new duration")
	check(gameplay.queue_install("processor",0,false,Vector2i.RIGHT),"Manual installation queues")
	for i in range(Model._install_duration(Vector2i.RIGHT)):
		gameplay.step()
	check(gameplay.occupied.has(Vector2i.RIGHT) and gameplay.nodes.size() == 2,"Manual installation completes without autonomous build")
	check(restored.restore(gameplay.snapshot()) and restored.growth_mode == 3,"Growth mode persists")
	var legacy_game = gameplay.snapshot()
	legacy_game.version = 22
	legacy_game.erase("growth_mode")
	check(restored.restore(legacy_game) and restored.growth_mode == 0,"Old saves migrate to balanced")
	var bad_mode = gameplay.snapshot()
	bad_mode.growth_mode = 4
	check(not restored.restore(bad_mode),"Invalid growth mode rejected")
	gameplay.stock[0] = 10
	gameplay.growth_mode = 2
	check(not gameplay._can_autobuild("processor") and gameplay.fabrication_blocker("processor").is_empty(),"Conserve reserves copper for player crafting")
	gameplay.growth_mode = 1
	check(gameplay._can_autobuild("processor"),"Expansion permits affordable growth")
	var old_order = Model.new(55)
	check(old_order.queue_fabrication("processor"),"Legacy fabrication fixture")
	old_order.jobs[0].total = Model.LEGACY_FABRICATE_TICKS
	check(restored.restore(old_order.snapshot()) and restored.jobs[0].total == Model.LEGACY_FABRICATE_TICKS,"Existing long craft duration remains valid")
	var old_install = Model.new(56)
	old_install.inventory["processor"] = 1
	check(old_install.queue_install("processor",0,false,Vector2i.RIGHT),"Legacy install fixture")
	old_install.jobs[0].total = Model.LEGACY_INSTALL_TICKS+Model.LEGACY_DISTANCE_TICKS
	check(restored.restore(old_install.snapshot()),"Existing long installation duration remains valid")
	# Manual management charges exact resources and preserves graph
	# invariants. A working alternate may be chosen by the player.
	var management = Model.new(61)
	management._add(Vector2i.RIGHT,0,"processor")
	management._add(Vector2i.DOWN,0,"collector")
	management._add(Vector2i(1,1),1,"processor")
	management.nodes[0].energy = 18.0
	management.nodes[1].energy = 3.0
	management.nodes[2].energy = 8.0
	management.nodes[3].health = 50.0
	var management_bits: int = management.bits
	var management_copper: int = management.stock[0]
	check(management.repair_selected(3) and management.nodes[3].health == 85.0,"Manual repair restores actual damage")
	check(management.bits == management_bits-Model.REPAIR_BITS and management.stock[0] == management_copper-Model.REPAIR_COPPER,"Manual repair pays full recipe")
	check(not management.repair_selected(2),"Full health cannot consume repair")
	check(management.reconnect_options(3) == [2],"Alternate link is adjacent and older")
	check(not management.reconnect_selected(1,3),"Reject downstream cycle")
	check(management.reconnect_selected(3,2) and management.nodes[3].parent == 2,"Manual reconnection changes upstream")
	check(management.bits == management_bits-Model.REPAIR_BITS-Model.REROUTE_BITS and management.stock[0] == management_copper-Model.REPAIR_COPPER-Model.REROUTE_COPPER,"Reconnection paid once")
	check(not management.reconnect_selected(3,2),"No payment for unchanged connection")
	management.damage(3)
	check(management.repair_selected(3) and management.nodes[3].health == 65.0,"Manual failed-part repair")
	check(restored.restore(management.snapshot()) and restored.snapshot() == management.snapshot(),"Manual management preserves valid save")
	# Compare actual policy outcomes without asserting that more chips
	# always means better play.
	for mode in range(Model.GROWTH_MODES.size()):
		var policy_world = Model.new(2026)
		policy_world.growth_mode = mode
		for i in range(600):
			policy_world.step()
		check(restored.restore(policy_world.snapshot()),"Growth policy outcome validates")
		print("Growth mode comparison ",Model.GROWTH_MODES[mode],": nodes=",policy_world.occupied.size()," work=",policy_world.work_total," Cu=",policy_world.stock[0]," Bits=",policy_world.bits)
	# Reserves and recovery must agree: Conserve must not get stuck
	# above the old threshold with insufficient spendable copper.
	var reserve_balance = Model.new(731)
	reserve_balance.growth_mode = 2
	reserve_balance.stock = [14,40,40,0,0,0,0]
	check(reserve_balance.copper_target() == 20 and reserve_balance._needs_basic_materials(),"Conserve recovers above the old threshold")
	check(not reserve_balance._can_autobuild("processor"),"Conserve still protects player reserve")
	for direction in Model.DIRECTIONS:
		reserve_balance.deposits[direction] = [1,2]
	reserve_balance.deposits[Vector2i.LEFT] = [0,2]
	var balance_before: int = reserve_balance.stock[0]
	check(reserve_balance._prospect(reserve_balance.nodes[0],false,true) and reserve_balance.stock[0] == balance_before+1,"Demand prospect selects needed copper despite plentiful alternatives")
	check(reserve_balance._prospect(reserve_balance.nodes[0],false,true) and not reserve_balance._prospect(reserve_balance.nodes[0],false,true),"Do not mine plentiful silicon when needed vein exhausted")
	reserve_balance.tick = 1
	reserve_balance._finish_step(true)
	check(reserve_balance.copper_drought == 1,"Policy-aware pressure accumulates")
	# The scarce worker can complete a paid order even when there is
	# also enough queued computation to consume that power.
	var priority = Model.new(732)
	priority._add(Vector2i.RIGHT,0,"processor")
	priority.inventory["processor"] = 1
	check(priority.queue_install("processor",1,false,Vector2i(2,0)),"Priority install fixture")
	priority.nodes[1].tasks = [0,6]
	check(is_equal_approx(priority._construction_energy(1,0.5),Model.BUILD_ENERGY) and priority.jobs[0].done == 1,"Paid construction can use a marginal power budget")
	check(priority.cancel_job(0),"Priority fixture cleanup")
	# Correctly identify inadequate supplies and avoid fake cooling.
	var thermal_growth = Model.new(733)
	thermal_growth.growth_mode = 1
	thermal_growth.stock = [40,40,40,40,40,40,40]
	thermal_growth.growth_outgoing.resize(1)
	thermal_growth.growth_outgoing[0] = 5.0
	thermal_growth.nodes[0].heat = 43.0
	var cooler_plan: Dictionary = thermal_growth._growth_candidate(thermal_growth.nodes[0],Vector2i.RIGHT)
	check(not cooler_plan.is_empty() and cooler_plan.kind == "cooler","Hot parent selects actual cooling")
	thermal_growth._add(Vector2i.LEFT,0,"cooler")
	check(thermal_growth._growth_candidate(thermal_growth.nodes[0],Vector2i.RIGHT).is_empty(),"Avoid redundant autonomous cooler")
	check(thermal_growth._minimum_growth_supply("processor") > Model.GROWTH_MIN_LINK and thermal_growth._minimum_growth_supply("extractor") > Model.GROWTH_MIN_LINK,"Functional supply requirements exceed bare connection")
	# Weighted sharing conserves energy and prioritizes a real worker.
	var distribution = Model.new(881)
	distribution._add(Vector2i.RIGHT,0,"processor")
	distribution._add(Vector2i.LEFT,0,"processor")
	distribution.inventory["processor"] = 1
	check(distribution.queue_install("processor",1,false,Vector2i(2,0)),"Demand distribution order fixture")
	var equal_distribution = Model.new(0)
	check(equal_distribution.restore(distribution.snapshot()),"Equal control starts from same state")
	equal_distribution.demand_power_enabled = false
	distribution.step(false)
	equal_distribution.step(false)
	check(distribution.nodes[1].energy > distribution.nodes[2].energy,"Queued worker receives larger share")
	check(is_equal_approx(equal_distribution.nodes[1].energy,equal_distribution.nodes[2].energy),"Equal control splits sibling power")
	check(distribution.nodes[2].energy >= equal_distribution.nodes[2].energy*Model.POWER_EQUAL_FRACTION,"Baseline sibling share protected")
	var distribution_ledger: Dictionary = distribution.power
	check(absf(distribution_ledger.generated+distribution_ledger.stored_before-distribution_ledger.used-distribution_ledger.lost-distribution_ledger.unused-distribution_ledger.stored_after)<0.00001,"Weighted distribution conserves energy")
	check(restored.restore(equal_distribution.snapshot()) and not restored.demand_power_enabled,"Equal power setting persists")
	var paid_cooling = Model.new(882)
	paid_cooling._add(Vector2i.RIGHT,0,"cooler")
	paid_cooling.tick = 1
	paid_cooling._power_tick(false,false)
	check(paid_cooling.nodes[1].cooling_active,"Cooling must actually pay energy")
	var cooling_copy = Model.new(0)
	check(cooling_copy.restore(paid_cooling.snapshot()) and cooling_copy.nodes[1].cooling_active,"Paid cooling restores for following tick")
	paid_cooling.damage(1)
	check(not paid_cooling.nodes[1].cooling_active,"Failed cooler cannot retain paid effect")
	var old_v23 = cooling_copy.snapshot()
	old_v23.version = 23
	old_v23.erase("demand_power_enabled")
	for component in old_v23.nodes:
		component.erase("cooling_active")
	check(restored.restore(old_v23) and not restored.nodes[1].cooling_active,"Legacy migration never invents paid cooling")
	# Record matched multi-seed comparisons rather than assuming gains.
	for energy_seed in [11,29,2026]:
		var demand_world = Model.new(energy_seed)
		var equal_world = Model.new(energy_seed)
		equal_world.demand_power_enabled = false
		for i in range(600):
			demand_world.step()
			equal_world.step()
		print("Power comparison seed ",energy_seed,": demand nodes=",demand_world.occupied.size()," work=",demand_world.work_total," Cu=",demand_world.stock[0]," equal nodes=",equal_world.occupied.size()," work=",equal_world.work_total," Cu=",equal_world.stock[0])
	# Reproduce the reported scale and shortage using a dense, mature
	# topology, exhausted local veins and a legacy save. No free stock.
	var stranded = Model.new(1703)
	for id in range(1,1703):
		var y: int = id/41
		var x: int = id%41 if y%2 == 0 else 40-id%41
		stranded._add(Vector2i(x,y),id-1,"processor")
	stranded.tick = 5000
	stranded.copper_drought = 1200
	stranded.stock = [0,0,0,0,0,0,0]
	stranded.bits = 5000
	stranded.growth_mode = 3
	for x in range(-3,44):
		for y in range(-3,45):
			var exhausted: Vector2i = Vector2i(x,y)
			stranded.deposits[exhausted] = [0,0]
			stranded.deep_deposits[exhausted] = [3,0]
	var legacy_stranded = stranded.snapshot()
	legacy_stranded.version = 24
	for field in ["recovery_active","recovery_wait","remote_rings","remote_offsets","remote_units","remote_trips"]:
		legacy_stranded.erase(field)
	var recovery_world = Model.new(0)
	check(recovery_world.restore(legacy_stranded),"Mature 1703-chip v24 save migrates")
	var recovery_reached: bool = false
	for i in range(300):
		recovery_world.step()
		var recovery_ledger: Dictionary = recovery_world.power
		check(absf(recovery_ledger.generated+recovery_ledger.stored_before-recovery_ledger.used-recovery_ledger.lost-recovery_ledger.unused-recovery_ledger.stored_after)<0.002,"Mature recovery conserves energy")
		if recovery_world.remote_units[0] > 0 and recovery_world.remote_units[1] > 0 and recovery_world.remote_units[2] > 0 and recovery_world._recovery_ready():
			recovery_reached = true
			break
	check(recovery_reached and recovery_world.stock[1] >= Model.RECOVERY_SILICON and recovery_world.occupied.size() == 1703,"Exhausted mature manual world recovers all three basic materials without rebuilding")
	check(recovery_world.remote_trips > 0 and recovery_world.remote_units[1] > 0,"Silicon comes from paid expeditions")
	var recovery_copy = Model.new(0)
	check(recovery_copy.restore(recovery_world.snapshot()) and recovery_copy.snapshot() == recovery_world.snapshot(),"Recovery cursor and evidence restore")
	var malformed_recovery = recovery_world.snapshot()
	malformed_recovery.remote_units[1] = malformed_recovery.remote_trips*Model.RECOVERY_LOAD+1
	check(not restored.restore(malformed_recovery),"Impossible recovery counts rejected")
	print("Mature recovery 1703 chips: ticks=",recovery_world.tick-5000," stock=",recovery_world.stock," trips=",recovery_world.remote_trips," units=",recovery_world.remote_units)
	# Hold expansion for a genuine refill, not merely a one-unit recovery.
	var refill = Model.new(1704)
	refill.recovery_active = true
	refill.stock = [7,0,0,0,0,0,0]
	check(not refill._can_autobuild("processor"),"Recovery blocks automatic spending")
	refill.stock = [refill.recovery_goal(0),refill.recovery_goal(1),refill.recovery_goal(2),0,0,0,0]
	refill._update_recovery()
	check(not refill.recovery_active and refill._can_autobuild("processor"),"Recovery releases construction after all reserves recover")
	var no_free_recovery = Model.new(1705)
	no_free_recovery.recovery_active = true
	no_free_recovery.stock = [0,0,0,0,0,0,0]
	no_free_recovery.tick = Model.RECOVERY_INTERVAL
	var recovery_before = no_free_recovery.snapshot()
	check(is_zero_approx(no_free_recovery._remote_recovery(0.0)) and no_free_recovery.snapshot() == recovery_before,"No expedition without available power")
	no_free_recovery.bits = Model.REPAIR_BITS
	check(is_zero_approx(no_free_recovery._remote_recovery(10.0)) and no_free_recovery.remote_trips == 0,"Expedition protects repair Bits")
	# Full monitor includes all node/vein/queue records and does not
	# mutate simulation state, native files or RNG.
	var monitor_model = Model.new(123)
	monitor_model._add(Vector2i.RIGHT,0,"processor")
	monitor_model._add(Vector2i.LEFT,0,"collector")
	monitor_model.step(false)
	monitor_model.deposits[Vector2i(-3,7)] = [1,5]
	monitor_model.deep_deposits[Vector2i(-3,7)] = [4,2]
	check(monitor_model.queue_fabrication("processor"),"Monitor job fixture")
	var monitor_before: Dictionary = monitor_model.snapshot()
	var monitor_path: String = "user://monitor-test/report.json"
	check(Monitor.write(monitor_model,{"last_completed_power_tick":monitor_model.tick},[{"tick":monitor_model.tick}],monitor_path) == OK,"Monitor JSON written")
	var monitor_data = JSON.parse_string(FileAccess.get_file_as_string(monitor_path))
	# Godot JSON.parse_string represents JSON numbers as floats, even
	# integer literals. Compare JSON arrays in the parsed JSON domain,
	# not to native int arrays (Array equality checks element types).
	check(monitor_data is Dictionary and monitor_data.state.nodes.size() == 3 and monitor_data.state.nodes[1].pos == JSON.parse_string("[1,0]") and monitor_data.state.nodes[1].parent == 0,"Monitor contains entire topology with coordinates")
	check(monitor_data.state.deposits["-3,7"] == JSON.parse_string("[1,5]") and monitor_data.state.deep_deposits["-3,7"] == JSON.parse_string("[4,2]"),"Monitor contains all finite veins")
	check(monitor_data.state.rng == str(monitor_before.rng) and monitor_data.state.jobs.size() == 1 and monitor_data.state.stock == JSON.parse_string(JSON.stringify(monitor_before.stock)),"Monitor preserves exact RNG and full queue/stock")
	check(monitor_data.state.nodes[2].pos == JSON.parse_string("[-1,0]") and monitor_data.state.jobs[0].kind == "processor" and monitor_data.state.jobs[0].total == Model.FABRICATE_TICKS,"Monitor includes negative coordinates and order details")
	check(monitor_data.state.seed == str(monitor_before.seed) and monitor_data.state.rng is String,"Seed and RNG remain exact decimal strings")
	check(Monitor.json_value(9223372036854775807) == "9223372036854775807" and Monitor.json_value(-9223372036854775807) == "-9223372036854775807","Monitor preserves integers outside JSON safe range")
	var expected_monitor_state: Dictionary = monitor_before.duplicate(true)
	expected_monitor_state.seed = str(monitor_before.seed)
	expected_monitor_state.rng = str(monitor_before.rng)
	var normalized_monitor_state = JSON.parse_string(JSON.stringify(Monitor.json_value(expected_monitor_state),"",true,true))
	check(monitor_data.state == normalized_monitor_state,"Every exported state field survives JSON roundtrip")
	check(monitor_data.summary.population.occupied == 3 and absf(monitor_data.last_completed_power.residual) < 0.00001,"Monitor includes population and energy ledger")
	check(monitor_data.state.size() == monitor_before.size() and monitor_model.snapshot() == monitor_before,"Monitor complete and non-mutating")
	check(Monitor.report(monitor_model,{},[]).last_completed_power.is_empty(),"No stale ledger after load")
	monitor_model.begin_step(false)
	check(Monitor.write(monitor_model,{},[],monitor_path) == ERR_BUSY and JSON.parse_string(FileAccess.get_file_as_string(monitor_path)) == monitor_data,"Mid-tick export refuses without overwriting completed report")
	while not monitor_model.advance_step(64):
		pass
	check(Monitor.write(monitor_model,{"last_completed_power_tick":monitor_model.tick},[],monitor_path) == OK,"Atomic latest report replacement")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(monitor_path))
	# Mature world reserves scale with actual occupied size, and paid
	# autonomous construction cannot immediately spend the refill.
	var mature_budget = Model.new(2031)
	for id in range(1,2031):
		var y: int = id/41
		var x: int = id%41 if y%2 == 0 else 40-id%41
		mature_budget._add(Vector2i(x,y),id-1,"processor")
	mature_budget.growth_mode = 1
	mature_budget.stock = [4,4,928,1077,1321,2187,1762]
	mature_budget.bits = 3048366
	check(mature_budget.automatic_floor(0) == 26 and mature_budget.automatic_floor(1) == 12,"Mature reserve scales with occupied count")
	mature_budget._update_recovery()
	check(mature_budget.recovery_active and not mature_budget._can_autobuild("extractor"),"Mature critical shortage starts recovery immediately")
	mature_budget.stock[0] = mature_budget.recovery_goal(0)
	mature_budget.stock[1] = mature_budget.recovery_goal(1)
	mature_budget._update_recovery()
	check(not mature_budget.recovery_active and mature_budget._can_autobuild("processor"),"Refill permits paid productive growth")
	mature_budget.stock[0] = mature_budget.automatic_floor(0)+1
	check(mature_budget._critical_shortage(),"Copper just above protected floor still triggers mature refill")
	mature_budget.stock[0] = mature_budget.recovery_goal(0)
	mature_budget.stock[1] = mature_budget.automatic_floor(1)+2
	check(not mature_budget._can_autobuild("processor") and mature_budget.fabrication_blocker("processor").is_empty(),"Automatic spending preserves silicon for manual crafting")
	# A known needed deposit, not a generic shortage, justifies an extractor.
	var specialist = Model.new(204)
	specialist.growth_mode = 1
	specialist.stock = [8,40,40,40,40,40,40]
	specialist.growth_outgoing.resize(1)
	specialist.growth_outgoing[0] = 5.0
	specialist.nodes[0].energy = 18.0
	check(specialist._growth_resource_site(Vector2i.RIGHT) == -1,"Unknown deposits do not justify speculative extractors")
	specialist.deposits[Vector2i(2,0)] = [0,2]
	check(specialist._growth_resource_site(Vector2i.RIGHT) == 0,"Known nearby needed copper justifies extraction")
	specialist.deposits[Vector2i(2,0)][1] = 0
	check(specialist._growth_resource_site(Vector2i.RIGHT) == -1,"Exhausted site does not justify extraction")
	specialist._add(Vector2i.LEFT,0,"processor")
	specialist.inject_infection(1,1)
	check(specialist._needs_local_defense(specialist.nodes[0]),"Actual linked uncontained infection justifies defense")
	specialist.nodes[1].isolated = true
	check(not specialist._needs_local_defense(specialist.nodes[0]),"Contained threat does not cause redundant defense")
	specialist.nodes[1].isolated = false
	specialist._add(Vector2i.DOWN,0,"security")
	check(not specialist._needs_local_defense(specialist.nodes[0]),"Existing defense prevents duplication")
	# Neural signals propagate through actual links with one-tick
	# inbox latency, bounded activations and no fictitious work credit.
	var neural_world = Model.new(2626)
	neural_world._add(Vector2i.RIGHT,0,"collector")
	neural_world._add(Vector2i(2,0),1,"processor")
	for i in range(40):
		neural_world.step(false)
		var neural_ledger: Dictionary = neural_world.power
		check(absf(neural_ledger.generated+neural_ledger.stored_before-neural_ledger.stored_after-neural_ledger.used-neural_ledger.lost-neural_ledger.unused)<0.00001,"Neural relay energy conserved")
	check(neural_world.neural_messages > 0 and neural_world.neural_relay_attempts > 0,"Powered network exchanges paid messages through support chips")
	var neural_copy = Model.new(0)
	check(neural_copy.restore(neural_world.snapshot()),"Neural state restores")
	for i in range(20):
		neural_world.step(false)
		neural_copy.step(false)
	check(neural_copy.snapshot() == neural_world.snapshot(),"Neural state deterministic after restore")
	var wave = Model.new(2627)
	wave._add(Vector2i.RIGHT,0,"collector")
	wave._add(Vector2i(2,0),1,"processor")
	for component in wave.nodes:
		component.energy = 5.0
	wave.nodes[0].neural = [0.0,0.0,1.0]
	wave._neural_deliver(wave.nodes[0],wave.nodes[1])
	check(wave.nodes[1].neural[2] == 0.0 and wave.nodes[1].neural_in[2] == 1.0,"No same-tick neural cascade")
	wave._neural_integrate(wave.nodes[1])
	check(wave.nodes[1].neural[2] > 0.0 and wave.nodes[2].neural_in[2] == 0.0,"Next tick integrates attenuated distress")
	wave._neural_deliver(wave.nodes[1],wave.nodes[2])
	wave._neural_integrate(wave.nodes[2])
	check(wave.nodes[2].neural[2] > 0.0 and wave.nodes[2].neural[2] < wave.nodes[1].neural[2],"Multi-hop signal attenuates")
	wave.nodes[1].isolated = true
	var messages_before: int = wave.neural_messages
	wave._neural_deliver(wave.nodes[0],wave.nodes[1])
	check(wave.neural_messages == messages_before,"Isolation blocks neural transmission")
	# An inbox delivered before quarantine must not be integrated after it.
	wave.nodes[1].neural = [0.0,0.0,0.0]
	wave.nodes[1].neural_in = [1.0,0.0,1.0]
	wave.nodes[1].neural_activity = 0.0
	wave._neural_integrate(wave.nodes[1])
	check(wave.nodes[1].neural[0] == 0.0 and wave.nodes[1].neural[2] == 0.0 and wave.nodes[1].neural_in == [0.0,0.0,0.0],"Quarantine drops undelivered neural activation")
	check(not wave.neural_recent(0,1),"Quarantine suppresses old pulse display")
	var relay_rotation = Model.new(2628)
	relay_rotation._add(Vector2i.RIGHT,0,"collector")
	relay_rotation._add(Vector2i(2,0),1,"processor")
	relay_rotation._add(Vector2i(1,1),1,"processor")
	relay_rotation._add(Vector2i(1,-1),1,"processor")
	relay_rotation.nodes[1].neural = [1.0,0.0,0.0]
	var relay_targets: Dictionary = {}
	for relay_window in range(4):
		relay_rotation.tick = (relay_window+1)*Model.NEURAL_RELAY_INTERVAL-1
		var relay_paid: float = relay_rotation._neural_relay(relay_rotation.nodes[1],100.0,3)
		check(is_equal_approx(relay_paid,Model.NEURAL_RELAY_ENERGY) and relay_rotation.neural_pending.size() == 1,"Scheduled relay pays for one packet")
		if not relay_rotation.neural_pending.is_empty():
			relay_targets[relay_rotation.neural_pending[0].y] = true
		relay_rotation.neural_pending.clear()
	check(relay_targets.size() == 4,"Relay cadence rotates across all four connected neighbors")
	relay_rotation.nodes[2].isolated = true
	relay_rotation.tick = 31
	check(relay_rotation._neural_relay_target(relay_rotation.nodes[1]) != 2,"Relay skips quarantined neighbor")
	# Independent lateral data links create genuine recurrent loops,
	# pay for both construction and relay, and learn/prune on evidence.
	var plastic = Model.new(2629)
	plastic._add(Vector2i.RIGHT,0,"processor")
	plastic._add(Vector2i.DOWN,0,"collector")
	plastic._add(Vector2i(1,1),2,"processor")
	for component in plastic.nodes:
		component.energy = 5.0
	plastic.bits = 1000
	plastic.stock[0] = 100
	var before_bridge_stock: int = plastic.stock[0]
	check(plastic._build_bridge(1,3) and plastic.stock[0] == before_bridge_stock-Model.BRIDGE_COPPER,"Paid lateral path forms a loop without changing power parent")
	check(plastic.nodes[3].parent == 2 and not plastic._build_bridge(1,0),"Tree edge cannot be duplicated")
	plastic.nodes[1].neural = [0.0,0.0,1.0]
	plastic.tick = 7
	var bridge_paid: float = plastic._neural_relay(plastic.nodes[1],100.0,0)
	check(is_equal_approx(bridge_paid,Model.NEURAL_RELAY_ENERGY) and plastic.neural_pending.size() == 1,"Processor pays for lateral traffic")
	plastic._neural_deliver(plastic.nodes[1],plastic.nodes[3])
	var plastic_key: Vector2i = plastic._bridge_key(1,3)
	check(plastic.nodes[3].neural_in[2] > 0.0 and plastic.nodes[3].neural[2] == 0.0,"Lateral signal arrives with next-tick latency")
	plastic.neural_pending.clear()
	var plastic_copy = Model.new(0)
	check(plastic_copy.restore(plastic.snapshot()) and plastic_copy.neural_bridges == plastic.neural_bridges and plastic_copy.neural_bridge_peers == plastic.neural_bridge_peers,"Plastic paths and trial evidence persist")
	var malformed_bridge = plastic.snapshot()
	malformed_bridge.neural_bridges[plastic_key].weight = 2.0
	check(not plastic_copy.restore(malformed_bridge),"Reject invalid path strength")
	var old_bridge_save = plastic.snapshot()
	old_bridge_save.version = 26
	for field in ["neural_bridges","neural_bridge_cooldown","neural_bridges_built","neural_bridges_pruned"]:
		old_bridge_save.erase(field)
	check(plastic_copy.restore(old_bridge_save) and plastic_copy.neural_bridges.is_empty(),"v26 preserves existing chips without invented paths")
	var plastic_record: Dictionary = plastic.neural_bridges[plastic_key]
	plastic_record.attempts = 8
	plastic_record.delivered = 8
	plastic_record.utility = 4.0
	plastic.tick = Model.BRIDGE_WINDOW
	plastic._adapt_bridges(false)
	check(plastic.neural_bridges.has(plastic_key) and plastic_record.weight > 0.6 and plastic_record.windows == 1,"Useful path retained and strengthened")
	plastic.tick += Model.BRIDGE_WINDOW
	plastic._adapt_bridges(false)
	check(plastic.neural_bridges.is_empty() and plastic.neural_bridges_pruned == 1 and not plastic._build_bridge(1,3),"Idle path pruned and rejected pair cooldown enforced")
	var spontaneous = Model.new(2630)
	spontaneous._add(Vector2i.RIGHT,0,"processor")
	spontaneous._add(Vector2i.DOWN,0,"collector")
	spontaneous._add(Vector2i(1,1),2,"processor")
	for component in spontaneous.nodes:
		component.energy = 5.0
	spontaneous.nodes[1].neural = [1.0,0.0,0.0]
	spontaneous.stock[0] = 100
	spontaneous.bits = 1000
	spontaneous.tick = Model.BRIDGE_INTERVAL
	spontaneous._adapt_bridges(true)
	check(spontaneous.neural_bridges_built == 1 and spontaneous._bridge_exists(1,3),"Autonomous search sprouts a complementary non-tree path")
	# One chip may sustain two separate learned communication paths.
	var mesh = Model.new(2631)
	mesh._add(Vector2i.RIGHT,0,"processor")
	mesh._add(Vector2i.DOWN,0,"collector")
	mesh._add(Vector2i(1,1),2,"processor")
	mesh._add(Vector2i(2,0),1,"collector")
	mesh._add(Vector2i(2,1),4,"processor")
	for component in mesh.nodes:
		component.energy = 5.0
	mesh.bits = 1000
	mesh.stock[0] = 100
	check(mesh._build_bridge(1,3) and mesh._build_bridge(3,5) and mesh._bridge_degree(3) == 2,"Two independent lateral paths on one chip")
	mesh.nodes[3].neural = [1.0,0.0,0.0]
	var mesh_targets: Dictionary = {}
	for window_index in range(4):
		mesh.tick = (window_index+1)*Model.NEURAL_RELAY_INTERVAL-3
		mesh._neural_relay(mesh.nodes[3],100.0,0)
		if not mesh.neural_pending.is_empty():
			mesh_targets[mesh.neural_pending[0].y] = true
		mesh.neural_pending.clear()
	check(mesh_targets.size() == 2,"Processor rotates between both lateral paths")
	var mesh_copy = Model.new(0)
	check(mesh_copy.restore(mesh.snapshot()) and mesh_copy.neural_bridge_peers == mesh.neural_bridge_peers,"Multi-peer topology restores exactly")
	mesh._prune_bridge(mesh._bridge_key(1,3))
	check(mesh._bridge_degree(3) == 1 and mesh._bridge_exists(3,5),"Pruning one edge preserves the other")
	var regulation = Model.new(2632)
	regulation._add(Vector2i.RIGHT,0,"processor")
	regulation.nodes[1].energy = 0.0
	for pressure_sample in range(40):
		regulation._neural_integrate(regulation.nodes[1])
	check(regulation.nodes[1].neural_pressure > 0.8 and regulation.nodes[1].neural[1] > 0.8,"Persistent shortage accumulates demand memory")
	regulation.nodes[1].energy = 10.0
	regulation.nodes[1].tasks = [0,0]
	for pressure_sample in range(80):
		regulation._neural_integrate(regulation.nodes[1])
	check(regulation.nodes[1].neural_pressure < 0.02 and regulation.nodes[1].neural[1] < 0.03,"Restored supply dissipates demand wave")
	# A paid demand pulse remains available across the relay cadence,
	# attenuates across hops and can change actual sibling power.
	var demand_wave = Model.new(2633)
	demand_wave._add(Vector2i.RIGHT,0,"collector")
	demand_wave._add(Vector2i.LEFT,0,"collector")
	demand_wave._add(Vector2i(2,0),1,"processor")
	for component in demand_wave.nodes:
		component.energy = 8.0
	demand_wave.nodes[3].neural = [0.0,1.0,0.0]
	# Model a completed paid communication task, including its
	# acknowledgement counters, before taking a valid save snapshot.
	demand_wave.nodes[3].completed[1] = 1
	demand_wave.nodes[3].work = 1
	demand_wave.work_total = 1
	demand_wave._resolve_signal(Vector2i(3,1))
	for pulse_sample in range(Model.NEURAL_RELAY_INTERVAL):
		demand_wave._neural_integrate(demand_wave.nodes[1])
	check(demand_wave.nodes[1].neural[1] > 0.05 and demand_wave.nodes[1].neural[1] < 1.0,"Demand wave survives one relay window without amplification")
	demand_wave.nodes[1].neural_pressure = 0.8
	demand_wave.nodes[1].neural[1] = 0.9
	demand_wave.nodes[2].neural = [0.0,0.0,0.0]
	demand_wave.nodes[2].neural_pressure = 0.0
	var wave_control = Model.new(0)
	var demand_restored: bool = wave_control.restore(demand_wave.snapshot())
	check(demand_restored,"Demand allocation control starts at same snapshot")
	if not demand_restored:
		quit(1)
		return
	wave_control.set_neural_enabled(false)
	demand_wave.step(false)
	wave_control.step(false)
	check(demand_wave.nodes[1].energy > wave_control.nodes[1].energy and demand_wave.nodes[2].energy >= wave_control.nodes[2].energy*Model.POWER_EQUAL_FRACTION,"Sustained demand increases real delivered supply while sibling floor survives")
	var demand_ledger: Dictionary = demand_wave.power
	check(absf(demand_ledger.generated+demand_ledger.stored_before-demand_ledger.stored_after-demand_ledger.used-demand_ledger.lost-demand_ledger.unused)<0.00001,"Demand wave conserves energy")
	var regulation_copy = Model.new(0)
	check(regulation_copy.restore(regulation.snapshot()) and regulation_copy.snapshot() == regulation.snapshot(),"Homeostatic memory restores exactly")
	var v27_regulation = regulation.snapshot()
	v27_regulation.version = 27
	for component in v27_regulation.nodes:
		component.erase("neural_pressure")
		component.erase("neural_stress")
	check(regulation_copy.restore(v27_regulation) and regulation_copy.nodes[1].neural_pressure == 0.0,"v27 migration initializes new memory")
	# A reversible power-route trial measures a fixed local cohort.
	# Explicit fixture observations isolate acceptance logic from RNG.
	var route_world = Model.new(2634)
	route_world._add(Vector2i.RIGHT,0,"processor")
	route_world._add(Vector2i.DOWN,0,"collector")
	route_world._add(Vector2i(1,1),1,"processor")
	route_world.bits = 1000
	route_world.stock[0] = 100
	for component in route_world.nodes:
		component.energy = 5.0
		component.neural_activity = 0.5
	route_world.nodes[3].energy = 0.2
	route_world.nodes[3].neural_activity = 0.0
	route_world.growth_outgoing.resize(4)
	route_world.growth_outgoing[2] = 10.0
	var route_started_ok: bool = route_world._start_route_trial(3,2)
	check(route_started_ok,"Route baseline starts for clean leaf")
	if not route_started_ok:
		quit(1)
		return
	var route_copy = Model.new(0)
	check(route_copy.restore(route_world.snapshot()) and route_copy.snapshot() == route_world.snapshot(),"Baseline trial restores exactly")
	var route_stock: int = route_world.stock[0]
	for route_sample in range(Model.ROUTE_WINDOW):
		route_world.tick += 1
		route_world._adapt_power_routes(true)
	var route_switched: bool = route_world.nodes[3].parent == 2 and route_world.stock[0] == route_stock-Model.REROUTE_COPPER and route_world.route_trial.get("phase",-1) == 1
	check(route_switched,"Alternative physical route pays once")
	if not route_switched:
		quit(1)
		return
	check(not route_world.can_dismantle(1),"Old trace anchor protected during trial")
	var route_restored: bool = route_copy.restore(route_world.snapshot())
	check(route_restored,"Active physical trial restores")
	if not route_restored:
		quit(1)
		return
	route_world.nodes[3].energy = 5.0
	route_world.nodes[3].neural_activity = 1.0
	for route_sample in range(Model.ROUTE_WINDOW):
		route_world.tick += 1
		route_world._adapt_power_routes(true)
	check(route_world.routes_retained == 1 and route_world.nodes[3].parent == 2 and route_world.route_trial.is_empty(),"Measured gain retains better route")
	check(not route_world._start_route_trial(3,1),"Cooldown prevents immediate oscillation")
	# Use the saved active trial and degrade its new supply.
	route_copy.nodes[3].energy = 0.0
	route_copy.nodes[3].neural_activity = 0.0
	for route_sample in range(Model.ROUTE_WINDOW):
		route_copy.tick += 1
		route_copy._adapt_power_routes(true)
	check(route_copy.routes_reversed == 1 and route_copy.nodes[3].parent == 1,"Unproductive route reverses to reserved original")
	var v28_route = route_world.snapshot()
	v28_route.version = 28
	for field in ["route_trial","route_cooldown","routes_started","routes_retained","routes_reversed","routes_interrupted"]:
		v28_route.erase(field)
	check(route_copy.restore(v28_route) and route_copy.routes_started == 0 and route_copy.nodes[3].parent == 2,"v28 migration retains topology without fabricated route evidence")
	var neural_bad = neural_world.snapshot()
	neural_bad.nodes[1].neural[0] = 1.1
	check(not restored.restore(neural_bad),"Reject invalid activation")
	var neural_legacy = neural_world.snapshot()
	neural_legacy.version = 25
	for key in ["neural_enabled","neural_messages","neural_relay_attempts"]:
		neural_legacy.erase(key)
	for component in neural_legacy.nodes:
		for key in ["neural","neural_in","neural_gain","neural_activity","neural_last_target","neural_last_tick"]:
			component.erase(key)
	check(restored.restore(neural_legacy) and restored.neural_enabled and restored.neural_messages == 0 and restored.nodes[1].neural == [0.0,0.0,0.0],"Existing organism migrates without invented neural activity")
	neural_world.set_neural_enabled(false)
	var prior_messages: int = neural_world.neural_messages
	for i in range(20):
		neural_world.step(false)
	check(neural_world.neural_messages == prior_messages and neural_world.nodes[1].neural == [0.0,0.0,0.0],"Control disables signals and modulation")
	for neural_seed in [11,29,2026]:
		var living_world = Model.new(neural_seed)
		var control_world = Model.new(neural_seed)
		control_world.set_neural_enabled(false)
		for i in range(600):
			living_world.step()
			control_world.step()
		print("Neural comparison seed ",neural_seed,": enabled nodes=",living_world.occupied.size()," work=",living_world.work_total," messages=",living_world.neural_messages," relay=",living_world.neural_relay_attempts," control nodes=",control_world.occupied.size()," work=",control_world.work_total)
	var invalid_job = factory.snapshot()
	invalid_job.jobs = [{"kind":"processor","mode":"place","worker":999}]
	check(not restored.restore(invalid_job), "Malformed queue rejected")
	var invalid = worker.snapshot()
	invalid.nodes[1].policy = []
	check(not restored.restore(invalid), "Reject malformed policy state")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".bak"))
	print("Evolvium model tests: ", "PASS" if failures == 0 else "FAIL", " (",failures," failures)")
	quit(0 if failures == 0 else 1)
