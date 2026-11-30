extends RefCounted
## Pure simulation state. No scene tree, wall clock, or graphics dependencies.

const VERSION = 29
const ROUTE_INTERVAL = 90
const ROUTE_WINDOW = 30
const ROUTE_RETRY = 600
const ROUTE_MAX_MEMBERS = 9
const BRIDGE_INTERVAL = 60
const BRIDGE_WINDOW = 120
const BRIDGE_RETRY = 600
const BRIDGE_CAP = 256
const BRIDGE_DEGREE = 2
const BRIDGE_COOLDOWN_CAP = 512
const NEURAL_PRESSURE_MEMORY = 0.92
const NEURAL_STRESS_MEMORY = 0.96
const BRIDGE_BITS = 4
const BRIDGE_COPPER = 1
# Three bounded recurrent channels: activity, need, distress.
const NEURAL_RELAY_INTERVAL = 8
const NEURAL_RELAY_ENERGY = 0.08
const NEURAL_MEMORY = 0.65
const NEURAL_GAIN_MIN = 0.25
const NEURAL_GAIN_MAX = 0.85
const RECOVERY_WAIT = 120
const RECOVERY_INTERVAL = 10
const RECOVERY_LOAD = 3
const MATURE_RESERVE_STEP = 128
const MATURE_RESERVE_MAX = 24
const RECOVERY_SCAN = 32
const RECOVERY_SILICON = 8
const RECOVERY_ALUMINUM = 5
const POWER_EQUAL_FRACTION = 0.5
const GROWTH_MODES = ["Balanced","Expansion","Conserve","Manual"]
const GROWTH_CADENCE = [6,3,12,0]
const GROWTH_RESERVE = [4,0,12,0]
const GROWTH_ACTIVITY_WEIGHT = 0.75
const GROWTH_TRIAL_LIMIT = 64
const GROWTH_TRIAL_INTERVAL = 10
const GROWTH_TRIAL_SAMPLES = 6
const GROWTH_LEARN_MIN = 4
const GROWTH_LEARN_WEIGHT = 0.6
const SIGNAL_MIN_POWER = 0.15
const SIGNAL_SCORE_SAMPLES = 8
const GROWTH_CANDIDATES = 12
const GROWTH_MIN_LINK = 0.35
const DIAGNOSTIC_SCAN_INTERVAL = 9
const TREASURY_BASE = 150
const TREASURY_PER_CHIP = 8
const SERVICE_INTERVAL = 30
const SERVICE_BITS = 1
const SERVICE_ENERGY = 0.2
const SERVICE_HEALTH = 0.5
const COPPER_PRESSURE = 8
const SILICON_PRESSURE = 3
const ALUMINUM_PRESSURE = 2
const SCARCITY_WAIT = 120
const RECLAIM_MIN_AGE = 300
const EMERGENCY_SURVEY_INTERVAL = 30
const SHARE_INTERVAL = 15
const SHARE_ENERGY = 0.2
const SHARE_MIN_TRIALS = 8
const SHARE_MAX_PACKETS = 64
const SHARE_WEIGHT = 0.25
# Fictional variation changes only abstract recovery workload.
const PHENOTYPE_NAMES = ["Standard","Light","Heavy"]
const PHENOTYPE_WORK = [8,6,10]
const MUTATION_CHANCE = 0.15
const POWER_WINDOW = 30
const MAX_POWER_REGIONS = 32
const POWER_PLAN_BUFFER = 4
const POWER_DESIGNS = ["generator","battery","regulator"]
const POWER_OBSERVATION = {"samples":0,"low":0,"high":0,"hot":0,"sum":0.0,"decision":"observing"}
const BATTERY_SURPLUS = 4.5
const GENERATOR_POWER = 6.0
const GENERATOR_PERIOD = 30
const GENERATOR_ON = 20
const BATTERY_CAPACITY = 24.0
const BATTERY_CHARGE_RATE = 2.0
const BATTERY_DISCHARGE_RATE = 3.0
const BATTERY_EFFICIENCY = 0.85
const BATTERY_TARGET = 4.0
const REGULATOR_LIMIT = 4.0
const REGULATOR_EFFICIENCY = 0.98
const AUTO_STOCK_TARGET = 2
const AUTO_INTERVAL = 20
const AUTO_COPPER_BUFFER = 8
const HUB_PART_CAPACITY = 16
const HUB_CAPACITY = 64
const DELIVERY_TICKS_PER_CELL = 12
const DELIVERY_BASE_TICKS = 20
const Spatial = preload("res://src/spatial_index.gd")
const EXTRACTOR_ENERGY = 0.8
const SURVEY_ENERGY = 1.5
const SURVEY_RADIUS = 6
const LONG_SCARCITY = 1200
const LONG_SURVEY_RADIUS = 10
const LONG_SURVEY_ENERGY = 2.5
const LONG_SURVEY_CANDIDATES = 4
const EXTRACTOR_RANGE = [Vector2i(2,0),Vector2i(-2,0),Vector2i(0,2),Vector2i(0,-2),Vector2i(1,1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(-1,-1)]
const PROSPECT_ENERGY = 0.45
const REROUTE_BITS = 6
const REROUTE_COPPER = 1
const HISTORY_CAP = 512
const HISTORY_INTERVAL = 50
const INFECTION_NAMES = ["Clean","Parasite","Thermal","Signal disruption"]
const SECURITY_ENERGY = 0.4
const IMMUNE_ENERGY = 0.6
const TREATMENT_TICKS = 8
const OUTBREAK_START = {"started":-1,"last_duration":0,"peak":0,"last_peak":0,"cases":0,"detected":0,"recovered":0,"outbreaks":0}
const MAX_JOBS = 8
const BUILD_ENERGY = 0.35
const FABRICATE_TICKS = 60
const INSTALL_TICKS = 180
const DISTANCE_TICKS = 8
const LEGACY_FABRICATE_TICKS = 100
const LEGACY_INSTALL_TICKS = 600
const LEGACY_DISTANCE_TICKS = 20
const RESEARCH_SAMPLES = 8
const MK2_COST = 0.55
const RESEARCH_START = {"standard_samples": 0, "trial_samples": 0, "standard_energy": 0.0, "trial_energy": 0.0, "inventor": -1, "discovered_tick": -1}
const TASK_CAP = 6
const ACTION_COST = [0.0, 0.7, 1.6]
const ACTION_CAPACITY = [0, 1, 2]
const ACTION_NAMES = ["idle", "efficient", "burst"]
const DIRECTIONS = [Vector2i(1,0), Vector2i(0,1), Vector2i(-1,0), Vector2i(0,-1)]
const COST = {"processor": [18, 4, 3, 1], "capacitor": [12, 3, 1, 2], "resistor": [8, 2, 1, 0], "collector": [24, 3, 2, 3], "processor_mk2": [28, 5, 4, 2], "cooler": [20, 2, 1, 1, 1, 2, 1, 1], "security": [24, 3, 3, 1, 0, 1, 1, 0], "extractor": [30, 1, 3, 2, 2, 1, 0, 1], "hub": [36, 3, 4, 3, 2, 1, 0, 1], "generator": [42, 3, 4, 4, 3, 2, 1, 1], "battery": [32, 2, 2, 3, 1, 2, 2, 2], "regulator": [26, 2, 3, 2, 1, 1, 0, 1]}
const REPAIR_BITS = 12
const REPAIR_COPPER = 2
const CORE_POWER = 18.0
const COLLECTOR_POWER = 8.0
const LINK_EFFICIENCY = 0.92
const MATERIALS = ["Copper", "Silicon", "Aluminum", "Iron", "Carbon", "Cobalt", "Nickel"]
const SYMBOLS = ["Cu","Si","Al","Fe","C","Co","Ni"]
const START_STOCK = [60, 40, 30, 0, 0, 0, 0]
var rng = RandomNumberGenerator.new()
var seed_value: int
var tick: int = 0
var bits: int = 150
var stock: Array = START_STOCK.duplicate()
var nodes: Array = []
var occupied: Dictionary = {}
var spatial = Spatial.new()
var deposit_spatial = Spatial.new()
var deposits: Dictionary = {}
var deep_deposits: Dictionary = {}
var events: Array = []
var work_total: int = 0
var repairs: int = 0
var radius: float = 0.0
var research: Dictionary = RESEARCH_START.duplicate()
var inventory: Dictionary = {}
# Each hub has its own finite material store; IDs remain stable.
var hub_stock: Dictionary = {}
var hub_parts: Dictionary = {}
var returned_total: int = 0
var returned_parts: int = 0
var hub_auto: Dictionary = {}
var auto_orders: int = 0
var local_mined: int = 0
var power_regions: Dictionary = {}
var power_builds: int = 0
var mutation_enabled: bool = false
var adaptive_care: bool = false
var mutation_total: int = 0
var intensive_total: int = 0
var sharing_enabled: bool = false
var peer_sent: int = 0
var peer_learned: int = 0
# Transient packets delivered only at a completed power boundary.
var peer_pending: Dictionary = {}
var delivered_total: int = 0
var jobs: Array = []
var outbreak: Dictionary = OUTBREAK_START.duplicate()
var history: Array = []
var prospect_total: int = 0
var reroutes: int = 0
# Reusable transient work buffers; excluded from saves.
var child_counts = PackedInt32Array()
var child_supply = PackedFloat64Array()
var first_child = PackedInt32Array()
var next_child = PackedInt32Array()
var order_workers: Dictionary = {}
var demand_power_enabled: bool = true
var cooling_buffer = PackedFloat64Array()
var extractor_total: int = 0
var copper_drought: int = 0
# Persistent recovery state: remote logistics explores finite seeded
# deposits beyond the board, independently of frontier link power.
var recovery_active: bool = false
var recovery_wait: int = 0
var remote_rings: Array = [0,0,0]
var remote_offsets: Array = [0,0,0]
var remote_units: Array = [0,0,0]
var remote_trips: int = 0
var emergency_surveys: int = 0
var reclaimed_leaves: int = 0
var withheld_bits: int = 0
var service_total: int = 0
var diagnostic_surveys: int = 0
var growth_decision: String = "Observing frontier"
# Only actual autonomous construction starts a deployment trial.
var growth_trials: Dictionary = {}
var growth_experience: Dictionary = {}
var growth_learning_enabled: bool = false
var growth_mode: int = 0
var growth_outgoing = PackedFloat64Array()
# Transient addressed packets: at most two per processor per tick.
var signal_pending: Array[Vector2i] = []
var neural_pending: Array[Vector2i] = []
var neural_enabled: bool = true
var neural_messages: int = 0
var neural_relay_attempts: int = 0
# Independent, cyclic data-only edges. Bounded sorted peer lists.
var neural_bridges: Dictionary = {}
var neural_bridge_peers: Dictionary = {}
var neural_bridge_cooldown: Dictionary = {}
var neural_bridges_built: int = 0
var neural_bridges_pruned: int = 0
# One bounded, reversible physical-route experiment at a time.
var route_trial: Dictionary = {}
var route_cooldown: Dictionary = {}
var routes_started: int = 0
var routes_retained: int = 0
var routes_reversed: int = 0
var routes_interrupted: int = 0
var signals_ok: int = 0
var signals_failed: int = 0
var emergency_candidates: Dictionary = {}
var emergency_survey_done: bool = false
# Transient cooperative tick state; never serialized mid-tick.
var step_pending: bool = false
var step_growth: bool = true
var power_phase: int = 0
var power_cursor: int = 0
var power_adaptive: bool = true
var power_research: bool = true
var power_prospect: bool = false
# Diagnostics for the last completed power tick; not inputs to future ticks.
var power: Dictionary = {"generated": 0.0, "stored_before": 0.0, "stored_after": 0.0, "used": 0.0, "lost": 0.0, "unused": 0.0}

func _init(world_seed: int = 42) -> void:
	seed_value = world_seed
	rng.seed = world_seed
	_add(Vector2i.ZERO, -1, "core")

func _add(pos: Vector2i, parent: int, kind: String) -> void:
	var id: int = nodes.size()
	nodes.append({"id": id, "pos": pos, "parent": parent, "kind": kind, "health": 100.0,
		"heat": 20.0, "energy": 0.0, "born": tick, "work": 0, "charge": 0.0,
		"tasks": [0, 0], "completed": [0, 0], "policy": [0.0,0.0,0.0,0.0,0.0,0.0],
		"trials": [0,0,0,0,0,0], "action": 1, "retired": false,
		"infection": 0, "infection_age": 0, "isolated": false, "treatment": 0, "immunity": [0,0,0], "security_active": false, "cooling_active":false, "phenotype":0, "care_ticks":0, "care_memory":[0.0,0.0,0.0], "peer_mask":0, "signal_ok":0, "signal_failed":0, "signal_last_target":-1, "signal_last_tick":-1,"neural":[0.0,0.0,0.0],"neural_in":[0.0,0.0,0.0],"neural_gain":0.65,"neural_activity":0.0,"neural_pressure":0.0,"neural_stress":0.0,"neural_last_target":-1,"neural_last_tick":-1})
	# Inherit estimates, never the parent’s observation counts or completed work.
	if parent >= 0 and is_processor(kind) and is_processor(nodes[parent].kind):
		for i in range(6):
			if nodes[parent].trials[i] >= 3:
				nodes[id].policy[i] = nodes[parent].policy[i] * 0.75
	occupied[pos] = id
	spatial.put(pos,id)
	if kind == "hub":
		hub_stock[id] = [0,0,0,0,0,0,0]
		hub_parts[id] = {}
	radius = maxf(radius, Vector2(pos).length())

func _log(message: String) -> void:
	events.push_front("T%d  %s" % [tick, message])
	if events.size() > 30:
		events.pop_back()

static func is_processor(kind: String) -> bool:
	return kind in ["core", "processor", "processor_mk2"]

func blueprint_unlocked(kind: String) -> bool:
	return COST.has(kind) and (kind != "processor_mk2" or research.discovered_tick >= 0)

func _can_build(kind: String) -> bool:
	if not blueprint_unlocked(kind):
		return false
	var cost: Array = COST[kind]
	if bits < cost[0] + REPAIR_BITS or stock[0] < cost[1] + REPAIR_COPPER:
		return false
	for i in range(cost.size()-1):
		if stock[i] < cost[i+1]:
			return false
	return true

# Scale automatic spending reserves with the operating circuit,
# not historical IDs. Manual keeps the original emergency goals.
func _mature_reserve() -> int:
	return 0 if growth_mode == 3 else mini(MATURE_RESERVE_MAX,2*int(occupied.size()/MATURE_RESERVE_STEP))

func automatic_floor(material: int) -> int:
	var reserve: int = _mature_reserve()
	return [REPAIR_COPPER+GROWTH_RESERVE[growth_mode]+reserve,int(reserve/2),int(reserve/4)][material]

func copper_target() -> int:
	return COPPER_PRESSURE+GROWTH_RESERVE[growth_mode]+_mature_reserve()

func _basic_target(material: int) -> int:
	return [copper_target(),SILICON_PRESSURE+automatic_floor(1),ALUMINUM_PRESSURE+automatic_floor(2)][material]

func _needs_basic_materials() -> bool:
	return stock[0] <= _basic_target(0) or stock[1] <= _basic_target(1) or stock[2] <= _basic_target(2)

func recovery_goal(material: int) -> int:
	var reserve: int = _mature_reserve()
	return [copper_target()+4+int(reserve/2),RECOVERY_SILICON+automatic_floor(1)+int(reserve/4),RECOVERY_ALUMINUM+automatic_floor(2)][material]

func _critical_shortage() -> bool:
	# A reserve alone is not a usable construction budget. Mature
	# worlds refill before a single normal recipe becomes unaffordable.
	if _mature_reserve() > 0:
		return stock[0] < automatic_floor(0)+5 or stock[1] < automatic_floor(1)+4 or stock[2] < automatic_floor(2)+3
	return stock[0] <= automatic_floor(0) or stock[1] < 3 or stock[2] < 2

func _recovery_ready() -> bool:
	for material in range(3):
		if stock[material] < recovery_goal(material):
			return false
	return true

func _update_recovery() -> void:
	if recovery_active:
		if _recovery_ready():
			recovery_active = false
			recovery_wait = 0
			_log("Recovery completed: basic reserves replenished")
		return
	if _critical_shortage():
		recovery_wait = mini(RECOVERY_WAIT,recovery_wait+1)
		# A migrated mature circuit already has measured copper pressure.
		if recovery_wait >= RECOVERY_WAIT or copper_drought >= LONG_SCARCITY or _mature_reserve() >= 8:
			recovery_active = true
			_log("Resource recovery: automatic expansion paused")
	else:
		recovery_wait = maxi(0,recovery_wait-1)

# Enumerate a square perimeter outside the current circuit. A per-material
# cursor persists through saves, so repeatedly depleted sectors cannot
# trap the search. Each coordinate has only its original finite vein.
func _remote_site(ring: int, offset: int) -> Vector2i:
	var side: int = offset / (2*ring)
	var along: int = offset % (2*ring)
	match side:
		0: return Vector2i(-ring+along,-ring)
		1: return Vector2i(ring,-ring+along)
		2: return Vector2i(ring-along,ring)
		_: return Vector2i(-ring,ring-along)

func _remote_recovery(available: float) -> float:
	if not recovery_active or tick % RECOVERY_INTERVAL != 0:
		return 0.0
	var material: int = -1
	var deficit: float = 0.0
	for i in range(3):
		var goal: int = recovery_goal(i)
		var missing: float = float(goal-stock[i])/float(goal)
		if missing > deficit:
			deficit = missing
			material = i
	if material < 0:
		return 0.0
	var minimum_ring: int = maxi(3,ceili(radius)+2)
	var ring: int = maxi(minimum_ring,remote_rings[material])
	var offset: int = remote_offsets[material] if ring == remote_rings[material] else 0
	# Abstract powered logistics cost; finite extraction, no free resources.
	var energy_cost: float = 3.0+minf(2.0,float(ring)*0.025)
	var bit_cost: int = 2+mini(6,ring/32)
	if available < energy_cost or bits < REPAIR_BITS+bit_cost:
		return 0.0
	bits -= bit_cost
	remote_trips += 1
	var recovered: int = 0
	for attempt in range(RECOVERY_SCAN):
		var pos: Vector2i = _remote_site(ring,offset)
		var vein: Array = deposits.get(pos,[])
		if vein.is_empty():
			vein = _surface_vein(pos)
		if not occupied.has(pos) and not _reserved_position(pos) and vein[0] == material and vein[1] > 0:
			var amount: int = mini(RECOVERY_LOAD,mini(vein[1],recovery_goal(material)-stock[material]))
			for j in range(amount):
				if _mine(pos):
					recovered += 1
			if recovered > 0:
				remote_units[material] += recovered
				# Revisit a partially mined vein next time.
				if deposits[pos][1] > 0:
					break
		offset += 1
		if offset >= 8*ring:
			offset = 0
			ring += 1
		if recovered > 0:
			break
	remote_rings[material] = ring
	remote_offsets[material] = offset
	if recovered > 0:
		_log("Recovery expedition: +%d %s" % [recovered,MATERIALS[material]])
	return energy_cost

func _can_autobuild(kind: String) -> bool:
	if recovery_active or growth_mode == 3 or not _can_build(kind):
		return false
	var cost: Array = COST[kind]
	for i in range(3):
		if stock[i] < automatic_floor(i)+cost[i+1]:
			return false
	return true

func _pay(kind: String) -> void:
	var cost: Array = COST[kind]
	bits -= cost[0]
	for i in range(cost.size()-1):
		stock[i] -= cost[i+1]

# Raw materials are reserved at fabrication; Bits are paid at installation.
# The queue is FIFO and only its head can consume simulated power.
func _reserved_position(pos: Vector2i) -> bool:
	for job in jobs:
		if job.mode == "place" and job.pos == pos:
			return true
	return false

func free_neighbor(parent: int) -> Variant:
	if parent < 0 or parent >= nodes.size() or nodes[parent].health <= 0.0:
		return null
	for direction in DIRECTIONS:
		var pos: Vector2i = nodes[parent].pos + direction
		if not occupied.has(pos) and not _reserved_position(pos):
			return pos
	return null

func _live_hub(id: int) -> bool:
	return id > 0 and id < nodes.size() and hub_stock.has(id) and nodes[id].kind == "hub" and not nodes[id].retired and nodes[id].health > 0.0

static func _material_count(recipe: Array) -> int:
	var amount: int = 0
	for i in range(1,recipe.size()):
		amount += recipe[i]
	return amount

static func _stock_count(values: Array) -> int:
	var amount: int = 0
	for value in values:
		amount += value
	return amount

# Account for in-flight deliveries and potential refunds before reserving space.
func hub_committed(id: int) -> int:
	if not hub_stock.has(id):
		return 0
	var amount: int = _stock_count(hub_stock[id])
	for job in jobs:
		if job.worker == id and (job.mode == "supply" or (job.mode == "fabricate" and job.done == 0)):
			amount += _material_count(COST[job.kind])
		elif job.worker == id and job.mode == "return":
			amount += _stock_count(job.cargo)
	return amount

func _parts_at(source: int) -> Dictionary:
	return inventory if source == 0 else hub_parts[source]

static func _part_count(parts: Dictionary) -> int:
	var count: int = 0
	for amount in parts.values():
		count += amount
	return count

func hub_parts_committed(id: int) -> int:
	if not hub_parts.has(id):
		return 0
	var count: int = _part_count(hub_parts[id])
	for job in jobs:
		if job.source == id and job.mode in ["fabricate","place","replace","return_part"]:
			count += 1
	return count

func nearest_part_source(kind: String, pos: Vector2i) -> int:
	var best: int = 0 if inventory.get(kind,0) > 0 else -1
	var distance: int = absi(pos.x)+absi(pos.y) if best == 0 else 2147483647
	for id in hub_parts:
		if not _live_hub(id) or nodes[id].isolated or hub_parts[id].get(kind,0) <= 0:
			continue
		var delta: Vector2i = pos-nodes[id].pos
		var candidate: int = absi(delta.x)+absi(delta.y)
		if candidate < distance or (candidate == distance and (best < 0 or id < best)):
			best = id
			distance = candidate
	return best

func total_parts(kind: String) -> int:
	var count: int = inventory.get(kind,0)
	for id in hub_parts:
		count += hub_parts[id].get(kind,0)
	return count

func queue_return(hub: int) -> bool:
	if jobs.size() >= MAX_JOBS or not _live_hub(hub) or _stock_count(hub_stock[hub]) == 0:
		return false
	var cargo: Array = hub_stock[hub].duplicate()
	hub_stock[hub].fill(0)
	var pos: Vector2i = nodes[hub].pos
	jobs.append({"mode":"return","kind":"hub","worker":hub,"source":hub,"target":-1,"pos":pos,"done":0,"total":_delivery_duration(pos),"cargo":cargo})
	_log("Returning materials from hub #%d" % hub)
	return true

func queue_return_part(kind: String, hub: int) -> bool:
	if jobs.size() >= MAX_JOBS or not _live_hub(hub) or not blueprint_unlocked(kind) or hub_parts[hub].get(kind,0) <= 0:
		return false
	hub_parts[hub][kind] -= 1
	var pos: Vector2i = nodes[hub].pos
	jobs.append({"mode":"return_part","kind":kind,"worker":hub,"source":hub,"target":-1,"pos":pos,"done":0,"total":_delivery_duration(pos)})
	_log("Returning %s from hub #%d" % [kind,hub])
	return true

static func _delivery_duration(pos: Vector2i) -> int:
	return DELIVERY_BASE_TICKS + DELIVERY_TICKS_PER_CELL*(absi(pos.x)+absi(pos.y))

# Read-only order previews are also the authoritative validation used
# by actual reservations. No RNG, resource changes or job creation.
func fabrication_blocker(kind: String, worker: int = 0, quantity: int = 1) -> String:
	if not blueprint_unlocked(kind):
		return "Blueprint not unlocked"
	if quantity < 1 or quantity > MAX_JOBS:
		return "Choose a valid quantity"
	if jobs.size()+quantity > MAX_JOBS:
		return "Only %d free order slots" % (MAX_JOBS-jobs.size())
	if worker != 0 and not _live_hub(worker):
		return "Select a functioning supply hub"
	var cost: Array = COST[kind]
	var source: Array = stock if worker == 0 else hub_stock[worker]
	if worker != 0 and hub_parts_committed(worker)+quantity > HUB_PART_CAPACITY:
		return "Not enough finished-part storage at hub"
	for i in range(cost.size()-1):
		var available: int = maxi(0,source[i]-(REPAIR_COPPER if worker == 0 and i == 0 else 0))
		var needed: int = cost[i+1]*quantity
		if available < needed:
			return "Need %d more %s%s" % [needed-available,MATERIALS[i]," (repair reserve protected)" if i == 0 and worker == 0 else ""]
	return ""

func supply_blocker(kind: String, hub: int) -> String:
	if not blueprint_unlocked(kind):
		return "Blueprint not unlocked"
	if jobs.size() >= MAX_JOBS:
		return "Order queue is full"
	if not _live_hub(hub):
		return "Select a functioning supply hub"
	var cost: Array = COST[kind]
	if hub_committed(hub)+_material_count(cost) > HUB_CAPACITY:
		return "Hub material storage is full"
	for i in range(cost.size()-1):
		var available: int = maxi(0,stock[i]-(REPAIR_COPPER if i == 0 else 0))
		if available < cost[i+1]:
			return "Core needs %d more %s" % [cost[i+1]-available,MATERIALS[i]]
	return ""

func queue_supply(kind: String, hub: int) -> bool:
	if not supply_blocker(kind,hub).is_empty():
		return false
	var cost: Array = COST[kind]
	for i in range(cost.size()-1):
		stock[i] -= cost[i+1]
	var pos: Vector2i = nodes[hub].pos
	jobs.append({"mode":"supply","kind":kind,"worker":hub,"source":0,"target":-1,"pos":pos,"done":0,"total":_delivery_duration(pos)})
	_log("Supply shipment to hub #%d: %s recipe" % [hub,kind])
	return true

func queue_fabrication(kind: String, worker: int = 0, quantity: int = 1) -> bool:
	if not fabrication_blocker(kind,worker,quantity).is_empty():
		return false
	var cost: Array = COST[kind]
	var source: Array = stock if worker == 0 else hub_stock[worker]
	for i in range(cost.size()-1):
		source[i] -= cost[i+1]*quantity
	for i in range(quantity):
		jobs.append({"mode":"fabricate","kind":kind,"worker":worker,"source":worker,"target":-1,"pos":nodes[worker].pos,"done":0,"total":FABRICATE_TICKS})
	_log("Queued fabrication at #%d: %d x %s" % [worker,quantity,kind])
	return true

static func _install_duration(pos: Vector2i, origin: Vector2i = Vector2i.ZERO) -> int:
	var delta: Vector2i = pos-origin
	return INSTALL_TICKS + DISTANCE_TICKS * (absi(delta.x) + absi(delta.y))

static func _valid_install_duration(total: int, pos: Vector2i, origin: Vector2i) -> bool:
	var delta: Vector2i = pos-origin
	return total == _install_duration(pos,origin) or total == LEGACY_INSTALL_TICKS+LEGACY_DISTANCE_TICKS*(absi(delta.x)+absi(delta.y))

func installation_preview(kind: String, selected: int, replace_part: bool = false, requested_site: Variant = null) -> Dictionary:
	var result: Dictionary = {"reason":"","pos":null,"source":-1,"worker":selected,"target":-1,"total":0}
	if not blueprint_unlocked(kind):
		result.reason = "Blueprint not unlocked"
		return result
	if selected < 0 or selected >= nodes.size() or nodes[selected].retired:
		result.reason = "Select a component on the circuit"
		return result
	var worker: int = selected
	if replace_part:
		if selected == 0 or not is_processor(nodes[selected].kind) or not is_processor(kind) or nodes[selected].kind == kind:
			result.reason = "Only different processor models can be swapped"
			return result
		for job in jobs:
			if job.mode == "replace" and job.target == selected:
				result.reason = "Replacement already queued"
				return result
		result.target = selected
		worker = nodes[selected].parent
		result.pos = nodes[selected].pos
	else:
		if nodes[selected].health <= 0.0:
			result.reason = "Select a functioning installation anchor"
			return result
		var candidate = free_neighbor(selected) if requested_site == null else requested_site
		if not candidate is Vector2i or (candidate-nodes[selected].pos).length_squared() != 1 or occupied.has(candidate) or _reserved_position(candidate):
			result.reason = "Choose an empty adjacent socket"
			return result
		result.pos = candidate
	result.worker = worker
	var source: int = nearest_part_source(kind,result.pos)
	result.source = source
	if source >= 0:
		result.total = _install_duration(result.pos,nodes[source].pos)
	if jobs.size() >= MAX_JOBS:
		result.reason = "Order queue is full"
	elif source < 0:
		result.reason = "Craft a finished part first"
	elif bits < COST[kind][0]+REPAIR_BITS:
		result.reason = "Need %d more spendable Bits (repair reserve protected)" % (COST[kind][0]+REPAIR_BITS-bits)
	return result

func queue_install(kind: String, selected: int, replace_part: bool = false, requested_site: Variant = null) -> bool:
	var plan: Dictionary = installation_preview(kind,selected,replace_part,requested_site)
	if not plan.reason.is_empty():
		return false
	var source: int = plan.source
	var parts: Dictionary = _parts_at(source)
	parts[kind] -= 1
	bits -= COST[kind][0]
	jobs.append({"mode":"replace" if replace_part else "place","kind":kind,"worker":plan.worker,"source":source,"target":plan.target,"pos":plan.pos,"done":0,"total":plan.total})
	_log("Queued %s: %s" % [jobs.back().mode,kind])
	return true

func cancel_job(index: int) -> bool:
	if index < 0 or index >= jobs.size():
		return false
	var job: Dictionary = jobs[index]
	var cost: Array = COST[job.kind]
	if job.mode == "supply":
		# The shipment is atomic: no partial delivery. Cancel returns cargo
		# to the origin; energy already spent is never refunded.
		for i in range(cost.size()-1):
			stock[i] += cost[i+1]
	elif job.mode == "return":
		for i in range(MATERIALS.size()):
			hub_stock[job.worker][i] += job.cargo[i]
	elif job.mode == "return_part":
		var parts: Dictionary = _parts_at(job.source)
		parts[job.kind] = parts.get(job.kind,0)+1
	elif job.mode == "fabricate":
		# Unstarted jobs return materials to their original store.
		if job.done == 0:
			var source: Array = stock if job.worker == 0 else hub_stock[job.worker]
			for i in range(cost.size()-1):
				source[i] += cost[i+1]
	else:
		# No hardware is installed until completion, so return the reserved part.
		var parts: Dictionary = _parts_at(job.source)
		parts[job.kind] = parts.get(job.kind,0)+1
		if job.done == 0:
			bits += cost[0]
	jobs.remove_at(index)
	_log("Cancelled %s: %s" % [job.mode,job.kind])
	return true

# FIFO per worker, rather than one global head. A blocked worker cannot
# starve unrelated workers. Jobs remain in insertion order for persistence.
func first_worker_job(id: int) -> int:
	for i in range(jobs.size()):
		if jobs[i].worker == id:
			return i
	return -1

func active_workers() -> int:
	var active: Dictionary = {}
	for job in jobs:
		active[job.worker] = true
	return active.size()

func _construction_energy(id: int, remaining: float) -> float:
	if jobs.is_empty() or remaining < BUILD_ENERGY:
		return 0.0
	var index: int = first_worker_job(id)
	if index < 0:
		return 0.0
	var job: Dictionary = jobs[index]
	if job.done >= job.total:
		return 0.0
	if job.mode in ["place","replace"] and job.source > 0 and (not _live_hub(job.source) or nodes[job.source].isolated):
		return 0.0
	job.done += 1
	return BUILD_ENERGY

func _finish_construction() -> void:
	# Remove completed jobs in stable order before committing outputs.
	var ready: Array = []
	var waiting: Array = []
	for job in jobs:
		if job.done >= job.total:
			ready.append(job)
		else:
			waiting.append(job)
	jobs = waiting
	for job in ready:
		_complete_construction(job)

func _complete_construction(job: Dictionary) -> void:
	if job.mode == "supply":
		var cost: Array = COST[job.kind]
		var destination: Array = hub_stock[job.worker]
		for i in range(cost.size()-1):
			destination[i] += cost[i+1]
		delivered_total += _material_count(cost)
	elif job.mode == "return":
		for i in range(MATERIALS.size()):
			stock[i] += job.cargo[i]
		returned_total += _stock_count(job.cargo)
	elif job.mode == "return_part":
		inventory[job.kind] = inventory.get(job.kind,0)+1
		returned_parts += 1
	elif job.mode == "fabricate":
		var parts: Dictionary = _parts_at(job.source)
		parts[job.kind] = parts.get(job.kind,0)+1
	elif job.mode == "place":
		_add(job.pos,job.worker,job.kind)
	else:
		var n: Dictionary = nodes[job.target]
		# Same site and links; historical work remains, policy must relearn.
		var old_cost: Array = COST[n.kind]
		for i in range(old_cost.size()-1):
			stock[i] += int(floor(float(old_cost[i+1]) * 0.5 * n.health / 100.0))
		_clear_infection(n,false)
		n.immunity = [0,0,0]
		n.care_memory = [0.0,0.0,0.0]
		n.peer_mask = 0
		n.security_active = false
		_reset_neural(n)
		n.kind = job.kind
		n.health = 100.0
		n.heat = 20.0
		n.energy = 0.0
		n.tasks = [0,0]
		n.policy = [0.0,0.0,0.0,0.0,0.0,0.0]
		n.trials = [0,0,0,0,0,0]
		n.action = 1
	_log("Completed %s: %s" % [job.mode,job.kind])

# Explicit per-hub opt-in. Never spend central emergency copper, and
# reserve two global queue slots for manual orders. At most one auto
# order per interval, with rotating hub preference for fairness.
func set_hub_auto(id: int, kind: String) -> bool:
	if not hub_stock.has(id):
		return false
	if kind.is_empty():
		hub_auto.erase(id)
		return true
	if not blueprint_unlocked(kind) or not _live_hub(id):
		return false
	hub_auto[id] = kind
	return true

func _auto_logistics() -> void:
	if hub_auto.is_empty() or jobs.size() >= MAX_JOBS-2:
		return
	var ids: Array = hub_auto.keys()
	ids.sort()
	var start: int = int(tick/AUTO_INTERVAL)%ids.size()
	for offset in range(ids.size()):
		var id: int = ids[(start+offset)%ids.size()]
		if not _live_hub(id) or nodes[id].isolated or nodes[id].energy < BUILD_ENERGY or first_worker_job(id) >= 0:
			continue
		var kind: String = hub_auto[id]
		if hub_parts[id].get(kind,0) >= AUTO_STOCK_TARGET or hub_parts_committed(id) >= HUB_PART_CAPACITY:
			continue
		if queue_fabrication(kind,id):
			auto_orders += 1
			return
		# Replenish one full recipe, only when a complete recipe is missing
		# and extra central copper remains beyond the ordinary reserve.
		if stock[0] >= COST[kind][1]+maxi(REPAIR_COPPER+AUTO_COPPER_BUFFER,automatic_floor(0)) and stock[1] >= COST[kind][2]+automatic_floor(1) and stock[2] >= COST[kind][3]+automatic_floor(2) and queue_supply(kind,id):
			auto_orders += 1
			return

func _surface_vein(pos: Vector2i) -> Array:
	var local = RandomNumberGenerator.new()
	local.seed = hash([seed_value, pos.x, pos.y])
	return [local.randi_range(0,2), local.randi_range(2,12)]

# Adjacent exploration only; never generate extra material at exhausted sites.
# Select an available vein of the scarcest basic material without using the
# simulation RNG. This is a preliminary resource-aware prospecting heuristic.
func _prospect(n: Dictionary, extended: bool = false, demand_only: bool = false) -> bool:
	var chosen: Variant = null
	var best_stock: int = 2147483647
	var best_need: float = -INF
	var directions: Array = DIRECTIONS + EXTRACTOR_RANGE if extended else DIRECTIONS
	for direction in directions:
		var pos: Vector2i = n.pos + direction
		if occupied.has(pos) or _reserved_position(pos):
			continue
		var vein: Array = deposits.get(pos,[])
		if vein.is_empty():
			vein = _surface_vein(pos)
		if vein[1] <= 0:
			continue
		var material: int = vein[0]
		if demand_only:
			var target: int = _basic_target(material)
			if stock[material] > target:
				continue
			# Compare relative stock deficits rather than raw counts.
			# Copper receives a small tie preference during construction pressure.
			var need: float = float(target-stock[material])/float(target)
			need += 0.1 if material == 0 else 0.0
			if need > best_need:
				best_need = need
				chosen = pos
		elif stock[material] < best_stock:
			best_stock = stock[material]
			chosen = pos
	if chosen == null or not _mine(chosen):
		return false
	prospect_total += 1
	if extended:
		extractor_total += 1
	return true

# An extractor may survey beyond its normal reach when local copper
# runs out. All recovered material comes from a finite seeded deposit.
func _survey_copper(n: Dictionary, specialized: bool = true, radius_limit: int = SURVEY_RADIUS) -> bool:
	for distance in range(3,mini(radius_limit,LONG_SURVEY_RADIUS)+1):
		for dx in range(-distance,distance+1):
			var dy: int = distance-absi(dx)
			for sign_y in [-1,1] if dy > 0 else [1]:
				var pos: Vector2i = n.pos+Vector2i(dx,dy*sign_y)
				if occupied.has(pos) or _reserved_position(pos):
					continue
				var vein: Array = deposits.get(pos,[])
				if vein.is_empty():
					vein = _surface_vein(pos)
				if vein[0] != 0 or vein[1] <= 0:
					continue
				_mine(pos)
				prospect_total += 1
				if specialized:
					extractor_total += 1
				return true
	return false

func _mine(pos: Vector2i, hub: int = -1) -> bool:
	# Mature circuits revisit exhausted sites often. Skip allocation,
	# warehouse accounting and deposit generation on known empty sites.
	var surface: Array = deposits.get(pos,[])
	if not surface.is_empty() and surface[1] == 0:
		var deep_site: Array = deep_deposits.get(pos,[])
		if not deep_site.is_empty() and deep_site[1] == 0:
			return false
	var local_store: bool = hub_stock.has(hub) and hub_auto.has(hub) and hub_committed(hub) < HUB_CAPACITY
	var destination: Array = hub_stock[hub] if local_store else stock
	# Stable, finite deposits sampled only when a location is reached.
	if not deposits.has(pos):
		deposits[pos] = _surface_vein(pos)
		deposit_spatial.put(pos,0)
	var deposit: Array = deposits[pos]
	if deposit[1] > 0:
		deposit[1] -= 1
		destination[deposit[0]] += 1
		if local_store:
			local_mined += 1
		return true
	# A separate seeded deeper vein preserves existing surface deposits and IDs.
	if not deep_deposits.has(pos):
		var local = RandomNumberGenerator.new()
		local.seed = hash([seed_value, pos.x, pos.y, "deep"])
		deep_deposits[pos] = [local.randi_range(3,6),local.randi_range(2,8)]
		_log("Discovered %s deposit at %s" % [MATERIALS[deep_deposits[pos][0]],str(pos)])
	var deep: Array = deep_deposits[pos]
	if deep[1] > 0:
		deep[1] -= 1
		destination[deep[0]] += 1
		if local_store:
			local_mined += 1
		return true
	return false

# Each processing chip learns an action value for cool and hot contexts.
# Task queues model diagnostic and signal verification demand; this is not
# arbitrary host CPU work, and no work reward is paid without a queued task.
func _action_cost(n: Dictionary, action: int) -> float:
	if n.kind == "processor_mk2" and action == 1:
		return MK2_COST
	return ACTION_COST[action]

func _choose_action(n: Dictionary, remaining: float, adaptive: bool = true) -> int:
	var context: int = 3 if n.heat >= 38.0 else 0
	var demand: int = n.tasks[0] + n.tasks[1]
	var efficient: bool = remaining >= _action_cost(n,1) and demand >= 1
	var burst: bool = remaining >= ACTION_COST[2] and demand >= 2
	if n.kind == "core" or not adaptive:
		return 1 if efficient else 0
	# Feasible action order and RNG consumption are unchanged.
	if rng.randf() < 0.12:
		var index: int = rng.randi_range(0,int(efficient)+int(burst))
		if index == 0:
			return 0
		return 1 if efficient and index == 1 else 2
	var best: int = 1 if efficient else 0
	# Neural signals bias feasible actions only; local measured values
	# remain the primary policy. Distress inhibits expensive bursts.
	var impulse: float = 0.0
	if neural_enabled:
		impulse = 0.2*n.neural[0]+0.20*n.neural[1]-0.45*n.neural[2]-0.25*n.neural_stress
	var best_score: float = n.policy[context+best]+impulse*float(best)
	if n.policy[context] > best_score:
		best = 0
		best_score = n.policy[context]
	if efficient and n.policy[context+1]+impulse > best_score:
		best = 1
		best_score = n.policy[context+1]+impulse
	if burst and n.policy[context+2]+2.0*impulse > best_score:
		best = 2
	return best

func _learn(n: Dictionary, context: int, action: int, completed: int, cost: float, before_heat: float) -> void:
	if n.kind == "core":
		return
	# Local reward balances completed tasks, energy and thermal stress.
	var penalty: float = maxf(0.0, n.heat - 38.0) * (0.12 if context == 3 else 0.06)
	var reward: float = float(completed) - cost * 0.4 - penalty - maxf(0.0,n.heat-before_heat)*0.15
	var index: int = context + action
	n.trials[index] += 1
	n.policy[index] = lerpf(n.policy[index], reward, 0.15)

# Teaching is restricted to clean, healthy, directly linked compatible
# processors. Recipient observation counts are never copied.
func _can_teach(n: Dictionary) -> bool:
	return n.kind in ["processor","processor_mk2"] and not n.retired and n.health > 0.0 and n.infection == 0 and not n.isolated

func _share_experience(n: Dictionary, remaining: float) -> float:
	if not sharing_enabled or remaining < SHARE_ENERGY or (tick+n.id)%SHARE_INTERVAL != 0 or peer_pending.size() >= SHARE_MAX_PACKETS or not _can_teach(n):
		return 0.0
	var best_id: int = -1
	var best_slot: int = -1
	var best_trials: int = SHARE_MIN_TRIALS-1
	for direction in DIRECTIONS:
		var id: int = occupied.get(n.pos+direction,-1)
		if id < 0 or peer_pending.has(id):
			continue
		var learner: Dictionary = nodes[id]
		if learner.kind != n.kind or not _can_teach(learner) or (learner.parent != n.id and n.parent != id):
			continue
		for slot in range(6):
			if learner.trials[slot] >= 3 or (learner.peer_mask & (1 << slot)) != 0:
				continue
			if n.trials[slot] > best_trials:
				best_id = id
				best_slot = slot
				best_trials = n.trials[slot]
	if best_id < 0:
		return 0.0
	peer_pending[best_id] = {"sender":n.id,"slot":best_slot,"value":n.policy[best_slot]}
	peer_sent += 1
	return SHARE_ENERGY

func _deliver_experience() -> void:
	for id in peer_pending:
		var packet: Dictionary = peer_pending[id]
		var learner: Dictionary = nodes[id]
		var mentor: Dictionary = nodes[packet.sender]
		var slot: int = packet.slot
		if not _can_teach(learner) or not _can_teach(mentor) or learner.energy < 0.1 or learner.trials[slot] >= 3 or (learner.peer_mask & (1 << slot)) != 0:
			continue
		# A discounted prior, not a new observation or completed work.
		learner.policy[slot] = lerpf(learner.policy[slot],packet.value,SHARE_WEIGHT)
		learner.peer_mask = learner.peer_mask | (1 << slot)
		peer_learned += 1
	peer_pending.clear()

# A signal is addressed to a real neighboring component on an active
# parent-child link. Rotate direction priority without consuming RNG.
func _reset_neural(n: Dictionary) -> void:
	n.neural = [0.0,0.0,0.0]
	n.neural_in = [0.0,0.0,0.0]
	n.neural_gain = 0.65
	n.neural_activity = 0.0
	n.neural_pressure = 0.0
	n.neural_stress = 0.0
	n.neural_last_target = -1
	n.neural_last_tick = -1

func set_neural_enabled(enabled: bool) -> void:
	if step_pending or neural_enabled == enabled:
		return
	if not enabled and not route_trial.is_empty():
		_end_route_trial("interrupted")
	neural_enabled = enabled
	# No stale pulses when returning from a control experiment.
	for n in nodes:
		_reset_neural(n)
	for record in neural_bridges.values():
		record.since = tick
		record.attempts = 0
		record.delivered = 0
		record.utility = 0.0

func _neural_integrate(n: Dictionary) -> void:
	if not neural_enabled or n.retired or n.health <= 0.0:
		return
	var activity: float = n.neural_activity
	# Local demand reflects actual minimum operating supply, not just
	# arbitrary absolute power; a queued processor can need more.
	var minimum: float = maxf(0.35,_minimum_growth_supply(n.kind)) if n.kind != "core" else 1.0
	var demand: float = clampf(1.0-n.energy/minimum,0.0,1.0)
	if is_processor(n.kind):
		demand = maxf(demand,float(n.tasks[0]+n.tasks[1])/float(2*TASK_CAP))
	if order_workers.has(n.id):
		demand = maxf(demand,0.8)
	var alarm: float = maxf(clampf((n.heat-38.0)/15.0,0.0,1.0),1.0-n.health/100.0)
	if n.infection > 0:
		alarm = 1.0
	var incoming: Array = n.neural_in
	var activation: Array = n.neural
	# Quarantine may start between delivery and next-tick integration.
	if n.isolated:
		incoming[0] = 0.0
		incoming[1] = 0.0
		incoming[2] = 0.0
	# Adapt receiver sensitivity to whether received demand predicts
	# the receiver's own observed workload. This is a local heuristic,
	# not backpropagation or a claim of general intelligence.
	if not n.isolated and incoming[1] > 0.01:
		var aligned: float = clampf(1.0-absf(incoming[1]-demand),NEURAL_GAIN_MIN,NEURAL_GAIN_MAX)
		n.neural_gain = lerpf(n.neural_gain,aligned,0.02)
	# Slow homeostatic memory distinguishes persistent need from a
	# momentary fluctuation. Received demand remains attenuated, and
	# healthy local conditions allow the memory to decay.
	n.neural_pressure = lerpf(n.neural_pressure,demand,1.0-NEURAL_PRESSURE_MEMORY)
	n.neural_stress = lerpf(n.neural_stress,alarm,1.0-NEURAL_STRESS_MEMORY)
	var regional_need: float = incoming[1]*n.neural_gain
	activation[0] = lerpf(activation[0],maxf(activity,incoming[0]*n.neural_gain),1.0-NEURAL_MEMORY)
	var demand_target: float = maxf(maxf(demand,n.neural_pressure*0.8),regional_need)
	# Fast rise, slower release: a single paid pulse remains long
	# enough for the next staggered relay. Attenuation still prevents
	# a signal with no continuing source from sustaining itself.
	activation[1] = lerpf(activation[1],demand_target,0.5 if demand_target > activation[1] else 0.16)
	activation[2] = lerpf(activation[2],maxf(maxf(alarm,n.neural_stress*0.8),incoming[2]*n.neural_gain),1.0-NEURAL_MEMORY)
	incoming[0] = 0.0
	incoming[1] = 0.0
	incoming[2] = 0.0

func _bridge_key(a: int, b: int) -> Vector2i:
	return Vector2i(mini(a,b),maxi(a,b))

func _bridge_eligible(a: Dictionary, b: Dictionary) -> bool:
	return a.id != b.id and not a.retired and not b.retired and a.health > 0.0 and b.health > 0.0 and a.parent != b.id and b.parent != a.id and (a.pos-b.pos).length_squared() == 1

func _bridge_usable(a: Dictionary, b: Dictionary) -> bool:
	return _bridge_eligible(a,b) and not a.isolated and not b.isolated and a.energy >= SIGNAL_MIN_POWER and b.energy >= SIGNAL_MIN_POWER

func _bridge_degree(id: int) -> int:
	return neural_bridge_peers.get(id,[]).size()

func _bridge_exists(a: int, b: int) -> bool:
	return b in neural_bridge_peers.get(a,[])

func _bridge_add_peer(index: Dictionary, a: int, b: int) -> void:
	var peers: Array = index.get(a,[])
	peers.append(b)
	peers.sort()
	index[a] = peers

func _bridge_remove_peer(a: int, b: int) -> void:
	var peers: Array = neural_bridge_peers.get(a,[])
	peers.erase(b)
	if peers.is_empty():
		neural_bridge_peers.erase(a)
	else:
		neural_bridge_peers[a] = peers

func _build_bridge(a: int, b: int) -> bool:
	if not neural_enabled or recovery_active or growth_mode == 3 or a < 0 or b < 0 or a >= nodes.size() or b >= nodes.size() or neural_bridges.size() >= BRIDGE_CAP or _bridge_degree(a) >= BRIDGE_DEGREE or _bridge_degree(b) >= BRIDGE_DEGREE or _bridge_exists(a,b):
		return false
	var key: Vector2i = _bridge_key(a,b)
	# Preserve both physical route alternatives during a trial.
	if not route_trial.is_empty() and (key == _bridge_key(route_trial.id,route_trial.old) or key == _bridge_key(route_trial.id,route_trial.candidate)):
		return false
	if neural_bridge_cooldown.get(key,0) > tick or not _bridge_usable(nodes[a],nodes[b]) or nodes[a].infection != 0 or nodes[b].infection != 0:
		return false
	if bits < REPAIR_BITS+BRIDGE_BITS or stock[0] < automatic_floor(0)+BRIDGE_COPPER:
		return false
	bits -= BRIDGE_BITS
	stock[0] -= BRIDGE_COPPER
	neural_bridges[key] = {"since":tick,"attempts":0,"delivered":0,"utility":0.0,"weight":0.6,"windows":0}
	_bridge_add_peer(neural_bridge_peers,a,b)
	_bridge_add_peer(neural_bridge_peers,b,a)
	neural_bridges_built += 1
	_log("Neural sprout #%d ↔ #%d" % [a,b])
	return true

func _prune_bridge(key: Vector2i) -> void:
	neural_bridges.erase(key)
	_bridge_remove_peer(key.x,key.y)
	_bridge_remove_peer(key.y,key.x)
	# Bound saved rejected-pair history even if a mass failure prunes
	# many paths at once. Drop the earliest expiring entry first.
	if neural_bridge_cooldown.size() >= BRIDGE_COOLDOWN_CAP and not neural_bridge_cooldown.has(key):
		var oldest = neural_bridge_cooldown.keys()[0]
		for rejected in neural_bridge_cooldown:
			if neural_bridge_cooldown[rejected] < neural_bridge_cooldown[oldest]:
				oldest = rejected
		neural_bridge_cooldown.erase(oldest)
	neural_bridge_cooldown[key] = tick+BRIDGE_RETRY
	neural_bridges_pruned += 1
	_log("Neural path pruned #%d ↔ #%d" % [key.x,key.y])

func _adapt_bridges(allow_growth: bool) -> void:
	if not neural_enabled:
		return
	# Evaluate observed traffic even during resource recovery, but do
	# not construct new paths in manual mode or with protected copper.
	for key in neural_bridges.keys():
		var record: Dictionary = neural_bridges[key]
		if not _bridge_eligible(nodes[key.x],nodes[key.y]):
			_prune_bridge(key)
			continue
		if tick-record.since < BRIDGE_WINDOW:
			continue
		var utility: float = record.utility/float(maxi(1,record.attempts))
		var reliability: float = float(record.delivered)/float(maxi(1,record.attempts))
		if record.attempts < 4 or reliability < 0.5 or utility < 0.025:
			_prune_bridge(key)
			continue
		record.weight = clampf(lerpf(record.weight,0.4+utility*2.0,0.35),0.35,1.0)
		record.windows += 1
		record.since = tick
		record.attempts = 0
		record.delivered = 0
		record.utility = 0.0
	if tick % BRIDGE_INTERVAL != 0:
		return
	for key in neural_bridge_cooldown.keys():
		if neural_bridge_cooldown[key] <= tick:
			neural_bridge_cooldown.erase(key)
	if not allow_growth or recovery_active or growth_mode == 3 or neural_bridges.size() >= mini(BRIDGE_CAP,maxi(1,nodes.size()/5)) or stock[0] < automatic_floor(0)+BRIDGE_COPPER or bits < REPAIR_BITS+BRIDGE_BITS:
		return
	var start: int = posmod(floori(float(tick)/BRIDGE_INTERVAL)*17,nodes.size())
	var best_a: int = -1
	var best_b: int = -1
	var best_score: float = 0.05
	for offset in range(mini(48,nodes.size())):
		var a: Dictionary = nodes[(start+offset)%nodes.size()]
		if a.retired or a.health <= 0.0 or a.isolated or a.infection != 0 or a.energy < SIGNAL_MIN_POWER or _bridge_degree(a.id) >= BRIDGE_DEGREE:
			continue
		for direction in DIRECTIONS:
			var id: int = occupied.get(a.pos+direction,-1)
			if id < 0 or _bridge_degree(id) >= BRIDGE_DEGREE or _bridge_exists(a.id,id):
				continue
			var b: Dictionary = nodes[id]
			if b.infection != 0 or not _bridge_usable(a,b) or neural_bridge_cooldown.get(_bridge_key(a.id,id),0) > tick:
				continue
			# Seek complementary activity and needs, not random wiring.
			var score: float = absf(a.neural[0]-b.neural[0])*0.5+absf(a.neural[1]-b.neural[1])+absf(a.neural[2]-b.neural[2])
			if score > best_score:
				best_score = score
				best_a = a.id
				best_b = id
	if best_a >= 0:
		_build_bridge(best_a,best_b)

func _neural_deliver(sender: Dictionary, target: Dictionary) -> void:
	if not neural_enabled or sender.health <= 0.0 or target.health <= 0.0 or sender.retired or target.retired or sender.isolated or target.isolated or sender.energy < SIGNAL_MIN_POWER or target.energy < SIGNAL_MIN_POWER:
		return
	var lateral: bool = target.parent != sender.id and sender.parent != target.id
	var record: Dictionary = {}
	if lateral:
		if not _bridge_exists(sender.id,target.id) or not _bridge_usable(sender,target):
			return
		record = neural_bridges[_bridge_key(sender.id,target.id)]
		record.delivered += 1
		# Credit only incremental information beyond the receiver's
		# current inbox/local activation. Distress/need outweigh activity.
		var novelty: float = 0.0
		for channel in range(3):
			var payload: float = sender.neural[channel]*record.weight
			novelty = maxf(novelty,maxf(0.0,payload-maxf(target.neural_in[channel],target.neural[channel]*0.75))*(0.5 if channel == 0 else 1.0))
		record.utility += novelty
	# All deliveries occur after the power pass. Inbox max-pooling is
	# order independent, bounded and cannot cascade in the same tick.
	for channel in range(3):
		target.neural_in[channel] = maxf(target.neural_in[channel],sender.neural[channel]*(record.weight if lateral else 1.0))
	sender.neural_last_target = target.id
	sender.neural_last_tick = tick
	neural_messages += 1

func _neural_relay(n: Dictionary, remaining: float, children: int) -> float:
	if not neural_enabled or n.isolated or (tick+n.id)%NEURAL_RELAY_INTERVAL != 0:
		return 0.0
	var peers: Array = neural_bridge_peers.get(n.id,[])
	if is_processor(n.kind) and peers.is_empty():
		return 0.0
	if remaining < NEURAL_RELAY_ENERGY+float(children)*GROWTH_MIN_LINK/LINK_EFFICIENCY or maxf(n.neural[0],maxf(n.neural[1],n.neural[2])) < 0.05:
		return 0.0
	var target: int = -1
	var window: int = floori(float(tick+n.id)/NEURAL_RELAY_INTERVAL)
	# Processors use their extra relay for lateral paths. Support
	# chips alternate lateral and tree communication. Divide the
	# support window by two so two peers cannot alias the cadence.
	if not peers.is_empty() and (is_processor(n.kind) or window%2 == 0):
		var start: int = posmod(window if is_processor(n.kind) else floori(float(window)/2.0),peers.size())
		for offset in range(peers.size()):
			var peer: int = peers[(start+offset)%peers.size()]
			if _bridge_usable(n,nodes[peer]):
				target = peer
				neural_bridges[_bridge_key(n.id,target)].attempts += 1
				break
	if target < 0 and not is_processor(n.kind):
		target = _neural_relay_target(n)
	if target < 0:
		return 0.0
	neural_pending.append(Vector2i(n.id,target))
	neural_relay_attempts += 1
	return NEURAL_RELAY_ENERGY

func _neural_relay_target(n: Dictionary) -> int:
	# Relay ticks are eight apart; tick modulo four alone always
	# selects the same direction. Rotate by relay window instead.
	var window: int = floori(float(tick+n.id)/NEURAL_RELAY_INTERVAL)
	# Periodic upstream request helps a persistently strained region
	# notify its supplier without replacing the normal rotation.
	if n.parent >= 0 and window%4 == 1 and n.neural_pressure > 0.55 and not nodes[n.parent].isolated and nodes[n.parent].health > 0.0 and not nodes[n.parent].retired:
		return n.parent
	# With lateral peers, ordinary tree relay normally runs on odd
	# windows. Divide by two to avoid repeating two of four directions.
	var start: int = posmod(floori(float(window)/2.0) if _bridge_degree(n.id) > 0 else window,4)
	for offset in range(4):
		var id: int = occupied.get(n.pos+DIRECTIONS[(start+offset)%4],-1)
		if id < 0:
			continue
		var peer: Dictionary = nodes[id]
		if peer.health > 0.0 and not peer.retired and not peer.isolated and (peer.parent == n.id or n.parent == id):
			return id
	return -1

func neural_recent(from_id: int, to_id: int) -> bool:
	var n: Dictionary = nodes[from_id]
	var peer: Dictionary = nodes[to_id]
	return neural_enabled and n.neural_last_target == to_id and n.neural_last_tick >= 0 and tick-n.neural_last_tick <= 2 and not n.retired and n.health > 0.0 and not n.isolated and not peer.retired and peer.health > 0.0 and not peer.isolated and (peer.parent == from_id or n.parent == to_id or (_bridge_exists(from_id,to_id) and _bridge_eligible(n,peer)))

func _signal_target(n: Dictionary) -> int:
	# A paid processor packet periodically carries persistent need
	# upstream, allowing demand waves to influence earlier branches.
	if neural_enabled and n.parent >= 0 and (tick+n.id)%4 == 0 and n.neural_pressure > 0.55 and not nodes[n.parent].isolated and not nodes[n.parent].retired and nodes[n.parent].health > 0.0:
		return n.parent
	var start: int = posmod(tick+n.id,4)
	for offset in range(4):
		var id: int = occupied.get(n.pos+DIRECTIONS[(start+offset)%4],-1)
		if id < 0:
			continue
		var peer: Dictionary = nodes[id]
		if peer.health > 0.0 and not peer.retired and (peer.parent == n.id or n.parent == id):
			return id
	return -1

func _queue_tasks(n: Dictionary, _live_children: int) -> int:
	if (tick + int(n.id)) % 3 == 0:
		n.tasks[0] = mini(TASK_CAP, n.tasks[0] + 1)
	var target: int = _signal_target(n)
	if target >= 0:
		n.tasks[1] = mini(TASK_CAP, n.tasks[1] + 1)
	return target

# The originating task pays the normal processing energy. Delivery
# occurs after all nodes have executed, so earlier IDs cannot receive
# privileged results. The modeled receiver acknowledgement is passive.
func _resolve_signal(packet: Vector2i) -> void:
	var sender: Dictionary = nodes[packet.x]
	var accepted: bool = false
	if packet.y >= 0:
		var target: Dictionary = nodes[packet.y]
		accepted = sender.health > 0.0 and not sender.retired and not sender.isolated and sender.energy >= SIGNAL_MIN_POWER and target.health > 0.0 and not target.retired and not target.isolated and target.energy >= SIGNAL_MIN_POWER and (target.parent == sender.id or sender.parent == target.id)
	if accepted:
		sender.signal_ok += 1
		sender.signal_last_target = packet.y
		sender.signal_last_tick = tick
		signals_ok += 1
		if neural_enabled:
			_neural_deliver(sender,nodes[packet.y])
	else:
		sender.signal_failed += 1
		signals_failed += 1

func signal_recent(from_id: int, to_id: int) -> bool:
	var n: Dictionary = nodes[from_id]
	return n.signal_last_target == to_id and n.signal_last_tick >= 0 and tick-n.signal_last_tick <= 2

func signal_reliability(n: Dictionary) -> float:
	var attempts: int = n.signal_ok+n.signal_failed
	return float(n.signal_ok)/float(attempts) if attempts > 0 else 0.0

# Treasury target bounds new issuance, never confiscates existing
# balances. Completed jobs remain useful work even without a Bit reward.
func treasury_target() -> int:
	return TREASURY_BASE+TREASURY_PER_CHIP*occupied.size()

# A completed diagnostic can map one adjacent surface site, without
# collecting ore. Mapping uses the task's already-paid processor energy.
# Only autonomous/live ticks request surveys; isolated benchmarks do not.
func _diagnostic_survey(n: Dictionary) -> void:
	if not power_prospect or (tick+n.id)%DIAGNOSTIC_SCAN_INTERVAL != 0:
		return
	var start: int = posmod(int(tick/DIAGNOSTIC_SCAN_INTERVAL)+n.id,4)
	for offset in range(4):
		var pos: Vector2i = n.pos+DIRECTIONS[(start+offset)%4]
		if occupied.has(pos) or deposits.has(pos):
			continue
		deposits[pos] = _surface_vein(pos)
		deposit_spatial.put(pos,0)
		diagnostic_surveys += 1
		return

func _complete_tasks(n: Dictionary, capacity: int, signal_target: int = -2) -> int:
	var done: int = 0
	for i in range(capacity):
		var kind: int = 0 if n.tasks[0] > 0 else 1
		if n.tasks[kind] <= 0:
			break
		n.tasks[kind] -= 1
		n.completed[kind] += 1
		if kind == 0:
			_diagnostic_survey(n)
		elif power_phase == 2:
			# The same node cannot alter links between queueing and
			# completing tasks, so reuse its exact live target.
			if signal_target == -2:
				signal_target = _signal_target(n)
			signal_pending.append(Vector2i(n.id,signal_target))
		done += 1
	n.work += done
	work_total += done
	var issued: int = mini(done,maxi(0,treasury_target()-bits))
	bits += issued
	withheld_bits += done-issued
	return done

# A bounded, predefined design experiment: standard and prototype efficient
# actions have equal task capacity. Only actual completed cool-context jobs
# count, and only the prototype's modeled energy consumption is different.
func _record_trial(n: Dictionary, experimental: bool, energy: float) -> void:
	if research.discovered_tick >= 0:
		return
	if experimental:
		research.trial_samples += 1
		research.trial_energy += energy
	else:
		research.standard_samples += 1
		research.standard_energy += energy
	if research.standard_samples >= RESEARCH_SAMPLES and research.trial_samples >= RESEARCH_SAMPLES:
		var standard: float = research.standard_energy / float(research.standard_samples)
		var trial: float = research.trial_energy / float(research.trial_samples)
		if trial < standard * 0.90:
			research.inventor = n.id
			research.discovered_tick = tick
			_log("Discovered efficient processor MK II (%.1f%% energy saving)" % [100.0 * (1.0-trial/standard)])

# Fictional infections are integer states on simulated components only.
# No executable payloads, external networking or host interaction.
func infected_count() -> int:
	var count: int = 0
	for n in nodes:
		if not n.retired and n.infection > 0:
			count += 1
	return count

func _infect(id: int, strain: int, phenotype: int = 0) -> bool:
	if id < 0 or id >= nodes.size() or strain < 1 or strain >= INFECTION_NAMES.size() or phenotype < 0 or phenotype >= PHENOTYPE_NAMES.size():
		return false
	var n: Dictionary = nodes[id]
	if n.retired or n.health <= 0.0 or n.infection != 0:
		return false
	if outbreak.started < 0:
		outbreak.started = tick
		outbreak.peak = 0
		outbreak.outbreaks += 1
	n.infection = strain
	n.phenotype = phenotype
	n.care_ticks = 0
	n.security_active = false
	n.infection_age = 0
	n.isolated = false
	n.treatment = 0
	outbreak.cases += 1
	return true

func inject_infection(id: int, strain: int) -> bool:
	if not _infect(id,strain):
		return false
	_log("Experiment: %s infection at #%d" % [INFECTION_NAMES[strain],id])
	outbreak.peak = maxi(outbreak.peak,infected_count())
	return true

func _clear_infection(n: Dictionary, recovered: bool) -> void:
	if n.infection > 0 and recovered:
		var slot: int = n.infection-1
		n.immunity[slot] = mini(3,n.immunity[slot]+1)
		# Store measured quarantine time, not fabricated success. Retain
		# experience even while adaptive care is disabled for comparison.
		var observed: float = float(n.care_ticks)
		var prior: float = n.care_memory[slot]
		n.care_memory[slot] = observed if prior == 0.0 else lerpf(prior,observed,0.25)
		outbreak.recovered += 1
		_log("Recovered #%d; %s memory %d" % [n.id,INFECTION_NAMES[n.infection],n.immunity[slot]])
	n.infection = 0
	n.infection_age = 0
	n.isolated = false
	n.treatment = 0
	n.phenotype = 0
	n.care_ticks = 0

static func treatment_target(phenotype: int) -> int:
	return PHENOTYPE_WORK[phenotype]

# Random bounded fictional phenotype variation; neither host code nor
# transmission probability is modified by the phenotype.
func _child_phenotype(parent: int) -> int:
	if not mutation_enabled or rng.randf() >= MUTATION_CHANCE:
		return parent
	# Select one of the other two workload variants.
	return (parent+rng.randi_range(1,PHENOTYPE_NAMES.size()-1))%PHENOTYPE_NAMES.size()

func security_coverage() -> Dictionary:
	var coverage: Dictionary = {}
	for n in nodes:
		if n.kind == "security" and n.security_active and not n.retired and n.health > 0.0 and n.infection == 0:
			coverage[n.id] = true
			coverage[n.parent] = true
	return coverage

func _infection_tick(defense: bool = true) -> void:
	if outbreak.started < 0:
		return
	var coverage: Dictionary = security_coverage() if defense else {}
	for n in nodes:
		if n.infection == 0:
			continue
		if n.retired or n.health <= 0.0:
			_clear_infection(n,false)
			continue
		n.infection_age += 1
		# Previously recovered strains are recognized sooner on that component.
		var delay: int = maxi(2,7-2*int(n.immunity[n.infection-1])-(2 if coverage.has(n.id) else 0))
		if defense and not n.isolated and n.infection_age >= delay:
			n.isolated = true
			outbreak.detected += 1
			_log("Quarantined #%d (%s)" % [n.id,INFECTION_NAMES[n.infection]])
	if tick % 3 == 0:
		# Capture candidates before applying: no same-tick cascade.
		var pending: Dictionary = {}
		for n in nodes:
			if n.retired or n.health <= 0.0 or n.parent < 0:
				continue
			var p: Dictionary = nodes[n.parent]
			if p.retired or p.health <= 0.0 or n.isolated or p.isolated:
				continue
			var source: Dictionary
			var target: Dictionary
			if n.infection > 0 and p.infection == 0:
				source = n
				target = p
			elif p.infection > 0 and n.infection == 0:
				source = p
				target = n
			else:
				continue
			if pending.has(target.id):
				continue
			var chance: float = 0.50 / (1.0 + float(target.immunity[source.infection-1]))
			if coverage.has(target.id):
				chance *= 0.5
			if rng.randf() < chance:
				var phenotype: int = _child_phenotype(source.phenotype)
				pending[target.id] = [source.infection,phenotype,source.phenotype]
		for id in pending:
			var child: Array = pending[id]
			if _infect(id,child[0],child[1]) and child[1] != child[2]:
				mutation_total += 1
				_log("Simulated variation at #%d: %s" % [id,PHENOTYPE_NAMES[child[1]]])
	outbreak.peak = maxi(outbreak.peak,infected_count())

func _outbreak_finish() -> void:
	if outbreak.started >= 0 and infected_count() == 0:
		outbreak.last_duration = tick-outbreak.started
		outbreak.last_peak = outbreak.peak
		outbreak.started = -1
		_log("Outbreak ended: %d ticks, peak %d" % [outbreak.last_duration,outbreak.last_peak])

# Abstract ambient energy cycle. Independent of upstream power and RNG;
# phase varies deterministically by coordinate, never by real wall time.
func generator_output(pos: Vector2i) -> float:
	var phase: int = posmod(tick+3*pos.x+5*pos.y,GENERATOR_PERIOD)
	return GENERATOR_POWER if phase < GENERATOR_ON else 0.0

static func storage_capacity(kind: String) -> float:
	match kind:
		"capacitor": return 8.0
		"battery": return BATTERY_CAPACITY
	return 0.0

# Incoming surplus charges the battery before ordinary work. During a
# shortage it discharges into its own local bus, not an upstream link.
# Both conversion directions account for losses in the same energy ledger.
func _battery_exchange(n: Dictionary, remaining: float) -> Array:
	var loss: float = 0.0
	if remaining > BATTERY_SURPLUS:
		var input: float = minf(BATTERY_CHARGE_RATE,minf(remaining-BATTERY_SURPLUS,maxf(0.0,BATTERY_CAPACITY-n.charge)/BATTERY_EFFICIENCY))
		n.charge += input*BATTERY_EFFICIENCY
		remaining -= input
		loss = input*(1.0-BATTERY_EFFICIENCY)
	elif remaining < BATTERY_TARGET:
		var withdrawn: float = minf(n.charge,minf(BATTERY_DISCHARGE_RATE,(BATTERY_TARGET-remaining)/BATTERY_EFFICIENCY))
		n.charge -= withdrawn
		remaining += withdrawn*BATTERY_EFFICIENCY
		loss = withdrawn*(1.0-BATTERY_EFFICIENCY)
	return [remaining,loss]

# Preventive service repairs measurable minor wear; it is not a tax.
# Completely failed parts still require the ordinary material repair.
func _service(n: Dictionary, remaining: float) -> float:
	if n.health <= 0.0 or n.health > 100.0-SERVICE_HEALTH or n.infection != 0 or n.isolated or n.heat >= 38.0:
		return 0.0
	if (tick+n.id)%SERVICE_INTERVAL != 0 or bits < REPAIR_BITS+SERVICE_BITS or remaining < SERVICE_ENERGY:
		return 0.0
	bits -= SERVICE_BITS
	n.health = minf(100.0,n.health+SERVICE_HEALTH)
	service_total += 1
	return SERVICE_ENERGY

func _power_begin(adaptive: bool, allow_research: bool, allow_prospect: bool) -> void:
	peer_pending.clear()
	signal_pending.clear()
	neural_pending.clear()
	emergency_candidates = _emergency_candidates() if allow_prospect else {}
	emergency_survey_done = false
	power_adaptive = adaptive
	power_research = allow_research
	power_prospect = allow_prospect
	var count: int = nodes.size()
	child_counts.resize(count)
	child_counts.fill(0)
	child_supply.resize(count)
	child_supply.fill(0.0)
	first_child.resize(count)
	first_child.fill(-1)
	next_child.resize(count)
	next_child.fill(-1)
	order_workers.clear()
	for job in jobs:
		order_workers[job.worker] = true
	cooling_buffer.resize(count)
	cooling_buffer.fill(0.0)
	growth_outgoing.resize(count)
	growth_outgoing.fill(0.0)
	power = {"generated": 0.0, "stored_before": 0.0, "stored_after": 0.0, "used": 0.0, "lost": 0.0, "unused": 0.0}
	power_cursor = 0
	power_phase = 1

# Return true only after every component has finished this power tick.
# A bounded local demand estimate, not a full network optimizer.
# All live children retain half of their equal share; the other half
# reflects queued work, downstream branches and specialized operations.
func _power_weight(id: int) -> float:
	var n: Dictionary = nodes[id]
	var weight: float = 1.0+minf(1.5,float(child_counts[id])*0.5)
	if n.isolated:
		return 1.5 if n.infection > 0 else 1.0
	if is_processor(n.kind) and n.tasks[0]+n.tasks[1] > 0:
		weight += 0.75
	if order_workers.has(id):
		weight += 1.0
	if n.kind == "cooler" and nodes[n.parent].heat >= 38.0:
		weight += 0.75
	if neural_enabled:
		# Bounded regional feedback; the equal-share floor remains intact.
		weight += 1.15*n.neural[1]+0.45*n.neural_pressure+0.35*n.neural[2]
	if n.kind == "collector" or (n.kind == "generator" and generator_output(n.pos) > 0.0):
		weight *= 0.65
	return maxf(0.5,weight)

func _distribute_power(id: int, delivered: float) -> void:
	var count: int = child_counts[id]
	if count == 0:
		return
	var child: int = first_child[id]
	var equal: float = delivered/float(count)
	if count == 1 or not demand_power_enabled or nodes[id].kind == "regulator":
		while child >= 0:
			child_supply[child] = equal
			child = next_child[child]
		return
	var total_weight: float = 0.0
	while child >= 0:
		total_weight += _power_weight(child)
		child = next_child[child]
	child = first_child[id]
	while child >= 0:
		child_supply[child] = equal*POWER_EQUAL_FRACTION+delivered*(1.0-POWER_EQUAL_FRACTION)*_power_weight(child)/total_weight
		child = next_child[child]

func _power_advance(limit: int) -> bool:
	if power_phase == 0:
		return true
	if power_phase == 3:
		var packet_count: int = signal_pending.size()+neural_pending.size()
		var packet_stop: int = mini(packet_count,power_cursor+maxi(1,limit))
		for i in range(power_cursor,packet_stop):
			if i < signal_pending.size():
				_resolve_signal(signal_pending[i])
			else:
				var packet: Vector2i = neural_pending[i-signal_pending.size()]
				_neural_deliver(nodes[packet.x],nodes[packet.y])
		power_cursor = packet_stop
		if power_cursor < packet_count:
			return false
		signal_pending.clear()
		neural_pending.clear()
		return _finish_power_pass()
	var stop: int = mini(nodes.size(),power_cursor+maxi(1,limit))
	if power_phase == 1:
		for i in range(power_cursor,stop):
			var n: Dictionary = nodes[i]
			power.stored_before += n.charge
			_neural_integrate(n)
			if n.retired or n.health <= 0.0 or n.parent < 0:
				continue
			child_counts[n.parent] += 1
			next_child[i] = first_child[n.parent]
			first_child[n.parent] = i
			if n.kind == "cooler" and n.cooling_active:
				cooling_buffer[n.parent] += 1.5
		power_cursor = stop
		if power_cursor >= nodes.size():
			power_cursor = 0
			power_phase = 2
		return false
	for i in range(power_cursor,stop):
		var n: Dictionary = nodes[i]
		n.security_active = false
		n.cooling_active = false
		var tracked: bool = growth_trials.has(i) and growth_trials[i].kind == n.kind
		if tracked:
			growth_trials[i].observed_ticks += 1
		if n.retired:
			continue
		var id: int = n.id
		var supplied: float = child_supply[id] if id > 0 and n.health > 0.0 else 0.0
		if n.health <= 0.0:
			n.energy = 0.0
			power.lost += supplied + n.charge
			n.charge = 0.0
			n.heat = 20.0 + (n.heat - 20.0) * 0.86
			continue
		var generated: float = 0.0
		if id == 0:
			generated = CORE_POWER
		elif n.kind == "collector" and supplied >= 0.1:
			# Abstract environmental energy harvest; requires an upstream signal.
			generated = COLLECTOR_POWER
		elif n.kind == "generator":
			generated = generator_output(n.pos)
		power.generated += generated
		var before_heat: float = n.heat
		var context: int = 3 if before_heat >= 38.0 else 0
		var action: int = 0
		var completed: int = 0
		var work_cost: float = 0.0
		var remaining: float = supplied + generated
		n.energy = remaining
		var loss: float = 0.0
		var before_charge: float = n.charge
		var mined: bool = false
		var cooled: bool = false
		if n.kind == "battery":
			var exchange: Array = _battery_exchange(n,remaining)
			n.energy = maxf(n.energy,exchange[0])
			remaining = exchange[0]
			loss += exchange[1]
		var used: float = minf(remaining, 0.15)
		remaining -= used
		var infection_heat: float = 0.0
		if n.infection > 0:
			var drain: float = minf(remaining,[0.0,0.85,0.35,0.2][n.infection])
			remaining -= drain
			used += drain
			if n.infection == 2:
				infection_heat = drain * 4.0
			if n.isolated:
				n.care_ticks += 1
				if remaining >= IMMUNE_ENERGY:
					var target: int = treatment_target(n.phenotype)
					var units: int = 1
					# Based on this component's prior measured recovery time;
					# use extra energy only when a full second unit is needed.
					if adaptive_care and n.care_memory[n.infection-1] >= float(TREATMENT_TICKS) and target-n.treatment >= 2 and remaining >= 2.0*IMMUNE_ENERGY:
						units = 2
						intensive_total += 1
					var care_cost: float = float(units)*IMMUNE_ENERGY
					remaining -= care_cost
					used += care_cost
					n.treatment += units
					if n.treatment >= target:
						_clear_infection(n,true)
		if n.kind == "security" and n.infection == 0 and remaining >= SECURITY_ENERGY:
			remaining -= SECURITY_ENERGY
			used += SECURITY_ENERGY
			n.security_active = true
		# Cooling effect is applied to the parent on the following tick,
		# only when the cooler had enough incoming energy to pay its cost.
		if n.kind == "cooler" and not n.isolated and remaining >= 0.5:
			remaining -= 0.5
			used += 0.5
			n.cooling_active = true
			cooled = n.parent >= 0 and nodes[n.parent].heat >= 38.0
		if n.kind == "resistor":
			loss = remaining * 0.35
			remaining -= loss
		if n.kind == "capacitor":
			if remaining > 2.0:
				var stored: float = minf(maxf(0.0, 8.0 - n.charge), (remaining - 2.0) * 0.2)
				n.charge += stored
				remaining -= stored
			elif child_counts[id] > 0:
				var released: float = minf(n.charge, 2.0 - remaining)
				n.charge -= released
				remaining += released
		# Explicit queued orders get their paid power before discretionary
		# computation/mining. Maintenance, infection care and storage
		# safety above still take precedence; no free construction.
		var build_cost: float = 0.0 if n.isolated else _construction_energy(id,remaining)
		remaining -= build_cost
		used += build_cost
		# The core can fund a recovery expedition even if the frontier
		# is unpowered. Preserve a minimum downstream link allocation.
		if id == 0 and power_prospect and not n.isolated and n.infection == 0:
			var recovery_cost: float = _remote_recovery(remaining-float(child_counts[id])*GROWTH_MIN_LINK/LINK_EFFICIENCY)
			remaining -= recovery_cost
			used += recovery_cost
		var processing: bool = is_processor(n.kind)
		var experimental: bool = false
		var eligible: bool = false
		if processing and n.isolated:
			n.action = 0
		if processing and not n.isolated:
			var signal_target: int = _queue_tasks(n, child_counts[id])
			action = 0 if n.infection == 3 and tick % 2 == 0 else _choose_action(n, remaining, power_adaptive)
			n.action = action
			work_cost = _action_cost(n, action)
			eligible = power_research and n.kind == "processor" and action == 1 and context == 0 and research.discovered_tick < 0
			if eligible:
				# Gather both control and prototype observations. Once one sample
				# quota is met, preferentially collect the other.
				experimental = research.trial_samples < RESEARCH_SAMPLES and (research.standard_samples >= RESEARCH_SAMPLES or rng.randf() < 0.2)
				if experimental:
					work_cost = MK2_COST
			remaining -= work_cost
			used += work_cost
			completed = _complete_tasks(n, ACTION_CAPACITY[action],signal_target)
			if eligible and completed == 1:
				_record_trial(n, experimental, work_cost)
		# Every powered component can access its local deposit in this prototype.
		if not n.isolated and tick % 3 == 0 and remaining >= 0.25 and _mine(n.pos,id if n.kind == "hub" else -1):
			remaining -= 0.25
			used += 0.25
			mined = true
		# Optional exploration must leave a minimum link budget for
		# already installed downstream loads. Local mining stays unchanged.
		var prospect_budget: float = remaining-float(child_counts[id])*GROWTH_MIN_LINK/LINK_EFFICIENCY
		if power_prospect and not n.isolated and tick % 5 == 0 and prospect_budget >= PROSPECT_ENERGY and _needs_basic_materials():
			var extended: bool = n.kind == "extractor" and prospect_budget >= EXTRACTOR_ENERGY
			if _prospect(n,extended,true):
				mined = true
				var prospect_cost: float = EXTRACTOR_ENERGY if extended else PROSPECT_ENERGY
				remaining -= prospect_cost
				used += prospect_cost
			elif extended and stock[0] <= REPAIR_COPPER+GROWTH_RESERVE[growth_mode] and prospect_budget >= SURVEY_ENERGY and tick % 15 == 0 and _survey_copper(n):
				remaining -= SURVEY_ENERGY
				used += SURVEY_ENERGY
				mined = true
		if not emergency_survey_done and emergency_candidates.has(id) and not n.isolated and n.infection == 0 and stock[0] <= copper_target():
			var wide: bool = copper_drought >= LONG_SCARCITY
			var survey_cost: float = LONG_SURVEY_ENERGY if wide else SURVEY_ENERGY
			var link_reserve: float = float(child_counts[id])*GROWTH_MIN_LINK/LINK_EFFICIENCY
			if remaining >= survey_cost+link_reserve and _survey_copper(n,n.kind == "extractor",LONG_SURVEY_RADIUS if wide else SURVEY_RADIUS):
				remaining -= survey_cost
				used += survey_cost
				emergency_surveys += 1
				emergency_survey_done = true
				mined = true
		var service_cost: float = _service(n,remaining)
		remaining -= service_cost
		used += service_cost
		if sharing_enabled and processing:
			var share_cost: float = _share_experience(n,remaining)
			remaining -= share_cost
			used += share_cost
		if neural_enabled:
			var relay_cost: float = _neural_relay(n,remaining,child_counts[id])
			remaining -= relay_cost
			used += relay_cost
		growth_outgoing[id] = remaining
		var sent: float = remaining if child_counts[id] > 0 else 0.0
		var efficiency: float = LINK_EFFICIENCY
		if n.kind == "regulator":
			sent = minf(sent,REGULATOR_LIMIT*float(child_counts[id]))
			efficiency = REGULATOR_EFFICIENCY
		_distribute_power(id,sent*efficiency)
		var link_loss: float = sent*(1.0-efficiency)
		if neural_enabled:
			# Actual operation/transfer, never a decorative random pulse.
			n.neural_activity = clampf(float(completed)*0.5+float(mined)*0.5+minf(0.5,sent*efficiency*0.25)+float(build_cost > 0.0)*0.5+float(n.security_active or n.cooling_active)*0.5,0.0,1.0)
		power.unused += remaining-sent
		power.used += used
		power.lost += loss + link_loss
		# Heat is driven by local consumption, transmission loss and generation.
		var retention: float = 0.70 if id == 0 else 0.86
		n.heat = maxf(20.0,20.0 + (n.heat - 20.0) * retention + used * 0.8 + (loss + link_loss) * 1.2 + generated * 0.12 + infection_heat - cooling_buffer[id])
		if processing and power_adaptive and not n.isolated:
			# Prototype trials do not contaminate estimates for standard actions.
			if not experimental and not (n.infection == 3 and tick % 2 == 0):
				_learn(n, context, action, completed, work_cost, before_heat)
		if n.heat > 48.0:
			n.health = maxf(0.0, n.health - (n.heat - 48.0) * 0.08)
			if n.health == 0.0:
				_clear_infection(n,false)
				n.security_active = false
				n.cooling_active = false
				_reset_neural(n)
				_log("Component #%d failed" % id)
		if tracked and _deployment_active(n.kind,completed,mined,generated,sent*efficiency,before_charge,n.charge,cooled,n.security_active,build_cost,loss):
			growth_trials[id].active_ticks += 1
		power.stored_after += n.charge
	power_cursor = stop
	if power_cursor >= nodes.size():
		if not signal_pending.is_empty() or not neural_pending.is_empty():
			power_phase = 3
			power_cursor = 0
			return false
		return _finish_power_pass()
	return false

func _finish_power_pass() -> bool:
	if not peer_pending.is_empty():
		_deliver_experience()
	power_phase = 0
	power_cursor = 0
	return true

# Headless tests and tools retain the synchronous entry point.
func _power_tick(adaptive: bool = true, allow_research: bool = true, allow_prospect: bool = false) -> void:
	_power_begin(adaptive,allow_research,allow_prospect)
	while not _power_advance(4096):
		pass

# Reconnect a stranded node to an older adjacent powered node. Older IDs
# preserve the topological order and guarantee no cycles. This is a single
# active parent failover, not a simultaneous multi-path power network.
# Manual maintenance uses the same material price as automatic failed
# component repair. Healthy components cannot consume a repair order.
func repair_blocker(id: int) -> String:
	if id <= 0 or id >= nodes.size() or nodes[id].retired:
		return "Select a non-core component"
	var n: Dictionary = nodes[id]
	if n.health >= 100.0:
		return "Already at full health"
	if n.infection != 0 or n.isolated:
		return "Recover from infection first"
	var parent: Dictionary = nodes[n.parent]
	if parent.health <= 0.0 or parent.energy < 0.1 or parent.isolated:
		return "Needs a working upstream connection"
	for job in jobs:
		if job.mode == "replace" and job.target == id:
			return "Replacement is already queued"
	if bits < REPAIR_BITS or stock[0] < REPAIR_COPPER:
		return "Need %d Bits and %d copper" % [REPAIR_BITS,REPAIR_COPPER]
	return ""

func repair_selected(id: int) -> bool:
	if not repair_blocker(id).is_empty():
		return false
	var n: Dictionary = nodes[id]
	bits -= REPAIR_BITS
	stock[0] -= REPAIR_COPPER
	if n.health <= 0.0:
		n.health = 65.0
		n.heat = 20.0
	else:
		n.health = minf(100.0,n.health+35.0)
	repairs += 1
	_log("Manual repair #%d" % id)
	return true

# Explicit reconnection may replace an otherwise working parent, but
# the older-ID rule preserves the ordered, acyclic power topology.
func reconnect_blocker(id: int, candidate: int) -> String:
	if id <= 0 or id >= nodes.size() or nodes[id].retired or nodes[id].health <= 0.0 or nodes[id].isolated:
		return "Select a functioning non-core component"
	if not route_trial.is_empty() and id == route_trial.id:
		return "Adaptive route experiment in progress"
	if candidate < 0 or candidate >= id or candidate == nodes[id].parent:
		return "No alternate upstream connection"
	var n: Dictionary = nodes[id]
	var p: Dictionary = nodes[candidate]
	if (p.pos-n.pos).length_squared() != 1 or p.retired or p.health <= 0.0 or p.isolated or p.infection != 0 or p.energy < 1.0:
		return "Alternate upstream component unavailable"
	for job in jobs:
		if job.mode == "replace" and job.target == id:
			return "Replacement is already queued"
	if bits < REPAIR_BITS+REROUTE_BITS or stock[0] < REPAIR_COPPER+REROUTE_COPPER:
		return "Need %d spendable Bits and %d copper" % [REROUTE_BITS,REROUTE_COPPER]
	return ""

func reconnect_options(id: int) -> Array[int]:
	var options: Array[int] = []
	if id <= 0 or id >= nodes.size():
		return options
	for direction in DIRECTIONS:
		var candidate: int = occupied.get(nodes[id].pos+direction,-1)
		if reconnect_blocker(id,candidate).is_empty():
			options.append(candidate)
	return options

func reconnect_selected(id: int, candidate: int) -> bool:
	if not reconnect_blocker(id,candidate).is_empty():
		return false
	bits -= REROUTE_BITS
	stock[0] -= REROUTE_COPPER
	nodes[id].parent = candidate
	reroutes += 1
	_log("Manual reconnection #%d to #%d" % [id,candidate])
	return true

func try_reroute(id: int, require_headroom: bool = false) -> bool:
	if id <= 0 or id >= nodes.size() or bits < REPAIR_BITS+REROUTE_BITS or stock[0] < REPAIR_COPPER+REROUTE_COPPER:
		return false
	if not route_trial.is_empty() and id == route_trial.id:
		return false
	if require_headroom and stock[0] < automatic_floor(0)+REROUTE_COPPER:
		return false
	var n: Dictionary = nodes[id]
	if n.retired or n.health <= 0.0 or n.isolated:
		return false
	var previous: Dictionary = nodes[n.parent]
	if previous.health > 0.0 and previous.energy >= 0.1:
		return false
	for job in jobs:
		if job.mode == "replace" and job.target == id:
			return false
	var best: int = -1
	var best_energy: float = 1.0
	for direction in DIRECTIONS:
		var pos: Vector2i = n.pos + direction
		var candidate: int = occupied.get(pos,-1)
		if candidate < 0 or candidate >= id or candidate == n.parent:
			continue
		var p: Dictionary = nodes[candidate]
		if p.health > 0.0 and not p.isolated and p.infection == 0:
			var supply: float = p.energy
			if require_headroom:
				supply = _growth_supply(p)
				if supply < maxf(_minimum_growth_supply(n.kind),n.energy+0.25):
					continue
			if supply >= best_energy:
				best = candidate
				best_energy = supply
	if best < 0:
		return false
	bits -= REROUTE_BITS
	stock[0] -= REROUTE_COPPER
	n.parent = best
	reroutes += 1
	_log("Rerouted #%d to #%d" % [id,best])
	return true

# Reversible local power-route trials. Restrict the first implementation
# to leaf processors to avoid moving an unmeasured downstream subtree.
func _route_clean(id: int) -> bool:
	var n: Dictionary = nodes[id]
	return not n.retired and n.health > 0.0 and not n.isolated and n.infection == 0

func _route_leaf(id: int) -> bool:
	for direction in DIRECTIONS:
		var child: int = occupied.get(nodes[id].pos+direction,-1)
		if child >= 0 and nodes[child].parent == id:
			return false
	return true

func _route_members(id: int, old: int, candidate: int) -> Array:
	var members: Array = [id,old,candidate]
	for parent_id in [old,candidate]:
		for direction in DIRECTIONS:
			var child: int = occupied.get(nodes[parent_id].pos+direction,-1)
			if child >= 0 and nodes[child].parent == parent_id and not members.has(child):
				members.append(child)
	members.sort()
	return members

func _route_score(n: Dictionary) -> float:
	# Bounded local outcome: delivered operating supply, actual paid
	# activity and physical condition. Not a global efficiency estimate.
	var minimum: float = maxf(0.35,_minimum_growth_supply(n.kind)) if n.kind != "core" else 1.0
	var supply: float = clampf(n.energy/minimum,0.0,1.0)
	var thermal: float = 1.0-clampf((n.heat-38.0)/20.0,0.0,1.0)
	return 0.45*supply+0.35*n.neural_activity+0.1*thermal+0.1*n.health/100.0

func _route_affordable() -> bool:
	return bits >= REPAIR_BITS+REROUTE_BITS and stock[0] >= maxi(REPAIR_COPPER,automatic_floor(0))+REROUTE_COPPER

func _route_compatible(id: int, candidate: int) -> bool:
	if id <= 0 or id >= nodes.size() or candidate < 0 or candidate >= id:
		return false
	var n: Dictionary = nodes[id]
	if not is_processor(n.kind) or not _route_clean(id) or not _route_leaf(id) or candidate == n.parent or not _route_clean(n.parent) or not _route_clean(candidate) or _bridge_exists(id,candidate) or (nodes[candidate].pos-n.pos).length_squared() != 1:
		return false
	for job in jobs:
		if job.target == id or job.worker == id:
			return false
	return true

func _start_route_trial(id: int, candidate: int) -> bool:
	if not route_trial.is_empty() or not neural_enabled or recovery_active or growth_mode == 3 or not _route_affordable() or route_cooldown.get(id,0) > tick or not _route_compatible(id,candidate):
		return false
	var old: int = nodes[id].parent
	var members: Array = _route_members(id,old,candidate)
	if members.size() > ROUTE_MAX_MEMBERS:
		return false
	var parents: Array = []
	var kinds: Array = []
	var baseline: Array = []
	var tested: Array = []
	for member in members:
		if not _route_clean(member):
			return false
		parents.append(nodes[member].parent)
		kinds.append(nodes[member].kind)
		baseline.append(0.0)
		tested.append(0.0)
	route_trial = {"id":id,"old":old,"candidate":candidate,"phase":0,"samples":0,"members":members,"parents":parents,"kinds":kinds,"baseline":baseline,"tested":tested}
	routes_started += 1
	_log("Observing alternate power route #%d via #%d" % [id,candidate])
	return true

func _route_trial_valid() -> bool:
	var trial: Dictionary = route_trial
	if not _route_leaf(trial.id) or _route_members(trial.id,trial.old,trial.candidate) != trial.members:
		return false
	for i in range(trial.members.size()):
		var member: int = trial.members[i]
		var expected: int = trial.candidate if member == trial.id and trial.phase == 1 else trial.parents[i]
		if not _route_clean(member) or nodes[member].parent != expected or nodes[member].kind != trial.kinds[i]:
			return false
	for job in jobs:
		if job.target == trial.id or job.worker == trial.id:
			return false
	return true

func _end_route_trial(result: String) -> void:
	if route_trial.is_empty():
		return
	var trial: Dictionary = route_trial
	var id: int = trial.id
	if result == "retained":
		routes_retained += 1
		_log("Learned power route #%d via #%d retained" % [id,trial.candidate])
	else:
		# The original trace is reserved during the trial, so switching
		# back requires no additional material. Never override a changed
		# parent or abandon a working route for a failed original source.
		if trial.phase == 1 and nodes[id].parent == trial.candidate and _route_clean(trial.old):
			nodes[id].parent = trial.old
			reroutes += 1
		if result == "reversed":
			routes_reversed += 1
		else:
			routes_interrupted += 1
		_log("Power route #%d %s" % [id,result])
	route_cooldown[id] = tick+ROUTE_RETRY
	route_trial = {}

func _adapt_power_routes(allow_growth: bool) -> void:
	if not route_trial.is_empty():
		if not neural_enabled or not allow_growth or growth_mode == 3 or recovery_active or not _route_trial_valid():
			_end_route_trial("interrupted")
			return
		var trial: Dictionary = route_trial
		var scores: Array = trial.baseline if trial.phase == 0 else trial.tested
		for i in range(trial.members.size()):
			scores[i] += _route_score(nodes[trial.members[i]])
		trial.samples += 1
		if trial.samples < ROUTE_WINDOW:
			return
		if trial.phase == 0:
			if not _route_affordable() or _growth_supply(nodes[trial.candidate]) < maxf(_minimum_growth_supply(nodes[trial.id].kind),nodes[trial.id].energy+0.25):
				_end_route_trial("interrupted")
				return
			bits -= REROUTE_BITS
			stock[0] -= REROUTE_COPPER
			nodes[trial.id].parent = trial.candidate
			reroutes += 1
			trial.phase = 1
			trial.samples = 0
			_log("Testing power route #%d via #%d" % [trial.id,trial.candidate])
			return
		var target_gain: float = 0.0
		var aggregate_gain: float = 0.0
		var collateral_ok: bool = true
		for i in range(trial.members.size()):
			var gain: float = (trial.tested[i]-trial.baseline[i])/float(ROUTE_WINDOW)
			aggregate_gain += gain
			if trial.members[i] == trial.id:
				target_gain = gain
			elif gain < -0.12:
				collateral_ok = false
		_end_route_trial("retained" if target_gain >= 0.06 and aggregate_gain > 0.03 and collateral_ok else "reversed")
		return
	if tick%ROUTE_INTERVAL != 0:
		return
	for id in route_cooldown.keys():
		if route_cooldown[id] <= tick:
			route_cooldown.erase(id)
	if not allow_growth or not neural_enabled or recovery_active or growth_mode == 3 or not _route_affordable():
		return
	var start: int = posmod(floori(float(tick)/ROUTE_INTERVAL)*31,nodes.size())
	var best_id: int = -1
	var best_parent: int = -1
	var best_gain: float = 0.35
	for offset in range(mini(64,nodes.size())):
		var n: Dictionary = nodes[(start+offset)%nodes.size()]
		if n.id == 0 or not is_processor(n.kind) or n.retired or n.health <= 0.0 or n.isolated or n.infection != 0 or tick-n.born < ROUTE_WINDOW*2 or route_cooldown.get(n.id,0) > tick or (n.neural_pressure < 0.15 and n.energy >= 1.4) or not _route_leaf(n.id):
			continue
		for direction in DIRECTIONS:
			var candidate: int = occupied.get(n.pos+direction,-1)
			if not _route_compatible(n.id,candidate):
				continue
			var expected: float = _growth_supply(nodes[candidate])
			var gain: float = expected-n.energy
			if expected >= _minimum_growth_supply(n.kind) and gain > best_gain:
				best_gain = gain
				best_id = n.id
				best_parent = candidate
	if best_id >= 0:
		_start_route_trial(best_id,best_parent)

# Explicitly designate local frontier anchors. Observe completed ticks;
# building a child extends that frontier, never rewires existing loads.
func set_power_region(id: int, enabled: bool) -> bool:
	if not enabled:
		power_regions.erase(id)
		return true
	if id < 0 or id >= nodes.size() or nodes[id].retired or nodes[id].health <= 0.0:
		return false
	if power_regions.has(id):
		return true
	if power_regions.size() >= MAX_POWER_REGIONS:
		return false
	power_regions[id] = POWER_OBSERVATION.duplicate()
	return true

func _has_power_child(id: int) -> bool:
	for direction in DIRECTIONS:
		var child: int = occupied.get(nodes[id].pos+direction,-1)
		if child >= 0 and nodes[child].parent == id and nodes[child].kind in POWER_DESIGNS:
			return true
	for job in jobs:
		if job.mode == "place" and job.worker == id and job.kind in POWER_DESIGNS:
			return true
	return false

func _power_plan_choice(sample: Dictionary) -> String:
	if sample.low >= 10 and sample.high >= 8:
		return "battery"
	if sample.low >= 10 and sample.sum/float(POWER_WINDOW) < 2.0:
		return "generator"
	if sample.hot >= 8 and sample.sum/float(POWER_WINDOW) >= 8.0:
		return "regulator"
	return ""

func _plan_power() -> void:
	if power_regions.is_empty():
		return
	var ids: Array = power_regions.keys()
	ids.sort()
	var built: bool = false
	for id in ids:
		var n: Dictionary = nodes[id]
		if n.retired or n.health <= 0.0 or n.isolated or n.infection > 0:
			continue
		var sample: Dictionary = power_regions[id]
		sample.samples += 1
		sample.sum += n.energy
		if n.energy < 1.0:
			sample.low += 1
		if n.energy >= 4.5:
			sample.high += 1
		if n.heat >= 40.0:
			sample.hot += 1
		if sample.samples < POWER_WINDOW:
			continue
		var kind: String = _power_plan_choice(sample)
		var result: String = "stable / no candidate"
		if not kind.is_empty():
			result = kind+" needed"
			var pos = free_neighbor(id)
			if _has_power_child(id):
				result = "existing power child"
			elif pos == null:
				result = "no free site"
			elif built or not _can_autobuild(kind) or stock[0] < COST[kind][1]+REPAIR_COPPER+POWER_PLAN_BUFFER:
				result = kind+" deferred (budget)"
			else:
				# Same paid raw-resource growth pathway as autonomous growth.
				_pay(kind)
				_add(pos,id,kind)
				power_builds += 1
				built = true
				result = "built "+kind
				_log("Regional plan at #%d: %s" % [id,kind])
		power_regions[id] = POWER_OBSERVATION.duplicate()
		power_regions[id].decision = result

func _sample_history() -> void:
	history.append({"tick":tick,"components":occupied.size(),"bits":bits,"work":work_total,"infected":infected_count(),"prospected":prospect_total,"reroutes":reroutes})
	if history.size() > HISTORY_CAP:
		history.pop_front()

func begin_step(allow_growth: bool = true, defense: bool = true) -> bool:
	if step_pending:
		return false
	step_pending = true
	step_growth = allow_growth
	tick += 1
	_infection_tick(defense)
	_power_begin(true,true,allow_growth)
	return true

func advance_step(limit: int = 64) -> bool:
	if not step_pending:
		return true
	if not _power_advance(limit):
		return false
	_finish_step(step_growth)
	step_pending = false
	return true

func step(allow_growth: bool = true, defense: bool = true) -> void:
	if not begin_step(allow_growth,defense):
		return
	while not advance_step(4096):
		pass

# A long shortage triggers a single rotating frontier survey, not an
# unbounded scan of the map. The actual extraction must pay power later.
func _emergency_candidates() -> Dictionary:
	var result: Dictionary = {}
	if copper_drought < SCARCITY_WAIT or stock[0] > copper_target() or tick % EMERGENCY_SURVEY_INTERVAL != 0:
		return result
	var wide: bool = copper_drought >= LONG_SCARCITY
	var required: float = LONG_SURVEY_ENERGY if wide else SURVEY_ENERGY
	var start: int = posmod(int(tick/EMERGENCY_SURVEY_INTERVAL)*(17 if wide else 1),nodes.size())
	for offset in range(mini(64 if wide else 32,nodes.size())):
		var id: int = (start+offset)%nodes.size()
		var n: Dictionary = nodes[id]
		if not n.retired and n.health > 0.0 and n.energy >= required+0.15 and not n.isolated and n.infection == 0 and free_neighbor(id) != null:
			result[id] = true
			if result.size() >= (LONG_SURVEY_CANDIDATES if wide else 1):
				break
	return result

# Recover existing material from old, unpowered, clean leaves only.
# No live load, stored energy, warehouse or active plan is sacrificed.
func _reclaim_dormant_leaf() -> bool:
	for id in range(nodes.size()-1,0,-1):
		var n: Dictionary = nodes[id]
		if n.retired or n.health <= 0.0 or n.energy >= 0.1 or n.charge > 0.0 or n.infection != 0 or tick-n.born < RECLAIM_MIN_AGE:
			continue
		if not n.kind in ["processor","processor_mk2","resistor","capacitor"] or power_regions.has(id):
			continue
		var copper: int = int(floor(float(COST[n.kind][1])*0.5*n.health/100.0))
		if copper <= 0 or not can_dismantle(id):
			continue
		if dismantle(id):
			reclaimed_leaves += 1
			_log("Scarcity: reclaimed dormant leaf #%d (%d Cu)" % [id,copper])
			return true
	return false

func _finish_step(allow_growth: bool) -> void:
	_finish_construction()
	_outbreak_finish()
	if allow_growth:
		# A brief recovery does not erase a persistent shortage. Count
		# pressure up on low stock, down otherwise; bound it by elapsed time.
		copper_drought = copper_drought+1 if stock[0] <= copper_target() else maxi(0,copper_drought-1)
		_update_recovery()
		if growth_mode != 3:
			if copper_drought >= SCARCITY_WAIT and stock[0] <= REPAIR_COPPER and tick % SCARCITY_WAIT == 0:
				_reclaim_dormant_leaf()
			if not recovery_active:
				_plan_power()
	if tick % GROWTH_TRIAL_INTERVAL == 0 and not growth_trials.is_empty():
		_observe_growth_trials()
	if allow_growth and not recovery_active and tick % AUTO_INTERVAL == 0:
		_auto_logistics()
	if allow_growth and not recovery_active and growth_mode != 3 and tick % 12 == 0:
		for n in nodes:
			if try_reroute(n.id,true):
				break
	_adapt_power_routes(allow_growth)
	_adapt_bridges(allow_growth)
	if tick % HISTORY_INTERVAL == 0:
		_sample_history()
	# A repair reserve is protected from autonomous expansion.
	if tick % 8 == 0 and bits >= REPAIR_BITS and stock[0] >= (REPAIR_COPPER if _mature_reserve() == 0 else automatic_floor(0)+REPAIR_COPPER) and (not recovery_active or stock[0] >= recovery_goal(0)+REPAIR_COPPER):
		for n in nodes:
			if n.id != 0 and not n.retired and n.health <= 0.0 and nodes[n.parent].health > 0.0 and nodes[n.parent].energy >= 0.1:
				bits -= REPAIR_BITS
				stock[0] -= REPAIR_COPPER
				n.health = 65.0
				n.heat = 20.0
				repairs += 1
				_log("Repaired #%d" % n.id)
				break
	if not allow_growth:
		return
	if recovery_active:
		growth_decision = "Recovering basic reserves; automatic spending paused"
		return
	if growth_mode == 3:
		growth_decision = "Manual construction"
		return
	if tick % GROWTH_CADENCE[growth_mode] == 0:
		_grow_frontier()

# Evaluate a bounded set of candidate sites with the last completed
# power pass, actual local links and discovered material information.
# An estimate is not a reservation; future supply can still fluctuate.
func _growth_supply(parent: Dictionary) -> float:
	var id: int = parent.id
	if id >= growth_outgoing.size():
		return 0.0
	var links: int = 1
	for direction in DIRECTIONS:
		var neighbor: int = occupied.get(parent.pos+direction,-1)
		if neighbor >= 0 and nodes[neighbor].parent == id and nodes[neighbor].health > 0.0:
			links += 1
	var share: float = growth_outgoing[id]/float(links)
	return minf(share,REGULATOR_LIMIT)*REGULATOR_EFFICIENCY if parent.kind == "regulator" else share*LINK_EFFICIENCY

func _has_live_child_kind(id: int, kind: String) -> bool:
	for direction in DIRECTIONS:
		var child: int = occupied.get(nodes[id].pos+direction,-1)
		if child >= 0 and nodes[child].parent == id and nodes[child].kind == kind and nodes[child].health > 0.0:
			return true
	for job in jobs:
		if job.mode == "place" and job.worker == id and job.kind == kind:
			return true
	return false

func _minimum_growth_supply(kind: String) -> float:
	# Maintenance plus one viable operation; generation can bootstrap.
	match kind:
		"generator": return 0.0
		"collector": return GROWTH_MIN_LINK
		"processor": return 0.15+ACTION_COST[1]
		"processor_mk2": return 0.15+MK2_COST
		"cooler": return 0.65
		"extractor": return 0.15+EXTRACTOR_ENERGY
		"security": return 0.15+SECURITY_ENERGY
	return GROWTH_MIN_LINK

# Only known finite, needed deposits justify specialist extraction.
# Ordinary powered chips can still prospect unknown nearby sites.
func _growth_resource_site(pos: Vector2i) -> int:
	var material: int = -1
	var best_need: float = -INF
	for direction in [Vector2i.ZERO]+DIRECTIONS+EXTRACTOR_RANGE:
		var site: Vector2i = pos+direction
		if occupied.has(site) or _reserved_position(site):
			continue
		var vein: Array = deposits.get(site,[])
		if vein.is_empty() or vein[0] > 2 or vein[1] <= 0 or stock[vein[0]] > _basic_target(vein[0]):
			continue
		# A powered existing extractor that can already reach the
		# deposit makes another specialist unnecessary.
		var covered: bool = false
		for nearby in DIRECTIONS+EXTRACTOR_RANGE:
			var id: int = occupied.get(site+nearby,-1)
			if id >= 0 and nodes[id].kind == "extractor" and nodes[id].health > 0.0 and not nodes[id].isolated and nodes[id].energy >= _minimum_growth_supply("extractor"):
				covered = true
				break
		if covered:
			continue
		var target: int = _basic_target(vein[0])
		var need: float = float(target-stock[vein[0]])/float(target)+(0.1 if vein[0] == 0 else 0.0)
		if need > best_need:
			best_need = need
			material = vein[0]
	return material

func _needs_local_defense(parent: Dictionary) -> bool:
	if parent.kind == "security" or _has_live_child_kind(parent.id,"security"):
		return false
	# Security protects itself and its parent only. Build in response
	# to a live, uncontained threat on a link, not a distant outbreak.
	for direction in DIRECTIONS:
		var id: int = occupied.get(parent.pos+direction,-1)
		if id >= 0:
			var peer: Dictionary = nodes[id]
			if peer.health > 0.0 and not peer.isolated and peer.infection > 0 and (peer.parent == parent.id or parent.parent == id):
				return true
	return false

func _growth_candidate(parent: Dictionary, pos: Vector2i) -> Dictionary:
	if parent.retired or parent.isolated or parent.health <= 0.0 or parent.infection != 0 or occupied.has(pos) or _reserved_position(pos):
		return {}
	var supply: float = _growth_supply(parent)
	var reason: String = "usable power"
	var choices: Array = []
	var known: Array = deposits.get(pos,[])
	var resource_material: int = _growth_resource_site(pos) if supply >= _minimum_growth_supply("extractor") and _needs_basic_materials() else -1
	var copper_site: bool = resource_material == 0
	if supply < GROWTH_MIN_LINK:
		# An independent generator only powers its own downstream
		# frontier. Never add another starving ordinary load.
		# Avoid splitting a functioning branch below its minimum.
		if parent.energy < 0.5 or _has_power_child(parent.id) or not _can_autobuild("generator"):
			return {}
		for direction in DIRECTIONS:
			var adjacent: int = occupied.get(parent.pos+direction,-1)
			if adjacent >= 0 and nodes[adjacent].parent == parent.id and nodes[adjacent].health > 0.0:
				return {}
		choices = ["generator"]
		reason = "independent frontier power"
	elif parent.heat > 42.0:
		# A resistor dissipates its own power, not the parent's heat.
		# Avoid stacking cooling hardware blindly or choosing a fake fix.
		if supply < 0.65 or _has_live_child_kind(parent.id,"cooler"):
			return {}
		choices = ["cooler"]
		reason = "thermal support"
	elif outbreak.started >= 0 and supply >= _minimum_growth_supply("security") and _can_autobuild("security") and _needs_local_defense(parent):
		choices = ["security"]
		reason = "local defensive support"
	elif resource_material >= 0 and _can_autobuild("extractor"):
		choices = ["extractor"]
		reason = MATERIALS[resource_material].to_lower()+" shortage"
	else:
		var processor: String = "processor_mk2" if blueprint_unlocked("processor_mk2") else "processor"
		var can_extend_power: bool = not parent.kind in ["collector","generator"] and not _has_live_child_kind(parent.id,"collector")
		choices = [processor,"processor"]
		if can_extend_power:
			if supply < 1.5:
				choices.push_front("collector")
				reason = "limited frontier supply"
			else:
				choices.append("collector")
				if rng.randf() < 0.10:
					choices.push_front("collector")
					reason = "frontier power support"
	# Respect actual recipe affordability and protected emergency reserve.
	for kind in choices:
		if not _can_autobuild(kind) or supply < _minimum_growth_supply(kind):
			continue
		var score: float = minf(supply,6.0)*0.6 + parent.health/100.0
		if parent.signal_ok+parent.signal_failed >= SIGNAL_SCORE_SAMPLES:
			score -= 1.5*(1.0-signal_reliability(parent))
		score += 2.0 if kind == "extractor" and resource_material >= 0 else 0.0
		score += 1.25 if kind == "extractor" and copper_site else 0.0
		score += 1.0 if kind == "cooler" or kind == "generator" else 0.0
		score += 0.25 if known.is_empty() else 0.0
		score -= 0.5 if not known.is_empty() and known[1] == 0 else 0.0
		score += growth_prior(kind)
		if neural_enabled:
			score += 0.4*parent.neural[0]-0.6*parent.neural[2]-0.4*parent.neural_pressure
			if kind in ["cooler","generator","collector"]:
				score += 0.5*parent.neural_pressure+0.4*parent.neural_stress
		return {"parent":parent.id,"pos":pos,"kind":kind,"score":score,"reason":reason}
	return {}

# Deployment experience is a measured early-life reliability prior,
# not a proof of useful output or a causal comparison between designs.
func _start_growth_trial(id: int) -> void:
	if growth_trials.size() >= GROWTH_TRIAL_LIMIT:
		return
	growth_trials[id] = {"kind":nodes[id].kind,"samples":0,"powered":0,"observed_ticks":0,"active_ticks":0}

# A measured role-specific operation, not a reward for simply being
# connected. Passive design operations are proxies, not causal benefit.
func _deployment_active(kind: String, completed: int, mined: bool, generated: float, sent: float, before_charge: float, after_charge: float, cooled: bool, monitored: bool, build_cost: float, loss: float) -> bool:
	match kind:
		"processor","processor_mk2":
			return completed > 0
		"extractor":
			return mined
		"collector","generator":
			return generated > 0.0 and sent >= 0.1
		"capacitor","battery":
			return before_charge > after_charge+0.000001 and sent >= 0.1
		"cooler":
			return cooled
		"security":
			return monitored
		"hub":
			return build_cost > 0.0 or mined
		"regulator":
			return sent >= 0.1
		"resistor":
			return loss > 0.0 and sent >= 0.1
	return false

func _observe_growth_trials() -> void:
	for id in growth_trials.keys():
		var trial: Dictionary = growth_trials[id]
		var n: Dictionary = nodes[id]
		if n.kind != trial.kind:
			# A manual replacement is a different design, not evidence.
			growth_trials.erase(id)
			continue
		trial.samples += 1
		if not n.retired and not n.isolated and n.health >= 50.0 and n.energy >= 0.5:
			trial.powered += 1
		if trial.samples < GROWTH_TRIAL_SAMPLES:
			continue
		var experience: Dictionary = growth_experience.get(trial.kind,{"count":0,"sum":0.0,"activity_count":0,"activity_sum":0.0})
		var result: float = float(trial.powered)/float(GROWTH_TRIAL_SAMPLES)
		experience.count += 1
		experience.sum += result
		# A migrated partial trial may not have a full observation
		# window. Only actual observed ticks enter the activity metric.
		if trial.observed_ticks >= GROWTH_TRIAL_INTERVAL:
			experience.activity_count += 1
			experience.activity_sum += float(trial.active_ticks)/float(trial.observed_ticks)
		growth_experience[trial.kind] = experience
		growth_trials.erase(id)

func growth_prior(kind: String) -> float:
	var experience: Dictionary = growth_experience.get(kind,{})
	if not growth_learning_enabled or experience.is_empty() or experience.count < GROWTH_LEARN_MIN:
		return 0.0
	var reliability: float = experience.sum/float(experience.count)
	var score: float = reliability
	if experience.activity_count >= GROWTH_LEARN_MIN:
		score = lerpf(reliability,experience.activity_sum/float(experience.activity_count),GROWTH_ACTIVITY_WEIGHT)
	return GROWTH_LEARN_WEIGHT*(2.0*score-1.0)

func _grow_frontier() -> void:
	if growth_mode == 3 or recovery_active:
		return
	if stock[0] <= automatic_floor(0):
		growth_decision = "Preserving player construction reserve"
		return
	if stock[1] <= automatic_floor(1):
		growth_decision = "Waiting for silicon above reserve"
		return
	var best: Dictionary = {}
	for attempt in range(mini(GROWTH_CANDIDATES,nodes.size()*4)):
		var parent: Dictionary = nodes[rng.randi_range(0,nodes.size()-1)]
		var pos: Vector2i = parent.pos+DIRECTIONS[rng.randi_range(0,3)]
		var proposal: Dictionary = _growth_candidate(parent,pos)
		if not proposal.is_empty() and (best.is_empty() or proposal.score > best.score):
			best = proposal
	if best.is_empty():
		growth_decision = "No affordable powered frontier in sample"
		return
	_pay(best.kind)
	_add(best.pos,best.parent,best.kind)
	_start_growth_trial(nodes.size()-1)
	growth_decision = "%s · %s" % [best.kind,best.reason]
	_log("Built %s #%d: %s" % [best.kind,nodes.size()-1,best.reason])

# Dismantling is deliberately leaf-only until safe rerouting exists.
# Retired records retain immutable IDs and historical work; no live child or
# queued job can reference them. A freed site can be reused without ID reuse.
func can_dismantle(id: int) -> bool:
	if id <= 0 or id >= nodes.size() or nodes[id].retired:
		return false
	if not route_trial.is_empty() and id in [route_trial.id,route_trial.old,route_trial.candidate]:
		return false
	if hub_stock.has(id) and (_stock_count(hub_stock[id]) > 0 or _part_count(hub_parts[id]) > 0):
		return false
	for n in nodes:
		if not n.retired and n.parent == id:
			return false
	for job in jobs:
		if job.worker == id or job.target == id or job.source == id:
			return false
	return true

func dismantle(id: int) -> bool:
	if not can_dismantle(id):
		return false
	var n: Dictionary = nodes[id]
	var recipe: Array = COST[n.kind]
	for i in range(recipe.size()-1):
		stock[i] += int(floor(float(recipe[i+1])*0.5*n.health/100.0))
	var discarded: float = n.charge
	_clear_infection(n,false)
	n.security_active = false
	n.cooling_active = false
	_reset_neural(n)
	n.retired = true
	n.health = 0.0
	n.energy = 0.0
	n.charge = 0.0
	n.tasks = [0,0]
	hub_stock.erase(id)
	hub_parts.erase(id)
	hub_auto.erase(id)
	power_regions.erase(id)
	occupied.erase(n.pos)
	spatial.erase(n.pos)
	radius = 0.0
	for pos in occupied:
		radius = maxf(radius,Vector2(pos).length())
	_log("Dismantled #%d; discarded %.1f stored energy" % [id,discarded])
	return true

func damage(id: int) -> void:
	if id > 0 and id < nodes.size() and not nodes[id].retired and nodes[id].health > 0.0:
		_clear_infection(nodes[id],false)
		nodes[id].security_active = false
		nodes[id].cooling_active = false
		_reset_neural(nodes[id])
		nodes[id].health = 0.0
		nodes[id].energy = 0.0
		_log("Experiment: disabled #%d" % id)

func snapshot() -> Dictionary:
	return {"version": VERSION, "seed": seed_value, "rng": rng.state, "tick": tick, "bits": bits,
		"stock": stock.duplicate(), "nodes": nodes.duplicate(true), "deposits": deposits.duplicate(true),
		"events": events.duplicate(), "work": work_total, "repairs": repairs, "research": research.duplicate(), "inventory": inventory.duplicate(), "jobs": jobs.duplicate(true), "deep_deposits": deep_deposits.duplicate(true), "outbreak": outbreak.duplicate(), "history":history.duplicate(true), "prospected":prospect_total, "reroutes":reroutes, "extracted":extractor_total, "hub_stock":hub_stock.duplicate(true), "delivered":delivered_total, "hub_parts":hub_parts.duplicate(true), "returned":returned_total, "returned_parts":returned_parts, "hub_auto":hub_auto.duplicate(), "auto_orders":auto_orders, "local_mined":local_mined, "power_regions":power_regions.duplicate(true), "power_builds":power_builds, "mutation_enabled":mutation_enabled, "adaptive_care":adaptive_care, "mutations":mutation_total, "intensive":intensive_total, "sharing_enabled":sharing_enabled, "peer_sent":peer_sent, "peer_learned":peer_learned, "copper_drought":copper_drought, "emergency_surveys":emergency_surveys, "reclaimed_leaves":reclaimed_leaves, "withheld_bits":withheld_bits, "service_total":service_total, "diagnostic_surveys":diagnostic_surveys, "growth_decision":growth_decision, "growth_trials":growth_trials.duplicate(true), "growth_experience":growth_experience.duplicate(true), "growth_learning_enabled":growth_learning_enabled,"growth_mode":growth_mode,"demand_power_enabled":demand_power_enabled,"recovery_active":recovery_active,"recovery_wait":recovery_wait,"remote_rings":remote_rings.duplicate(),"remote_offsets":remote_offsets.duplicate(),"remote_units":remote_units.duplicate(),"remote_trips":remote_trips,"neural_enabled":neural_enabled,"neural_messages":neural_messages,"neural_relay_attempts":neural_relay_attempts,"neural_bridges":neural_bridges.duplicate(true),"neural_bridge_cooldown":neural_bridge_cooldown.duplicate(),"neural_bridges_built":neural_bridges_built,"neural_bridges_pruned":neural_bridges_pruned,"route_trial":route_trial.duplicate(true),"route_cooldown":route_cooldown.duplicate(),"routes_started":routes_started,"routes_retained":routes_retained,"routes_reversed":routes_reversed,"routes_interrupted":routes_interrupted}

func restore(data: Dictionary) -> bool:
	if step_pending:
		return false
	var legacy: bool = data.get("version") == 1
	var old_schema: bool = legacy or data.get("version") == 2
	var old_inventory: bool = old_schema or data.get("version") == 3
	var old_resources: bool = old_inventory or data.get("version") == 4
	var old_immune: bool = old_resources or data.get("version") == 5
	var old_security: bool = old_immune or data.get("version") == 6
	var old_history: bool = old_security or data.get("version") == 7
	var old_extractor: bool = old_history or data.get("version") == 8
	var old_hubs: bool = old_extractor or data.get("version") == 9
	var old_parts: bool = old_hubs or data.get("version") == 10
	var old_auto: bool = old_parts or data.get("version") == 11
	var old_power: bool = old_auto or data.get("version") == 12
	var old_planning: bool = old_power or data.get("version") == 13
	var old_evolution: bool = old_planning or data.get("version") == 14
	var old_sharing: bool = old_evolution or data.get("version") == 15
	var old_scarcity: bool = old_sharing or data.get("version") == 16
	var old_economy: bool = old_scarcity or data.get("version") == 17
	var old_frontier: bool = old_economy or data.get("version") == 18
	var old_signals: bool = old_frontier or data.get("version") == 19
	var old_growth_learning: bool = old_signals or data.get("version") == 20
	var old_activity: bool = old_growth_learning or data.get("version") == 21
	var old_gameplay: bool = old_activity or data.get("version") == 22
	var old_distribution: bool = old_gameplay or data.get("version") == 23
	var old_recovery: bool = old_distribution or data.get("version") == 24
	var old_neural: bool = old_recovery or data.get("version") == 25
	var old_bridges: bool = old_neural or data.get("version") == 26
	var old_homeostasis: bool = old_bridges or data.get("version") == 27
	var old_routes: bool = old_homeostasis or data.get("version") == 28
	if (not old_routes and data.get("version") != VERSION) or not data.get("nodes") is Array or not data.get("stock") is Array:
		return false
	var incoming: Array = data.nodes.duplicate(true)
	if incoming.is_empty() or data.stock.size() != (3 if old_resources else MATERIALS.size()):
		return false
	for key in ["seed","rng","tick","bits","work","repairs"]:
		if not data.get(key) is int:
			return false
	if data.bits < 0 or data.tick < 0 or data.work < 0 or data.repairs < 0:
		return false
	for amount in data.stock:
		if not amount is int or amount < 0:
			return false
	if not data.get("deposits") is Dictionary or not data.get("events") is Array:
		return false
	var next_research: Dictionary = RESEARCH_START.duplicate()
	if not old_schema:
		if not data.get("research") is Dictionary:
			return false
		next_research = data.research.duplicate()
		for key in ["standard_samples","trial_samples","inventor","discovered_tick"]:
			if not next_research.get(key) is int:
				return false
		for key in ["standard_energy","trial_energy"]:
			if not next_research.get(key) is float or not is_finite(next_research[key]) or next_research[key] < 0.0:
				return false
		if next_research.standard_samples < 0 or next_research.trial_samples < 0:
			return false
		if next_research.discovered_tick < -1 or next_research.discovered_tick > data.tick:
			return false
		if next_research.discovered_tick == -1:
			if next_research.inventor != -1:
				return false
		elif next_research.inventor <= 0 or next_research.inventor >= incoming.size() or next_research.standard_samples < RESEARCH_SAMPLES or next_research.trial_samples < RESEARCH_SAMPLES:
			return false
	var index: Dictionary = {}
	var bound: float = 0.0
	var next_signals_ok: int = 0
	var next_signals_failed: int = 0
	for i in range(incoming.size()):
		var n = incoming[i]
		if not n is Dictionary or n.get("id") != i or not n.get("pos") is Vector2i:
			return false
		if not n.get("parent") is int or not n.get("kind") is String:
			return false
		if i == 0:
			if n.parent != -1 or n.pos != Vector2i.ZERO or n.kind != "core":
				return false
		elif n.parent < 0 or n.parent >= i or not COST.has(n.kind):
			return false
		elif (n.pos - incoming[n.parent].pos).length_squared() != 1:
			return false
		if n.kind == "processor_mk2" and next_research.discovered_tick < 0:
			return false
		if old_resources:
			n.retired = false
		if not n.get("retired") is bool or (i == 0 and n.retired):
			return false
		if not n.retired and (index.has(n.pos) or (i > 0 and incoming[n.parent].retired)):
			return false
		for key in ["health","heat","energy","charge"]:
			if not n.get(key) is float or not is_finite(n[key]) or n[key] < 0.0:
				return false
		if n.charge > storage_capacity(n.kind)+0.000001:
			return false
		if n.health > 100.0 or not n.get("work") is int or not n.get("born") is int:
			return false
		if n.work < 0 or n.born < 0 or n.born > data.tick:
			return false
		if legacy:
			n.tasks = [0,0]
			# Preserve historical work as legacy signal jobs, no retroactive rewards.
			n.completed = [0,n.work]
			n.policy = [0.0,0.0,0.0,0.0,0.0,0.0]
			n.trials = [0,0,0,0,0,0]
			n.action = 1
		for field in ["tasks","completed","policy","trials"]:
			if not n.get(field) is Array or n[field].size() != (2 if field in ["tasks","completed"] else 6):
				return false
			for value in n[field]:
				if field == "policy":
					if not value is float or not is_finite(value):
						return false
				elif not value is int or value < 0 or (field == "tasks" and value > TASK_CAP):
					return false
		if n.completed[0] + n.completed[1] != n.work or not n.get("action") is int or n.action < 0 or n.action > 2:
			return false
		if old_signals:
			n.signal_ok = 0
			n.signal_failed = 0
			n.signal_last_target = -1
			n.signal_last_tick = -1
		for field in ["signal_ok","signal_failed","signal_last_target","signal_last_tick"]:
			if not n.get(field) is int:
				return false
		if n.signal_ok < 0 or n.signal_failed < 0 or n.signal_ok+n.signal_failed > n.completed[1]:
			return false
		if n.signal_ok == 0:
			if n.signal_last_target != -1 or n.signal_last_tick != -1:
				return false
		elif n.signal_last_target < 0 or n.signal_last_target >= incoming.size() or n.signal_last_target == i or n.signal_last_tick < 0 or n.signal_last_tick > data.tick:
			return false
		next_signals_ok += n.signal_ok
		next_signals_failed += n.signal_failed
		if old_immune:
			n.infection = 0
			n.infection_age = 0
			n.isolated = false
			n.treatment = 0
			n.immunity = [0,0]
		if old_security:
			if not n.get("immunity") is Array or n.immunity.size() != 2:
				return false
			n.immunity.append(0)
			n.security_active = false
		if old_neural:
			_reset_neural(n)
		if old_homeostasis:
			n.neural_pressure = 0.0
			n.neural_stress = 0.0
		for field in ["neural_pressure","neural_stress"]:
			if not n.get(field) is float or not is_finite(n[field]) or n[field] < 0.0 or n[field] > 1.0:
				return false
		for field in ["neural","neural_in"]:
			if not n.get(field) is Array or n[field].size() != 3:
				return false
			for activation in n[field]:
				if not activation is float or not is_finite(activation) or activation < 0.0 or activation > 1.0:
					return false
		if not n.get("neural_gain") is float or not is_finite(n.neural_gain) or n.neural_gain < NEURAL_GAIN_MIN or n.neural_gain > NEURAL_GAIN_MAX:
			return false
		if not n.get("neural_activity") is float or not is_finite(n.neural_activity) or n.neural_activity < 0.0 or n.neural_activity > 1.0:
			return false
		if not n.get("neural_last_tick") is int or not n.get("neural_last_target") is int:
			return false
		if n.neural_last_tick < -1 or n.neural_last_tick > data.tick or n.neural_last_target < -1 or n.neural_last_target >= incoming.size() or n.neural_last_target == i or (n.neural_last_tick == -1) != (n.neural_last_target == -1):
			return false
		if old_distribution:
			n.cooling_active = false
		if not n.get("cooling_active") is bool or (n.cooling_active and (n.kind != "cooler" or n.retired or n.health <= 0.0)):
			return false
		if not n.get("security_active") is bool or (n.security_active and (n.kind != "security" or n.retired or n.health <= 0.0 or n.infection != 0)):
			return false
		for key in ["infection","infection_age","treatment"]:
			if not n.get(key) is int or n[key] < 0:
				return false
		if n.infection >= INFECTION_NAMES.size() or not n.get("isolated") is bool:
			return false
		if old_evolution:
			n.phenotype = 0
			n.care_ticks = n.treatment
			n.care_memory = [0.0,0.0,0.0]
		if old_sharing:
			n.peer_mask = 0
		if not n.get("peer_mask") is int or n.peer_mask < 0 or n.peer_mask > 63:
			return false
		if not n.get("phenotype") is int or n.phenotype < 0 or n.phenotype >= PHENOTYPE_NAMES.size():
			return false
		if n.treatment >= treatment_target(n.phenotype) or not n.get("care_ticks") is int or n.care_ticks < 0 or n.treatment > 2*n.care_ticks:
			return false
		if not n.get("care_memory") is Array or n.care_memory.size() != INFECTION_NAMES.size()-1:
			return false
		for duration in n.care_memory:
			if not duration is float or not is_finite(duration) or duration < 0.0:
				return false
		if n.infection == 0 and (n.phenotype != 0 or n.care_ticks != 0):
			return false
		if not n.isolated and n.care_ticks != 0:
			return false
		if not n.get("immunity") is Array or n.immunity.size() != INFECTION_NAMES.size()-1:
			return false
		for level in n.immunity:
			if not level is int or level < 0 or level > 3:
				return false
		if n.infection == 0 and (n.infection_age != 0 or n.isolated or n.treatment != 0):
			return false
		if n.infection > 0 and (n.retired or n.infection_age > data.tick or (not n.isolated and n.treatment != 0)):
			return false
		if n.retired:
			if n.health != 0.0 or n.energy != 0.0 or n.charge != 0.0:
				return false
		else:
			index[n.pos] = i
			bound = maxf(bound, Vector2(n.pos).length())
	for pos in data.deposits:
		var d = data.deposits[pos]
		if not pos is Vector2i or not d is Array or d.size() != 2:
			return false
		if not d[0] is int or d[0] < 0 or d[0] > 2 or not d[1] is int or d[1] < 0:
			return false
	var next_deep: Dictionary = {}
	if not old_resources:
		if not data.get("deep_deposits") is Dictionary:
			return false
		for pos in data.deep_deposits:
			var d = data.deep_deposits[pos]
			if not pos is Vector2i or not d is Array or d.size() != 2:
				return false
			if not d[0] is int or d[0] < 3 or d[0] >= MATERIALS.size() or not d[1] is int or d[1] < 0:
				return false
			if not data.deposits.has(pos) or data.deposits[pos][1] != 0:
				return false
		next_deep = data.deep_deposits.duplicate(true)
	for event in data.events:
		if not event is String:
			return false
	var next_hubs: Dictionary = {}
	var next_delivered: int = 0
	if not old_hubs:
		if not data.get("hub_stock") is Dictionary or not data.get("delivered") is int or data.delivered < 0:
			return false
		next_delivered = data.delivered
		for id in data.hub_stock:
			if not id is int or id <= 0 or id >= incoming.size() or incoming[id].retired or incoming[id].kind != "hub":
				return false
			var values = data.hub_stock[id]
			if not values is Array or values.size() != MATERIALS.size():
				return false
			for amount in values:
				if not amount is int or amount < 0 or amount > HUB_CAPACITY:
					return false
			if _stock_count(values) > HUB_CAPACITY:
				return false
			next_hubs[id] = values.duplicate()
	for n in incoming:
		if n.kind == "hub" and not n.retired and not next_hubs.has(n.id):
			return false
	var next_parts: Dictionary = {}
	var next_returned: int = 0
	var next_returned_parts: int = 0
	if old_parts:
		for id in next_hubs:
			next_parts[id] = {}
	else:
		if not data.get("hub_parts") is Dictionary or data.hub_parts.size() != next_hubs.size():
			return false
		for field in ["returned","returned_parts"]:
			if not data.get(field) is int or data[field] < 0:
				return false
		next_returned = data.returned
		next_returned_parts = data.returned_parts
		for id in data.hub_parts:
			if not next_hubs.has(id) or not data.hub_parts[id] is Dictionary:
				return false
			var local: Dictionary = data.hub_parts[id]
			for kind in local:
				if not COST.has(kind) or (kind == "processor_mk2" and next_research.discovered_tick < 0) or not local[kind] is int or local[kind] < 0 or local[kind] > HUB_PART_CAPACITY:
					return false
			if _part_count(local) > HUB_PART_CAPACITY:
				return false
			next_parts[id] = local.duplicate()
	var next_auto: Dictionary = {}
	var next_orders: int = 0
	var next_local_mined: int = 0
	if not old_auto:
		if not data.get("hub_auto") is Dictionary:
			return false
		for field in ["auto_orders","local_mined"]:
			if not data.get(field) is int or data[field] < 0:
				return false
		next_orders = data.auto_orders
		next_local_mined = data.local_mined
		for id in data.hub_auto:
			var kind = data.hub_auto[id]
			if not next_hubs.has(id) or not COST.has(kind) or (kind == "processor_mk2" and next_research.discovered_tick < 0):
				return false
			next_auto[id] = kind
	var next_inventory: Dictionary = {}
	var next_jobs: Array = []
	if not old_inventory:
		if not data.get("inventory") is Dictionary or not data.get("jobs") is Array or data.jobs.size() > MAX_JOBS:
			return false
		for kind in data.inventory:
			if not COST.has(kind) or (kind == "processor_mk2" and next_research.discovered_tick < 0):
				return false
			if not data.inventory[kind] is int or data.inventory[kind] < 0:
				return false
		next_inventory = data.inventory.duplicate()
		var reserved: Dictionary = {}
		var replacements: Dictionary = {}
		var validated_jobs: Array = data.jobs.duplicate(true)
		var seen_workers: Dictionary = {}
		for job in validated_jobs:
			if not job is Dictionary or not COST.has(job.get("kind")) or (job.kind == "processor_mk2" and next_research.discovered_tick < 0):
				return false
			if not job.get("pos") is Vector2i or not job.get("mode") in ["fabricate","place","replace","supply","return","return_part"]:
				return false
			for key in ["worker","target","done","total"]:
				if not job.get(key) is int:
					return false
			if job.worker < 0 or job.worker >= incoming.size() or incoming[job.worker].retired or job.done < 0 or job.done >= job.total:
				return false
			if seen_workers.has(job.worker) and job.done != 0:
				return false
			seen_workers[job.worker] = true
			if old_parts:
				if job.mode in ["return","return_part"]:
					return false
				# Existing pending fabrications retain their original central output.
				job.source = 0
			if not job.get("source") is int or (job.source != 0 and not next_hubs.has(job.source)):
				return false
			if job.mode in ["return","return_part"]:
				if job.source != job.worker or not next_hubs.has(job.worker) or job.target != -1 or job.pos != incoming[job.worker].pos or job.total != _delivery_duration(job.pos):
					return false
				if job.mode == "return":
					if job.kind != "hub" or not job.get("cargo") is Array or job.cargo.size() != MATERIALS.size():
						return false
					for amount in job.cargo:
						if not amount is int or amount < 0 or amount > HUB_CAPACITY:
							return false
					if _stock_count(job.cargo) <= 0 or _stock_count(job.cargo) > HUB_CAPACITY:
						return false
			elif job.mode == "supply":
				if job.source != 0 or not next_hubs.has(job.worker) or job.target != -1 or job.pos != incoming[job.worker].pos or job.total != _delivery_duration(job.pos):
					return false
			elif job.mode == "fabricate":
				if job.source not in [0,job.worker] or (job.worker != 0 and not next_hubs.has(job.worker)) or job.target != -1 or job.pos != incoming[job.worker].pos or job.total not in [FABRICATE_TICKS,LEGACY_FABRICATE_TICKS]:
					return false
			elif job.mode == "place":
				if job.target != -1 or index.has(job.pos) or reserved.has(job.pos) or (job.pos-incoming[job.worker].pos).length_squared() != 1 or not _valid_install_duration(job.total,job.pos,incoming[job.source].pos):
					return false
				reserved[job.pos] = true
			else:
				if job.target <= 0 or job.target >= incoming.size() or replacements.has(job.target):
					return false
				var target: Dictionary = incoming[job.target]
				if target.retired or target.parent != job.worker or target.pos != job.pos or not is_processor(target.kind) or not is_processor(job.kind) or target.kind == job.kind or not _valid_install_duration(job.total,job.pos,incoming[job.source].pos):
					return false
				replacements[job.target] = true
		next_jobs = validated_jobs
	# Recheck combined storage + reserved delivery + possible fab refunds.
	for id in next_hubs:
		var committed: int = _stock_count(next_hubs[id])
		var part_committed: int = _part_count(next_parts[id])
		for job in next_jobs:
			if job.worker == id and (job.mode == "supply" or (job.mode == "fabricate" and job.done == 0)):
				committed += _material_count(COST[job.kind])
			elif job.worker == id and job.mode == "return":
				committed += _stock_count(job.cargo)
			if job.source == id and job.mode in ["fabricate","place","replace","return_part"]:
				part_committed += 1
		if committed > HUB_CAPACITY or part_committed > HUB_PART_CAPACITY:
			return false
	var next_outbreak: Dictionary = OUTBREAK_START.duplicate()
	if not old_immune:
		if not data.get("outbreak") is Dictionary:
			return false
		for key in OUTBREAK_START:
			if not data.outbreak.get(key) is int or data.outbreak[key] < (-1 if key == "started" else 0):
				return false
			next_outbreak[key] = data.outbreak[key]
		var active: int = 0
		for n in incoming:
			if n.infection > 0:
				active += 1
		if next_outbreak.started > data.tick or next_outbreak.peak < active or next_outbreak.cases < active or next_outbreak.recovered > next_outbreak.cases or next_outbreak.detected > next_outbreak.cases:
			return false
		if active > 0 and next_outbreak.started < 0:
			return false
	var next_history: Array = []
	var next_prospect: int = 0
	var next_reroutes: int = 0
	if not old_history:
		if not data.get("history") is Array or data.history.size() > HISTORY_CAP:
			return false
		for field in ["prospected","reroutes"]:
			if not data.get(field) is int or data[field] < 0:
				return false
		var last_tick: int = -1
		for sample in data.history:
			if not sample is Dictionary:
				return false
			for field in ["tick","components","bits","work","infected","prospected","reroutes"]:
				if not sample.get(field) is int or sample[field] < 0:
					return false
			if sample.tick <= last_tick or sample.tick > data.tick or sample.components < 1 or sample.infected > sample.components:
				return false
			last_tick = sample.tick
		next_history = data.history.duplicate(true)
		next_prospect = data.prospected
		next_reroutes = data.reroutes
	var next_extractor: int = 0
	if not old_extractor:
		if not data.get("extracted") is int or data.extracted < 0 or data.extracted > next_prospect:
			return false
		next_extractor = data.extracted
	var next_regions: Dictionary = {}
	var next_power_builds: int = 0
	if not old_planning:
		if not data.get("power_regions") is Dictionary or data.power_regions.size() > MAX_POWER_REGIONS or not data.get("power_builds") is int or data.power_builds < 0:
			return false
		next_power_builds = data.power_builds
		for id in data.power_regions:
			if not id is int or id < 0 or id >= incoming.size() or incoming[id].retired:
				return false
			var sample = data.power_regions[id]
			if not sample is Dictionary or not sample.get("samples") is int or sample.samples < 0 or sample.samples >= POWER_WINDOW:
				return false
			for field in ["low","high","hot"]:
				if not sample.get(field) is int or sample[field] < 0 or sample[field] > sample.samples:
					return false
			if sample.low+sample.high > sample.samples or not sample.get("sum") is float or not is_finite(sample.sum) or sample.sum < 0.0 or not sample.get("decision") is String:
				return false
			next_regions[id] = sample.duplicate()
	var next_mutation: bool = false
	var next_adaptive: bool = false
	var next_mutations: int = 0
	var next_intensive: int = 0
	if not old_evolution:
		for field in ["mutation_enabled","adaptive_care"]:
			if not data.get(field) is bool:
				return false
		for field in ["mutations","intensive"]:
			if not data.get(field) is int or data[field] < 0:
				return false
		if data.mutations > next_outbreak.cases:
			return false
		next_mutation = data.mutation_enabled
		next_adaptive = data.adaptive_care
		next_mutations = data.mutations
		next_intensive = data.intensive
	var next_sharing: bool = false
	var next_peer_sent: int = 0
	var next_peer_learned: int = 0
	if not old_sharing:
		if not data.get("sharing_enabled") is bool:
			return false
		for field in ["peer_sent","peer_learned"]:
			if not data.get(field) is int or data[field] < 0:
				return false
		if data.peer_learned > data.peer_sent:
			return false
		next_sharing = data.sharing_enabled
		next_peer_sent = data.peer_sent
		next_peer_learned = data.peer_learned
	var next_drought: int = 0
	var next_emergency: int = 0
	var next_reclaimed: int = 0
	if not old_scarcity:
		for field in ["copper_drought","emergency_surveys","reclaimed_leaves"]:
			if not data.get(field) is int or data[field] < 0:
				return false
		if data.copper_drought > data.tick or data.emergency_surveys > next_prospect or data.reclaimed_leaves > incoming.size():
			return false
		next_drought = data.copper_drought
		next_emergency = data.emergency_surveys
		next_reclaimed = data.reclaimed_leaves
	var next_withheld: int = 0
	var next_service: int = 0
	if not old_economy:
		for field in ["withheld_bits","service_total"]:
			if not data.get(field) is int or data[field] < 0:
				return false
		if data.withheld_bits > data.work:
			return false
		next_withheld = data.withheld_bits
		next_service = data.service_total
	var next_diagnostic_surveys: int = 0
	var next_growth_decision: String = "Observing frontier"
	if not old_frontier:
		if not data.get("diagnostic_surveys") is int or data.diagnostic_surveys < 0 or data.diagnostic_surveys > data.work or not data.get("growth_decision") is String or data.growth_decision.length() > 160:
			return false
		next_diagnostic_surveys = data.diagnostic_surveys
		next_growth_decision = data.growth_decision
	var next_neural_enabled: bool = true
	var next_neural_messages: int = 0
	var next_neural_attempts: int = 0
	if not old_neural:
		if not data.get("neural_enabled") is bool or not data.get("neural_messages") is int or not data.get("neural_relay_attempts") is int:
			return false
		if data.neural_messages < 0 or data.neural_relay_attempts < 0 or data.neural_messages > next_signals_ok+data.neural_relay_attempts:
			return false
		next_neural_enabled = data.neural_enabled
		next_neural_messages = data.neural_messages
		next_neural_attempts = data.neural_relay_attempts
	var next_bridges: Dictionary = {}
	var next_bridge_peers: Dictionary = {}
	var next_bridge_cooldown: Dictionary = {}
	var next_bridges_built: int = 0
	var next_bridges_pruned: int = 0
	if not old_bridges:
		if not data.get("neural_bridges") is Dictionary or data.neural_bridges.size() > BRIDGE_CAP or not data.get("neural_bridge_cooldown") is Dictionary or data.neural_bridge_cooldown.size() > BRIDGE_COOLDOWN_CAP:
			return false
		for field in ["neural_bridges_built","neural_bridges_pruned"]:
			if not data.get(field) is int or data[field] < 0:
				return false
		if data.neural_bridges_built-data.neural_bridges_pruned != data.neural_bridges.size():
			return false
		for key in data.neural_bridges:
			if not key is Vector2i or key.x < 0 or key.y <= key.x or key.y >= incoming.size() or next_bridge_peers.get(key.x,[]).size() >= BRIDGE_DEGREE or next_bridge_peers.get(key.y,[]).size() >= BRIDGE_DEGREE:
				return false
			if (incoming[key.x].pos-incoming[key.y].pos).length_squared() != 1:
				return false
			var record = data.neural_bridges[key]
			if not record is Dictionary:
				return false
			for field in ["since","attempts","delivered","windows"]:
				if not record.get(field) is int or record[field] < 0:
					return false
			if record.since > data.tick or record.delivered > record.attempts or record.attempts > next_neural_attempts:
				return false
			if not record.get("weight") is float or not is_finite(record.weight) or record.weight < 0.35 or record.weight > 1.0 or not record.get("utility") is float or not is_finite(record.utility) or record.utility < 0.0 or record.utility > float(record.delivered):
				return false
			next_bridges[key] = record.duplicate()
			_bridge_add_peer(next_bridge_peers,key.x,key.y)
			_bridge_add_peer(next_bridge_peers,key.y,key.x)
		for key in data.neural_bridge_cooldown:
			if not key is Vector2i or key.x < 0 or key.y <= key.x or key.y >= incoming.size() or not data.neural_bridge_cooldown[key] is int or data.neural_bridge_cooldown[key] < 0 or data.neural_bridge_cooldown[key] > data.tick+BRIDGE_RETRY:
				return false
		next_bridge_cooldown = data.neural_bridge_cooldown.duplicate()
		next_bridges_built = data.neural_bridges_built
		next_bridges_pruned = data.neural_bridges_pruned
	var next_route_trial: Dictionary = {}
	var next_route_cooldown: Dictionary = {}
	var next_routes_started: int = 0
	var next_routes_retained: int = 0
	var next_routes_reversed: int = 0
	var next_routes_interrupted: int = 0
	if not old_routes:
		for field in ["routes_started","routes_retained","routes_reversed","routes_interrupted"]:
			if not data.get(field) is int or data[field] < 0:
				return false
		if not data.get("route_trial") is Dictionary or not data.get("route_cooldown") is Dictionary or data.route_cooldown.size() > 64:
			return false
		if data.routes_started != data.routes_retained+data.routes_reversed+data.routes_interrupted+int(not data.route_trial.is_empty()):
			return false
		next_routes_started = data.routes_started
		next_routes_retained = data.routes_retained
		next_routes_reversed = data.routes_reversed
		next_routes_interrupted = data.routes_interrupted
		for id in data.route_cooldown:
			if not id is int or id <= 0 or id >= incoming.size() or not data.route_cooldown[id] is int or data.route_cooldown[id] < 0 or data.route_cooldown[id] > data.tick+ROUTE_RETRY:
				return false
		next_route_cooldown = data.route_cooldown.duplicate()
		if not data.route_trial.is_empty():
			var rt: Dictionary = data.route_trial
			for field in ["id","old","candidate","phase","samples"]:
				if not rt.get(field) is int or rt[field] < 0:
					return false
			if rt.id <= 0 or rt.id >= incoming.size() or rt.old >= rt.id or rt.candidate >= rt.id or rt.old == rt.candidate or rt.phase > 1 or rt.samples >= ROUTE_WINDOW:
				return false
			if incoming[rt.id].parent != (rt.old if rt.phase == 0 else rt.candidate) or (incoming[rt.id].pos-incoming[rt.old].pos).length_squared() != 1 or (incoming[rt.id].pos-incoming[rt.candidate].pos).length_squared() != 1:
				return false
			if not rt.get("members") is Array or rt.members.size() < 3 or rt.members.size() > ROUTE_MAX_MEMBERS or not rt.id in rt.members or not rt.old in rt.members or not rt.candidate in rt.members:
				return false
			for field in ["parents","kinds","baseline","tested"]:
				if not rt.get(field) is Array or rt[field].size() != rt.members.size():
					return false
			var last_member: int = -1
			for i in range(rt.members.size()):
				var member = rt.members[i]
				if not member is int or member <= last_member or member >= incoming.size() or not rt.parents[i] is int or rt.parents[i] < -1 or rt.parents[i] >= member or not rt.kinds[i] is String:
					return false
				if member == rt.id and rt.parents[i] != rt.old:
					return false
				last_member = member
				for field in ["baseline","tested"]:
					var score = rt[field][i]
					var limit: int = (rt.samples if rt.phase == 0 else ROUTE_WINDOW) if field == "baseline" else (rt.samples if rt.phase == 1 else 0)
					if not score is float or not is_finite(score) or score < 0.0 or score > float(limit)+0.00001:
						return false
			next_route_trial = rt.duplicate(true)
	var next_recovery_active: bool = false
	var next_recovery_wait: int = 0
	var next_remote_rings: Array = [0,0,0]
	var next_remote_offsets: Array = [0,0,0]
	var next_remote_units: Array = [0,0,0]
	var next_remote_trips: int = 0
	if not old_recovery:
		if not data.get("recovery_active") is bool or not data.get("recovery_wait") is int or data.recovery_wait < 0 or data.recovery_wait > RECOVERY_WAIT:
			return false
		if not data.get("remote_trips") is int or data.remote_trips < 0 or data.remote_trips > data.tick:
			return false
		for field in ["remote_rings","remote_offsets","remote_units"]:
			if not data.get(field) is Array or data[field].size() != 3:
				return false
			for value in data[field]:
				if not value is int or value < 0:
					return false
		for i in range(3):
			if data.remote_rings[i] > 100000000 or data.remote_offsets[i] >= maxi(1,8*data.remote_rings[i]) or data.remote_units[i] > RECOVERY_LOAD*data.remote_trips:
				return false
		if data.remote_units[0]+data.remote_units[1]+data.remote_units[2] > RECOVERY_LOAD*data.remote_trips:
			return false
		next_recovery_active = data.recovery_active
		next_recovery_wait = data.recovery_wait
		next_remote_rings = data.remote_rings.duplicate()
		next_remote_offsets = data.remote_offsets.duplicate()
		next_remote_units = data.remote_units.duplicate()
		next_remote_trips = data.remote_trips
	var next_growth_trials: Dictionary = {}
	var next_growth_experience: Dictionary = {}
	var next_growth_learning_enabled: bool = false
	var next_growth_mode: int = 0
	var next_demand_power: bool = true
	if not old_distribution:
		if not data.get("demand_power_enabled") is bool:
			return false
		next_demand_power = data.demand_power_enabled
	if not old_gameplay:
		if not data.get("growth_mode") is int or data.growth_mode < 0 or data.growth_mode >= GROWTH_MODES.size():
			return false
		next_growth_mode = data.growth_mode
	if not old_activity:
		if not data.get("growth_learning_enabled") is bool:
			return false
		next_growth_learning_enabled = data.growth_learning_enabled
	if not old_growth_learning:
		if not data.get("growth_trials") is Dictionary or data.growth_trials.size() > GROWTH_TRIAL_LIMIT or not data.get("growth_experience") is Dictionary or data.growth_experience.size() > COST.size():
			return false
		for id in data.growth_trials:
			if not id is int or id <= 0 or id >= incoming.size():
				return false
			var trial = data.growth_trials[id]
			if not trial is Dictionary or not COST.has(trial.get("kind")) or not trial.get("samples") is int or not trial.get("powered") is int:
				return false
			if trial.samples < 0 or trial.samples >= GROWTH_TRIAL_SAMPLES or trial.powered < 0 or trial.powered > trial.samples:
				return false
			var record: Dictionary = trial.duplicate()
			if old_activity:
				record.observed_ticks = 0
				record.active_ticks = 0
			if not record.get("observed_ticks") is int or not record.get("active_ticks") is int or record.observed_ticks < 0 or record.active_ticks < 0 or record.active_ticks > record.observed_ticks or record.observed_ticks > data.tick:
				return false
			next_growth_trials[id] = record
		for kind in data.growth_experience:
			var experience = data.growth_experience[kind]
			if not COST.has(kind) or not experience is Dictionary or not experience.get("count") is int or experience.count < 1 or experience.count > incoming.size() or not experience.get("sum") is float or not is_finite(experience.sum) or experience.sum < 0.0 or experience.sum > float(experience.count)+0.000001:
				return false
			var record: Dictionary = experience.duplicate()
			if old_activity:
				record.activity_count = 0
				record.activity_sum = 0.0
			if not record.get("activity_count") is int or record.activity_count < 0 or record.activity_count > record.count or not record.get("activity_sum") is float or not is_finite(record.activity_sum) or record.activity_sum < 0.0 or record.activity_sum > float(record.activity_count)+0.000001:
				return false
			next_growth_experience[kind] = record
	seed_value = data.seed
	rng.seed = seed_value
	rng.state = data.rng
	tick = data.tick
	bits = data.bits
	stock = data.stock.duplicate()
	while stock.size() < MATERIALS.size():
		stock.append(0)
	nodes = incoming.duplicate(true)
	deposits = data.deposits.duplicate(true)
	deep_deposits = next_deep
	events = data.events.duplicate()
	work_total = data.work
	repairs = data.repairs
	research = next_research
	inventory = next_inventory
	hub_stock = next_hubs
	hub_parts = next_parts
	hub_auto = next_auto
	auto_orders = next_orders
	local_mined = next_local_mined
	power_regions = next_regions
	power_builds = next_power_builds
	mutation_enabled = next_mutation
	adaptive_care = next_adaptive
	mutation_total = next_mutations
	intensive_total = next_intensive
	sharing_enabled = next_sharing
	peer_sent = next_peer_sent
	peer_learned = next_peer_learned
	peer_pending.clear()
	copper_drought = next_drought
	neural_enabled = next_neural_enabled
	neural_messages = next_neural_messages
	neural_relay_attempts = next_neural_attempts
	neural_bridges = next_bridges
	neural_bridge_peers = next_bridge_peers
	neural_bridge_cooldown = next_bridge_cooldown
	neural_bridges_built = next_bridges_built
	neural_bridges_pruned = next_bridges_pruned
	route_trial = next_route_trial
	route_cooldown = next_route_cooldown
	routes_started = next_routes_started
	routes_retained = next_routes_retained
	routes_reversed = next_routes_reversed
	routes_interrupted = next_routes_interrupted
	neural_pending.clear()
	recovery_active = next_recovery_active
	recovery_wait = next_recovery_wait
	remote_rings = next_remote_rings
	remote_offsets = next_remote_offsets
	remote_units = next_remote_units
	remote_trips = next_remote_trips
	emergency_surveys = next_emergency
	reclaimed_leaves = next_reclaimed
	withheld_bits = next_withheld
	service_total = next_service
	diagnostic_surveys = next_diagnostic_surveys
	growth_decision = next_growth_decision
	growth_trials = next_growth_trials
	growth_experience = next_growth_experience
	growth_learning_enabled = next_growth_learning_enabled
	growth_mode = next_growth_mode
	demand_power_enabled = next_demand_power
	first_child.clear()
	next_child.clear()
	order_workers.clear()
	growth_outgoing.clear()
	signal_pending.clear()
	signals_ok = next_signals_ok
	signals_failed = next_signals_failed
	emergency_candidates.clear()
	emergency_survey_done = false
	returned_total = next_returned
	returned_parts = next_returned_parts
	delivered_total = next_delivered
	jobs = next_jobs
	outbreak = next_outbreak
	history = next_history
	prospect_total = next_prospect
	reroutes = next_reroutes
	extractor_total = next_extractor
	occupied = index
	spatial.clear()
	for pos in occupied:
		spatial.put(pos,occupied[pos])
	deposit_spatial.clear()
	for pos in deposits:
		deposit_spatial.put(pos,0)
	radius = bound
	return true
