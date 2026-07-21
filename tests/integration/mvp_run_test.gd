extends SceneTree

const WorldGeneratorScript = preload("res://src/features/world_generation/world_generator.gd")
const MvpRunScript = preload("res://src/features/run/mvp_run_simulation.gd")

var failures: Array[String] = []
var balance: Dictionary
var chunks: Array[Dictionary]
var environments: Array[Dictionary]
var upgrades: Array[Dictionary]
var plan: Dictionary


func _init() -> void:
	balance = _load_object("res://data/gameplay_balance.json")
	chunks = _load_array("res://data/routes/chunks.json", "chunks")
	environments = _load_array("res://data/environment/interactions.json", "interactions")
	upgrades = _load_array("res://data/upgrades/run_upgrades.json", "upgrades")
	var generator: Variant = WorldGeneratorScript.new(chunks)
	plan = generator.generate(481516)
	_test_complete_twelve_sector_run()
	_test_tactical_strategy_completes_five_minute_balance()
	_test_all_six_upgrades_modify_active_settings()
	_test_environment_branch_assignment_is_deterministic()
	if failures.is_empty():
		print("Lumen Trail MVP run integration tests passed.")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


func _test_complete_twelve_sector_run() -> void:
	var run: Variant = _create_fast_safe_run()
	var completed_sectors: int = 0
	for tick_index: int in range(3000):
		if run.waiting_for_upgrade:
			run.choose_upgrade(run.offered_upgrade_ids[0])
		var events: Array[Dictionary] = run.tick(0.0333333333)
		for event: Dictionary in events:
			if event.get("type", &"") == &"sector_completed":
				completed_sectors += 1
		if run.status != &"running":
			break
	_assert_equal(run.status, &"success", "Fast deterministic run should reach Sanctuary")
	_assert_equal(completed_sectors, 12, "Run should complete exactly twelve sectors")
	_assert_equal(run.sector_index, 11, "Final run sector should be Sanctuary approach")
	_assert_true(not run.selected_upgrade_id.is_empty(), "Run should select one temporary upgrade")


func _test_all_six_upgrades_modify_active_settings() -> void:
	for upgrade: Dictionary in upgrades:
		var upgrade_id: String = str(upgrade.get("id", ""))
		var run: Variant = _create_fast_safe_run()
		run.waiting_for_upgrade = true
		var single_offer: Array[String] = [upgrade_id]
		run.offered_upgrade_ids = single_offer
		_assert_true(run.choose_upgrade(upgrade_id), "Upgrade should be selectable: %s" % upgrade_id)
		var modified: Dictionary = run.get_active_sector_settings()
		var base: Dictionary = balance.get("gameplay_lab", {}) as Dictionary
		match upgrade_id:
			"upgrade.lingering_guide":
				_assert_true(int(modified["guide_crossing_limit"]) > int(base["guide_crossing_limit"]), "Lingering Guide should add a crossing")
			"upgrade.deep_anchor":
				_assert_true(float(modified["anchor_radius_progress"]) < float(base["anchor_radius_progress"]), "Deep Anchor should reduce radius")
				_assert_true(float(modified["anchor_speed_multiplier"]) < float(base["anchor_speed_multiplier"]), "Deep Anchor should strengthen slowdown")
			"upgrade.wide_beacon":
				_assert_true(float(modified["beacon_duration_seconds"]) < float(base["beacon_duration_seconds"]), "Wide Beacon should shorten duration")
				_assert_true(float(modified["beacon_radius_progress"]) > float(base["beacon_radius_progress"]), "Wide Beacon should increase attraction radius")
			"upgrade.quick_signals":
				_assert_true(float(modified["signal_cooldown_seconds"]) < float(base["signal_cooldown_seconds"]), "Quick Signals should reduce cooldown")
			"upgrade.patient_signals":
				_assert_true(float(modified["guide_duration_seconds"]) > float(base["guide_duration_seconds"]), "Patient Signals should extend duration")
			"upgrade.lastlight_reservoir":
				_assert_true(float(modified["lastlight_required_charge"]) > float(base["lastlight_required_charge"]), "Lastlight Reservoir should require more charge")


func _test_environment_branch_assignment_is_deterministic() -> void:
	var run: Variant = _create_fast_safe_run()
	run.sector_index = 4
	var first_branch: StringName = run.get_current_environment_branch()
	var repeated_branch: StringName = run.get_current_environment_branch()
	run.call("_start_sector", 0.0)
	_assert_equal(StringName(str(run.sector_simulation.environment_definition.get("trigger_branch", ""))), first_branch, "Configured environment should use the deterministic side")
	run.sector_index = 5
	var next_branch: StringName = run.get_current_environment_branch()
	_assert_equal(first_branch, repeated_branch, "Environment branch should be deterministic")
	_assert_true(first_branch != next_branch, "Consecutive sectors should not always place risk on the same side")


func _test_tactical_strategy_completes_five_minute_balance() -> void:
	var run: Variant = MvpRunScript.new(
		balance.get("gameplay_lab", {}) as Dictionary,
		balance.get("mvp_run", {}) as Dictionary,
		plan,
		chunks,
		environments,
		upgrades
	)
	for tick_index: int in range(15000):
		if run.waiting_for_upgrade:
			run.choose_upgrade(run.offered_upgrade_ids[0])
		var sector: Variant = run.sector_simulation
		if sector.caravan_crossed_junction and not sector.shadow_crossed_junction and sector.signal_cooldown_remaining <= 0.0:
			var redirect_branch: StringName = &"right" if sector.caravan_branch == &"left" else &"left"
			run.place_signal(&"guide", redirect_branch)
		var required_charge: float = float(sector.settings.get("lastlight_required_charge", 1.0))
		if sector.lastlight_charge >= required_charge:
			run.activate_lastlight()
		run.tick(0.0333333333)
		if run.status != &"running":
			break
	_assert_equal(run.status, &"success", "Tactical strategy should complete production balance")
	_assert_true(run.lanterns_remaining >= 1, "Balanced run should reach Sanctuary with light remaining")
	_assert_true(run.elapsed_seconds >= 240.0 and run.elapsed_seconds <= 420.0, "Balanced run should remain in the four-to-seven-minute target")
	print("Balanced tactical run: %.1fs, %d lantern(s), score %d." % [run.elapsed_seconds, run.lanterns_remaining, run.score])


func _create_fast_safe_run() -> Variant:
	var sector_settings: Dictionary = (balance.get("gameplay_lab", {}) as Dictionary).duplicate(true)
	var mvp_settings: Dictionary = (balance.get("mvp_run", {}) as Dictionary).duplicate(true)
	mvp_settings["sector_duration_seconds"] = 1.0
	mvp_settings["pursuing_shadow_speed_ratio_base"] = 0.0
	mvp_settings["pursuing_shadow_speed_ratio_step"] = 0.0
	mvp_settings["advancing_shadow_speed_ratio"] = 0.0
	return MvpRunScript.new(sector_settings, mvp_settings, plan, chunks, environments, upgrades)


func _load_array(path: String, field_name: String) -> Array[Dictionary]:
	var root: Dictionary = _load_object(path)
	var result: Array[Dictionary] = []
	for raw_item: Variant in root.get(field_name, []) as Array:
		result.append((raw_item as Dictionary).duplicate(true))
	return result


func _load_object(path: String) -> Dictionary:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed as Dictionary


func _assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _assert_equal(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [message, expected, actual])
