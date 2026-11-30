extends RefCounted
## Diagnostic-only JSON. Never replaces a native save.
const FORMAT = 1
const DIRECTORY = "user://monitor"
const Model = preload("res://src/organism.gd")

static func json_value(value: Variant) -> Variant:
	match typeof(value):
		TYPE_VECTOR2I, TYPE_VECTOR2:
			return [value.x,value.y]
		TYPE_DICTIONARY:
			var result: Dictionary = {}
			for key in value:
				var name: String = "%d,%d" % [key.x,key.y] if key is Vector2i else str(key)
				result[name] = json_value(value[key])
			return result
		TYPE_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY, TYPE_PACKED_STRING_ARRAY:
			var result: Array = []
			for item in value:
				result.append(json_value(item))
			return result
		TYPE_INT:
			# Preserve large exact integers even in JSON readers using doubles.
			return str(value) if value > 9007199254740991 or value < -9007199254740991 else value
		TYPE_FLOAT:
			return value if is_finite(value) else null
	return value

static func summarize(model) -> Dictionary:
	var kinds: Dictionary = {}
	var totals: Dictionary = {"occupied":model.occupied.size(),"historical":model.nodes.size(),"living":0,"failed":0,"retired":0,"powered":0,"infected":0,"isolated":0,"hot":0,"stored_energy":0.0,"pending_diagnostic":0,"pending_signal":0}
	for n in model.nodes:
		var row: Dictionary = kinds.get(n.kind,{"living":0,"failed":0,"retired":0,"powered":0,"work":0,"health_sum":0.0,"energy_sum":0.0})
		row.work += n.work
		if n.retired:
			totals.retired += 1
			row.retired += 1
		elif n.health <= 0.0:
			totals.failed += 1
			row.failed += 1
		else:
			totals.living += 1
			row.living += 1
			row.health_sum += n.health
			row.energy_sum += n.energy
			if n.energy >= 0.1:
				totals.powered += 1
				row.powered += 1
			totals.infected += int(n.infection > 0)
			totals.isolated += int(n.isolated)
			totals.hot += int(n.heat >= 38.0)
		totals.stored_energy += n.charge
		totals.pending_diagnostic += n.tasks[0]
		totals.pending_signal += n.tasks[1]
		kinds[n.kind] = row
	var surface_remaining: Array = [0,0,0,0,0,0,0]
	var deep_remaining: Array = [0,0,0,0,0,0,0]
	for vein in model.deposits.values():
		surface_remaining[vein[0]] += vein[1]
	for vein in model.deep_deposits.values():
		deep_remaining[vein[0]] += vein[1]
	var resources: Dictionary = {}
	for i in range(Model.MATERIALS.size()):
		resources[Model.MATERIALS[i]] = {"central":model.stock[i],"known_surface_remaining":surface_remaining[i],"known_deep_remaining":deep_remaining[i]}
		if i < 3:
			resources[Model.MATERIALS[i]]["recovery_goal"] = model.recovery_goal(i)
	return {"population":totals,"by_kind":kinds,"resources":resources,"treasury_target":model.treasury_target(),"spendable_bits":maxi(0,model.bits-Model.REPAIR_BITS),"spendable_copper":maxi(0,model.stock[0]-Model.REPAIR_COPPER),"signals_ok":model.signals_ok,"signals_failed":model.signals_failed,"neural_enabled":model.neural_enabled,"neural_messages":model.neural_messages,"neural_relay_attempts":model.neural_relay_attempts,"neural_paths":model.neural_bridges.size(),"neural_paths_formed":model.neural_bridges_built,"neural_paths_pruned":model.neural_bridges_pruned,"routes_started":model.routes_started,"routes_retained":model.routes_retained,"routes_reversed":model.routes_reversed,"routes_interrupted":model.routes_interrupted,"neural_multi_peer_nodes":model.neural_bridge_peers.values().filter(func(peers): return peers.size() > 1).size(),"active_workers":model.active_workers(),"radius":model.radius,"recovery_active":model.recovery_active,"growth_policy":Model.GROWTH_MODES[model.growth_mode]}

static func report(model, runtime: Dictionary, samples: Array) -> Dictionary:
	if model.step_pending or model.power_phase != 0:
		return {}
	var state: Dictionary = model.snapshot()
	# Exact RNG and seed values are explicitly decimal strings.
	state.seed = str(state.seed)
	state.rng = str(state.rng)
	var ledger_valid: bool = runtime.get("last_completed_power_tick",-1) == model.tick
	var ledger: Dictionary = model.power.duplicate() if ledger_valid else {}
	if ledger_valid:
		ledger["residual"] = ledger.generated+ledger.stored_before-ledger.stored_after-ledger.used-ledger.lost-ledger.unused
	return json_value({"format":"evolvium-system-monitor","format_version":FORMAT,"save_schema":Model.VERSION,"captured_utc":Time.get_datetime_string_from_system(true)+"Z","notes":{"state":"Complete native snapshot represented as JSON; diagnostic only, not a directly loadable native save.","coordinates":"Vector2i values are [x,y]; coordinate map keys are x,y; component map keys are decimal IDs.","integers":"Seed and RNG, and any integer outside JSON safe range, are decimal strings.","power":"Last completed tick in this session only; empty if not available after load. Not cumulative.","history":"Saved model history and recent in-session samples are bounded; not lifetime tick-by-tick logs."},"materials":Model.MATERIALS,"recipes_bits_then_materials":Model.COST,"rules":{"growth_modes":Model.GROWTH_MODES,"growth_reserves":Model.GROWTH_RESERVE,"growth_cadence":Model.GROWTH_CADENCE,"repair_bits":Model.REPAIR_BITS,"repair_copper":Model.REPAIR_COPPER,"fabrication_ticks":Model.FABRICATE_TICKS,"installation_ticks":Model.INSTALL_TICKS,"distance_ticks":Model.DISTANCE_TICKS,"core_power":Model.CORE_POWER,"collector_power":Model.COLLECTOR_POWER,"link_efficiency":Model.LINK_EFFICIENCY,"recovery_interval":Model.RECOVERY_INTERVAL,"recovery_load":Model.RECOVERY_LOAD},"runtime":runtime,"summary":summarize(model),"last_completed_power":ledger,"session_samples":samples,"state":state})

static func write(model, runtime: Dictionary, samples: Array, path: String) -> Error:
	if model.step_pending or model.power_phase != 0:
		return ERR_BUSY
	var data: Dictionary = report(model,runtime,samples)
	if data.is_empty():
		return ERR_INVALID_DATA
	var absolute: String = ProjectSettings.globalize_path(path)
	var err: Error = DirAccess.make_dir_recursive_absolute(absolute.get_base_dir())
	if err != OK:
		return err
	var file = FileAccess.open(path+".tmp",FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data,"\t",true,true)+"\n")
	file.flush()
	err = file.get_error()
	file.close()
	if err != OK:
		return err
	return DirAccess.rename_absolute(absolute+".tmp",absolute)
