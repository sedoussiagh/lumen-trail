class_name LumenMvpRunSimulation
extends RefCounted

const RunSimulationScript = preload("res://src/core/simulation/run_simulation.gd")
const STATUS_RUNNING: StringName = &"running"
const STATUS_SUCCESS: StringName = &"success"
const STATUS_FAILURE: StringName = &"failure"

var base_sector_settings: Dictionary
var run_settings: Dictionary
var route_plan: Dictionary
var chunks_by_id: Dictionary[String, Dictionary] = {}
var environments_by_id: Dictionary[String, Dictionary] = {}
var upgrades_by_id: Dictionary[String, Dictionary] = {}
var sector_simulation: Variant
var status: StringName = STATUS_RUNNING
var elapsed_seconds: float = 0.0
var sector_index: int = 0
var lanterns_remaining: int = 3
var score: int = 0
var last_loss_reason: StringName = &""
var waiting_for_upgrade: bool = false
var offered_upgrade_ids: Array[String] = []
var selected_upgrade_id: String = ""

var caravan_progress: float:
	get:
		return sector_simulation.caravan_progress
var shadow_progress: float:
	get:
		return sector_simulation.shadow_progress
var advancing_shadow_progress: float:
	get:
		return sector_simulation.advancing_shadow_progress
var caravan_branch: StringName:
	get:
		return sector_simulation.caravan_branch
var shadow_branch: StringName:
	get:
		return sector_simulation.shadow_branch
var caravan_crossed_junction: bool:
	get:
		return sector_simulation.caravan_crossed_junction
var shadow_crossed_junction: bool:
	get:
		return sector_simulation.shadow_crossed_junction
var active_signal_id: StringName:
	get:
		return sector_simulation.active_signal_id
var active_signal_branch: StringName:
	get:
		return sector_simulation.active_signal_branch
var active_signal_crossings: int:
	get:
		return sector_simulation.active_signal_crossings
var signal_cooldown_remaining: float:
	get:
		return sector_simulation.signal_cooldown_remaining
var lastlight_charge: float:
	get:
		return sector_simulation.lastlight_charge
var lastlight_remaining: float:
	get:
		return sector_simulation.lastlight_remaining
var shade_active: bool:
	get:
		return sector_simulation.shade_active
var shade_lock_branch: StringName:
	get:
		return sector_simulation.shade_lock_branch
var shade_lock_telegraph_remaining: float:
	get:
		return sector_simulation.shade_lock_telegraph_remaining
var shade_lock_remaining: float:
	get:
		return sector_simulation.shade_lock_remaining
var settings: Dictionary:
	get:
		return sector_simulation.settings


func _init(
	sector_settings: Dictionary,
	mvp_settings: Dictionary,
	plan: Dictionary,
	chunks: Array[Dictionary],
	environments: Array[Dictionary],
	upgrades: Array[Dictionary]
) -> void:
	base_sector_settings = sector_settings.duplicate(true)
	run_settings = mvp_settings.duplicate(true)
	route_plan = plan.duplicate(true)
	chunks_by_id = _index_by_id(chunks)
	environments_by_id = _index_by_id(environments)
	upgrades_by_id = _index_by_id(upgrades)
	reset()


func reset() -> void:
	status = STATUS_RUNNING
	elapsed_seconds = 0.0
	sector_index = 0
	lanterns_remaining = 3
	score = 0
	last_loss_reason = &""
	waiting_for_upgrade = false
	offered_upgrade_ids = []
	selected_upgrade_id = ""
	_start_sector(0.0)


func tick(delta: float) -> Array[Dictionary]:
	var output_events: Array[Dictionary] = []
	if status != STATUS_RUNNING or waiting_for_upgrade:
		return output_events
	elapsed_seconds += delta
	var sector_events: Array[Dictionary] = sector_simulation.tick(delta)
	lanterns_remaining = sector_simulation.lanterns_remaining
	for event: Dictionary in sector_events:
		var event_type: StringName = event.get("type", &"") as StringName
		if event_type == &"lantern_lost":
			last_loss_reason = event.get("reason", &"") as StringName
		elif event_type == &"environment_triggered" and event.get("entity_id", &"") == &"caravan":
			score += int(event.get("risk_score", 0))
		if event_type != &"run_completed":
			output_events.append(event)
			continue
		if event.get("result", STATUS_FAILURE) == STATUS_FAILURE:
			status = STATUS_FAILURE
			lanterns_remaining = sector_simulation.lanterns_remaining
			output_events.append({"type": &"run_completed", "result": status, "reason": last_loss_reason})
			continue
		_complete_sector(output_events)
	return output_events


func place_signal(signal_id: StringName, branch_id: StringName = &"left") -> bool:
	return sector_simulation.place_signal(signal_id, branch_id) if not waiting_for_upgrade else false


func cancel_signal() -> bool:
	return sector_simulation.cancel_signal() if not waiting_for_upgrade else false


func activate_lastlight() -> bool:
	return sector_simulation.activate_lastlight() if not waiting_for_upgrade else false


func choose_upgrade(upgrade_id: String) -> bool:
	if not waiting_for_upgrade or not offered_upgrade_ids.has(upgrade_id):
		return false
	selected_upgrade_id = upgrade_id
	waiting_for_upgrade = false
	_start_sector(sector_simulation.lastlight_charge)
	return true


func get_current_chunk_id() -> String:
	var raw_ids: Variant = route_plan.get("chunk_ids", [])
	var chunk_ids: Array = raw_ids as Array
	if sector_index < 0 or sector_index >= chunk_ids.size():
		return ""
	return str(chunk_ids[sector_index])


func get_current_chunk() -> Dictionary:
	return chunks_by_id.get(get_current_chunk_id(), {})


func get_current_environment() -> Dictionary:
	var environment_id: String = str(get_current_chunk().get("environment_id", ""))
	return environments_by_id.get(environment_id, {})


func get_sector_count() -> int:
	var raw_ids: Variant = route_plan.get("chunk_ids", [])
	return (raw_ids as Array).size()


func get_active_sector_settings() -> Dictionary:
	return sector_simulation.settings.duplicate(true)


func get_current_environment_branch() -> StringName:
	return StringName(_environment_branch())


func _complete_sector(events: Array[Dictionary]) -> void:
	lanterns_remaining = sector_simulation.lanterns_remaining
	score += int(run_settings.get("score_per_completed_sector", 0))
	events.append({"type": &"sector_completed", "sector_index": sector_index, "chunk_id": get_current_chunk_id()})
	if sector_index >= get_sector_count() - 1:
		status = STATUS_SUCCESS
		score += lanterns_remaining * int(run_settings.get("score_per_remaining_lantern", 0))
		events.append({"type": &"run_completed", "result": status})
		return
	sector_index += 1
	var offer_after: int = int(run_settings.get("upgrade_offer_after_sector", 4))
	if sector_index == offer_after and selected_upgrade_id.is_empty():
		waiting_for_upgrade = true
		offered_upgrade_ids = _create_upgrade_offer()
		events.append({"type": &"upgrade_offered", "upgrade_ids": offered_upgrade_ids.duplicate()})
		return
	_start_sector(sector_simulation.lastlight_charge)


func _start_sector(preserved_lastlight_charge: float) -> void:
	var settings: Dictionary = _build_sector_settings()
	sector_simulation = RunSimulationScript.new(settings)
	sector_simulation.lanterns_remaining = lanterns_remaining
	sector_simulation.lastlight_charge = minf(preserved_lastlight_charge, float(settings.get("lastlight_required_charge", 1.0)))
	sector_simulation.configure_environment(_get_current_effect_definition())
	if sector_index >= int(run_settings.get("final_chase_sector", 10)):
		sector_simulation.shade_active = true
		sector_simulation.configure_shade_lock({"branch": _get_current_shade_lock_branch()})


func _build_sector_settings() -> Dictionary:
	var settings: Dictionary = base_sector_settings.duplicate(true)
	var duration: float = maxf(1.0, float(run_settings.get("sector_duration_seconds", 25.0)))
	var start_progress: float = float(settings.get("caravan_start_progress", 0.02))
	var caravan_speed: float = (1.0 - start_progress) / duration
	var chunk_difficulty: int = int(get_current_chunk().get("difficulty", 0))
	settings["caravan_speed"] = caravan_speed
	if sector_index == 0:
		settings["pursuing_shadow_speed"] = 0.0
		settings["advancing_shadow_speed"] = 0.0
	else:
		var shadow_ratio: float = float(run_settings.get("pursuing_shadow_speed_ratio_base", 1.04))
		shadow_ratio += float(run_settings.get("pursuing_shadow_speed_ratio_step", 0.012)) * float(chunk_difficulty)
		settings["pursuing_shadow_speed"] = caravan_speed * shadow_ratio
		settings["advancing_shadow_speed"] = caravan_speed * float(run_settings.get("advancing_shadow_speed_ratio", 0.55))
	settings["shade_start_seconds"] = 9999.0
	for shade_setting: String in ["shade_lock_telegraph_seconds", "shade_lock_duration_seconds", "shade_lock_speed_multiplier"]:
		settings[shade_setting] = run_settings.get(shade_setting, settings.get(shade_setting, 0.0))
	_apply_selected_upgrade(settings)
	return settings


func _apply_selected_upgrade(settings: Dictionary) -> void:
	if selected_upgrade_id.is_empty() or not upgrades_by_id.has(selected_upgrade_id):
		return
	var upgrade: Dictionary = upgrades_by_id[selected_upgrade_id]
	var modifiers: Dictionary = upgrade.get("modifiers", {}) as Dictionary
	settings["guide_crossing_limit"] = int(settings.get("guide_crossing_limit", 1)) + int(modifiers.get("guide_crossing_limit_add", 0))
	_multiply_setting(settings, "anchor_radius_progress", modifiers, "anchor_radius_multiplier")
	_multiply_setting(settings, "anchor_speed_multiplier", modifiers, "anchor_slow_multiplier")
	_multiply_setting(settings, "beacon_duration_seconds", modifiers, "beacon_duration_multiplier")
	_multiply_setting(settings, "beacon_radius_progress", modifiers, "beacon_radius_multiplier")
	_multiply_setting(settings, "signal_cooldown_seconds", modifiers, "signal_cooldown_multiplier")
	for duration_key: String in ["guide_duration_seconds", "anchor_duration_seconds", "beacon_duration_seconds"]:
		_multiply_setting(settings, duration_key, modifiers, "signal_duration_multiplier")
	_multiply_setting(settings, "lastlight_duration_seconds", modifiers, "lastlight_duration_multiplier")
	_multiply_setting(settings, "lastlight_required_charge", modifiers, "lastlight_required_charge_multiplier")


func _multiply_setting(settings: Dictionary, setting_key: String, modifiers: Dictionary, modifier_key: String) -> void:
	if not modifiers.has(modifier_key):
		return
	settings[setting_key] = float(settings.get(setting_key, 0.0)) * float(modifiers[modifier_key])


func _create_upgrade_offer() -> Array[String]:
	var ids: Array[String] = []
	for upgrade_id: String in upgrades_by_id:
		ids.append(upgrade_id)
	ids.sort()
	var offered: Array[String] = []
	var start_index: int = abs(int(route_plan.get("seed", 0))) % ids.size()
	for offset: int in range(mini(3, ids.size())):
		offered.append(ids[(start_index + offset) % ids.size()])
	return offered


func _get_current_effect_definition() -> Dictionary:
	var environment: Dictionary = get_current_environment()
	if not environment.is_empty():
		var definition: Dictionary = environment.duplicate(true)
		definition["trigger_branch"] = _environment_branch()
		return definition
	var content_id: String = str(get_current_chunk().get("environment_id", ""))
	if content_id == "threat.shadow_root":
		return {"id": content_id, "trigger_branch": _environment_branch(), "effect": "preblocked_branch"}
	return {}


func _environment_branch() -> String:
	var seed_value: int = abs(int(route_plan.get("seed", 0)))
	return "left" if (seed_value + sector_index) % 2 == 0 else "right"


func _get_current_shade_lock_branch() -> String:
	var raw_branches: Variant = route_plan.get("shade_lock_branches", [])
	var branches: Array = raw_branches as Array
	var final_start: int = int(run_settings.get("final_chase_sector", 10))
	var branch_index: int = sector_index - final_start
	if branch_index >= 0 and branch_index < branches.size():
		var branch: String = str(branches[branch_index])
		if branch in ["left", "right"]:
			return branch
	return "left"


func _index_by_id(items: Array[Dictionary]) -> Dictionary[String, Dictionary]:
	var result: Dictionary[String, Dictionary] = {}
	for item: Dictionary in items:
		var item_id: String = str(item.get("id", ""))
		if not item_id.is_empty():
			result[item_id] = item.duplicate(true)
	return result
