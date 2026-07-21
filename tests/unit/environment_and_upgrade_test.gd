extends SceneTree

const RunSimulationScript = preload("res://src/core/simulation/run_simulation.gd")

var failures: Array[String] = []
var settings: Dictionary
var interactions: Dictionary[String, Dictionary] = {}


func _init() -> void:
	settings = _load_object("res://data/gameplay_balance.json").get("gameplay_lab", {}) as Dictionary
	_load_interactions()
	_test_content_counts()
	_test_fragile_bridge_blocks_later_entities()
	_test_wind_path_speeds_all_entities_on_branch()
	_test_light_crystal_slows_all_entities()
	_test_hiding_grass_changes_unsignalled_targeting()
	_test_environment_risk_awards_score()
	if failures.is_empty():
		print("Lumen Trail environment and upgrade tests passed.")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


func _test_content_counts() -> void:
	var environment_root: Dictionary = _load_object("res://data/environment/interactions.json")
	var upgrade_root: Dictionary = _load_object("res://data/upgrades/run_upgrades.json")
	var environment_items: Array = environment_root.get("interactions", []) as Array
	var upgrade_items: Array = upgrade_root.get("upgrades", []) as Array
	_assert_equal(environment_items.size(), 4, "MVP should define exactly four environmental interactions")
	_assert_equal(upgrade_items.size(), 6, "MVP should define exactly six run upgrades")


func _test_fragile_bridge_blocks_later_entities() -> void:
	var simulation: Variant = RunSimulationScript.new(settings)
	simulation.configure_environment(interactions["environment.fragile_bridge"])
	simulation.caravan_progress = 0.24
	simulation.shadow_progress = 0.2
	simulation.place_signal(&"guide", &"right")
	simulation.tick(1.0)
	_assert_equal(simulation.caravan_branch, &"right", "First crossing should use Fragile Bridge")
	_assert_true(simulation.lastlight_charge > 0.0, "Committing to a telegraphed environmental risk should charge Lastlight")
	for tick_index: int in range(120):
		simulation.tick(0.0333333333)
	_assert_equal(simulation.shadow_branch, &"left", "Collapsed Fragile Bridge should redirect later Shadow")


func _test_wind_path_speeds_all_entities_on_branch() -> void:
	var baseline: Variant = RunSimulationScript.new(settings)
	baseline.caravan_crossed_junction = true
	baseline.shadow_crossed_junction = true
	baseline.caravan_branch = &"right"
	baseline.shadow_branch = &"right"
	baseline.caravan_progress = 0.55
	baseline.shadow_progress = 0.35
	baseline.tick(1.0)
	var windy: Variant = RunSimulationScript.new(settings)
	windy.configure_environment(interactions["environment.wind_path"])
	windy.caravan_crossed_junction = true
	windy.shadow_crossed_junction = true
	windy.caravan_branch = &"right"
	windy.shadow_branch = &"right"
	windy.caravan_progress = 0.55
	windy.shadow_progress = 0.35
	windy.tick(1.0)
	_assert_true(windy.caravan_progress > baseline.caravan_progress, "Wind Path should speed caravan")
	_assert_true(windy.shadow_progress > baseline.shadow_progress, "Wind Path should speed Shadow")


func _test_light_crystal_slows_all_entities() -> void:
	var simulation: Variant = RunSimulationScript.new(settings)
	simulation.configure_environment(interactions["environment.light_crystal"])
	simulation.caravan_progress = 0.24
	simulation.shadow_progress = 0.1
	simulation.place_signal(&"guide", &"right")
	simulation.tick(1.0)
	var caravan_before: float = simulation.caravan_progress
	var shadow_before: float = simulation.shadow_progress
	simulation.tick(1.0)
	var caravan_delta: float = simulation.caravan_progress - caravan_before
	var shadow_delta: float = simulation.shadow_progress - shadow_before
	_assert_true(caravan_delta < float(settings["caravan_speed"]), "Light Crystal should slow caravan pulse")
	_assert_true(shadow_delta < float(settings["pursuing_shadow_speed"]), "Light Crystal should slow Shadow pulse")


func _test_hiding_grass_changes_unsignalled_targeting() -> void:
	var simulation: Variant = RunSimulationScript.new(settings)
	simulation.configure_environment(interactions["environment.hiding_grass"])
	simulation.caravan_progress = 0.24
	simulation.shadow_progress = 0.1
	simulation.place_signal(&"guide", &"right")
	simulation.tick(1.0)
	_assert_equal(simulation.caravan_branch, &"right", "Caravan should enter Hiding Grass")
	for tick_index: int in range(240):
		if simulation.shadow_crossed_junction:
			break
		simulation.tick(0.0333333333)
	_assert_equal(simulation.shadow_branch, &"left", "Unsignalled Shadow should not target caravan hidden in grass")


func _test_environment_risk_awards_score() -> void:
	var simulation: Variant = RunSimulationScript.new(settings)
	var bridge: Dictionary = interactions["environment.fragile_bridge"].duplicate(true)
	simulation.configure_environment(bridge)
	simulation.caravan_progress = 0.24
	simulation.place_signal(&"guide", &"right")
	var events: Array[Dictionary] = simulation.tick(1.0)
	_assert_equal(simulation.score, int(bridge.get("risk_score", 0)), "Telegraphed risk should award the configured score")
	for event: Dictionary in events:
		if event.get("type", &"") == &"environment_triggered":
			_assert_equal(int(event.get("risk_score", 0)), int(bridge.get("risk_score", 0)), "Risk score event should expose the configured reward")


func _load_interactions() -> void:
	var root: Dictionary = _load_object("res://data/environment/interactions.json")
	for raw_item: Variant in root.get("interactions", []) as Array:
		var item: Dictionary = raw_item as Dictionary
		interactions[str(item.get("id", ""))] = item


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
