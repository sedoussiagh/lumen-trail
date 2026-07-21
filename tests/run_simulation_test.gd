extends SceneTree

const RunSimulation = preload("res://src/core/simulation/run_simulation.gd")

var failures: Array[String] = []


func _init() -> void:
	var settings: Dictionary = _load_lab_settings()
	_test_guide_affects_caravan_and_shadow(settings)
	_test_anchor_slows_every_entity_in_area(settings)
	_test_signal_cancellation_locks_after_crossing(settings)
	_test_lastlight_slows_threats(settings)
	_test_beacon_affects_caravan_and_shadow(settings)
	_test_beacon_radius_latches_entities(settings)
	_test_lastlight_rewards_shared_risk(settings)
	_test_same_commands_produce_same_snapshot(settings)
	_test_run_reaches_success_with_remaining_lanterns(settings)
	if failures.is_empty():
		print("Lumen Trail run simulation tests passed.")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


func _test_guide_affects_caravan_and_shadow(settings: Dictionary) -> void:
	var simulation: Variant = RunSimulation.new(settings)
	simulation.caravan_progress = 0.24
	simulation.shadow_progress = 0.24
	_assert_true(simulation.place_signal(&"guide", &"right"), "Guide should be placeable")
	simulation.tick(1.0)
	_assert_equal(simulation.caravan_branch, &"right", "Guide should redirect caravan")
	_assert_equal(simulation.shadow_branch, &"right", "Guide should redirect Shadow with the same rule")


func _test_anchor_slows_every_entity_in_area(settings: Dictionary) -> void:
	var baseline: Variant = RunSimulation.new(settings)
	baseline.caravan_progress = 0.2
	baseline.shadow_progress = 0.2
	baseline.tick(1.0)
	var anchored: Variant = RunSimulation.new(settings)
	anchored.caravan_progress = 0.2
	anchored.shadow_progress = 0.2
	anchored.place_signal(&"anchor", &"left")
	anchored.tick(1.0)
	_assert_true(anchored.caravan_progress < baseline.caravan_progress, "Anchor should slow caravan")
	_assert_true(anchored.shadow_progress < baseline.shadow_progress, "Anchor should slow Shadow")


func _test_signal_cancellation_locks_after_crossing(settings: Dictionary) -> void:
	var simulation: Variant = RunSimulation.new(settings)
	_assert_true(simulation.place_signal(&"guide", &"left"), "Guide should be placeable before cancellation")
	_assert_true(simulation.cancel_signal(), "Unused signal should be cancellable")
	simulation.signal_cooldown_remaining = 0.0
	simulation.caravan_progress = 0.24
	simulation.place_signal(&"guide", &"right")
	simulation.tick(1.0)
	_assert_true(not simulation.cancel_signal(), "Signal should lock after first crossing")


func _test_lastlight_slows_threats(settings: Dictionary) -> void:
	var baseline: Variant = RunSimulation.new(settings)
	baseline.tick(1.0)
	var protected: Variant = RunSimulation.new(settings)
	protected.lastlight_charge = 1.0
	_assert_true(protected.activate_lastlight(), "Charged Lastlight should activate")
	protected.tick(1.0)
	_assert_true(protected.shadow_progress < baseline.shadow_progress, "Lastlight should slow Pursuing Shadow")
	_assert_true(protected.advancing_shadow_progress < baseline.advancing_shadow_progress, "Lastlight should slow advancing shadow")


func _test_beacon_affects_caravan_and_shadow(settings: Dictionary) -> void:
	var simulation: Variant = RunSimulation.new(settings)
	simulation.caravan_progress = 0.24
	simulation.shadow_progress = 0.24
	_assert_true(simulation.place_signal(&"beacon", &"right"), "Beacon should be placeable")
	simulation.tick(1.0)
	_assert_equal(simulation.caravan_branch, &"right", "Beacon should attract caravan")
	_assert_equal(simulation.shadow_branch, &"right", "Beacon should attract Shadow with the same rule")


func _test_beacon_radius_latches_entities(settings: Dictionary) -> void:
	var wide_settings: Dictionary = settings.duplicate(true)
	wide_settings["beacon_duration_seconds"] = 0.02
	wide_settings["beacon_radius_progress"] = 0.2
	var wide: Variant = RunSimulation.new(wide_settings)
	wide.caravan_progress = 0.1
	wide.place_signal(&"beacon", &"right")
	for tick_index: int in range(400):
		wide.tick(0.0333333333)
		if wide.caravan_crossed_junction:
			break
	_assert_equal(wide.caravan_branch, &"right", "Wide Beacon should latch a nearby entity before expiring")
	var narrow_settings: Dictionary = wide_settings.duplicate(true)
	narrow_settings["beacon_radius_progress"] = 0.02
	var narrow: Variant = RunSimulation.new(narrow_settings)
	narrow.caravan_progress = 0.1
	narrow.place_signal(&"beacon", &"right")
	for tick_index: int in range(400):
		narrow.tick(0.0333333333)
		if narrow.caravan_crossed_junction:
			break
	_assert_equal(narrow.caravan_branch, &"left", "Narrow expired Beacon should not latch a distant entity")


func _test_lastlight_rewards_shared_risk(settings: Dictionary) -> void:
	var simulation: Variant = RunSimulation.new(settings)
	simulation.place_signal(&"guide", &"right")
	_assert_equal(simulation.lastlight_charge, 0.0, "Choosing right alone must not earn Lastlight")
	simulation.reset()
	simulation.caravan_progress = 0.24
	simulation.shadow_progress = 0.24
	simulation.place_signal(&"beacon", &"right")
	simulation.tick(1.0)
	_assert_true(simulation.lastlight_charge > 0.0, "A shared risky signal should earn Lastlight")


func _test_same_commands_produce_same_snapshot(settings: Dictionary) -> void:
	var first: Variant = RunSimulation.new(settings)
	var second: Variant = RunSimulation.new(settings)
	for tick_index: int in range(900):
		if tick_index == 120:
			first.place_signal(&"guide", &"right")
			second.place_signal(&"guide", &"right")
		if tick_index == 420:
			first.place_signal(&"anchor", &"left")
			second.place_signal(&"anchor", &"left")
		first.tick(0.0333333333)
		second.tick(0.0333333333)
	_assert_equal(first.create_snapshot(), second.create_snapshot(), "Same commands should produce the same snapshot")


func _test_run_reaches_success_with_remaining_lanterns(settings: Dictionary) -> void:
	var simulation: Variant = RunSimulation.new(settings)
	for tick_index: int in range(2400):
		if simulation.status != &"running":
			break
		simulation.tick(0.0333333333)
	_assert_equal(simulation.status, &"success", "Baseline lab run should reach Sanctuary")
	_assert_true(simulation.lanterns_remaining >= 1, "Success should retain at least one lantern")


func _load_lab_settings() -> Dictionary:
	var file: FileAccess = FileAccess.open("res://data/gameplay_balance.json", FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	var root: Dictionary = parsed as Dictionary
	var raw_settings: Variant = root.get("gameplay_lab", {})
	return raw_settings as Dictionary


func _assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _assert_equal(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [message, expected, actual])
