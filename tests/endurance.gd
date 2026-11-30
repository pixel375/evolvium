extends SceneTree
const Model = preload("res://src/organism.gd")
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var target: int = 10000
	for arg in OS.get_cmdline_user_args():
		if arg.is_valid_int():
			target = clampi(int(arg),1000,100000)
	var sim = Model.new(2026)
	if "--no-growth-learning" in OS.get_cmdline_user_args():
		sim.growth_learning_enabled = false
	if "--no-neural" in OS.get_cmdline_user_args():
		sim.set_neural_enabled(false)
	if "--equal-power" in OS.get_cmdline_user_args():
		sim.demand_power_enabled = false
	print("Endurance construction learning=",sim.growth_learning_enabled," growth mode=",Model.GROWTH_MODES[sim.growth_mode]," demand power=",sim.demand_power_enabled)
	var start: int = Time.get_ticks_usec()
	for i in range(target):
		sim.step()
		var p: Dictionary = sim.power
		if absf(p.generated+p.stored_before-p.used-p.lost-p.unused-p.stored_after) > 0.002:
			push_error("Endurance ledger failure at %d" % sim.tick)
			quit(1)
			return
		if (i+1)%1000 == 0:
			print("Endurance tick=",sim.tick," active=",sim.occupied.size()," historical=",sim.nodes.size()," bits=",sim.bits," target=",sim.treasury_target()," withheld=",sim.withheld_bits," services=",sim.service_total," stock=",sim.stock," recovery=",sim.recovery_active," remote_trips=",sim.remote_trips," remote_units=",sim.remote_units," copper=",sim.stock[0]," copper_target=",sim.copper_target()," pressure=",sim.copper_drought," mapped=",sim.diagnostic_surveys," signal_ok=",sim.signals_ok," signal_failed=",sim.signals_failed," neural_messages=",sim.neural_messages," neural_relays=",sim.neural_relay_attempts," paths=",sim.neural_bridges.size()," paths_formed=",sim.neural_bridges_built," paths_pruned=",sim.neural_bridges_pruned," route_started=",sim.routes_started," route_retained=",sim.routes_retained," route_reversed=",sim.routes_reversed," route_interrupted=",sim.routes_interrupted," frontier=",sim.growth_decision," deployment_trials=",sim.growth_trials.size()," deployment_experience=",sim.growth_experience," surveys=",sim.emergency_surveys," reclaimed=",sim.reclaimed_leaves," elapsed_us=",Time.get_ticks_usec()-start)
			var copy = Model.new(0)
			if not copy.restore(sim.snapshot()) or copy.snapshot() != sim.snapshot():
				push_error("Endurance snapshot mismatch at %d" % sim.tick)
				quit(1)
				return
	print("Endurance PASS ticks=",target)
	quit(0)
