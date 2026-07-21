class_name LumenRunSimulation
extends RefCounted

const SIGNAL_GUIDE: StringName = &"guide"
const SIGNAL_ANCHOR: StringName = &"anchor"
const SIGNAL_BEACON: StringName = &"beacon"
const BRANCH_LEFT: StringName = &"left"
const BRANCH_RIGHT: StringName = &"right"
const STATUS_RUNNING: StringName = &"running"
const STATUS_SUCCESS: StringName = &"success"
const STATUS_FAILURE: StringName = &"failure"

var settings: Dictionary
var status: StringName = STATUS_RUNNING
var elapsed_seconds: float = 0.0
var caravan_progress: float = 0.0
var shadow_progress: float = 0.0
var advancing_shadow_progress: float = 0.0
var caravan_branch: StringName = BRANCH_LEFT
var shadow_branch: StringName = BRANCH_LEFT
var caravan_crossed_junction: bool = false
var shadow_crossed_junction: bool = false
var lanterns_remaining: int = 3
var score: int = 0
var active_signal_id: StringName = &""
var active_signal_branch: StringName = BRANCH_LEFT
var active_signal_remaining: float = 0.0
var active_signal_crossings: int = 0
var signal_cooldown_remaining: float = 0.0
var lastlight_charge: float = 0.0
var lastlight_remaining: float = 0.0
var shade_active: bool = false
var environment_definition: Dictionary = {}
var blocked_branch: StringName = &""
var hidden_branch: StringName = &""
var branch_speed_multipliers: Dictionary[StringName, float] = {}
var environment_slow_remaining: float = 0.0
var environment_triggered: bool = false


func _init(configuration: Dictionary) -> void:
	settings = configuration.duplicate(true)
	reset()


func reset() -> void:
	status = STATUS_RUNNING
	elapsed_seconds = 0.0
	caravan_progress = _setting_float("caravan_start_progress")
	shadow_progress = _setting_float("shadow_start_progress")
	advancing_shadow_progress = _setting_float("advancing_shadow_start_progress")
	caravan_branch = BRANCH_LEFT
	shadow_branch = BRANCH_LEFT
	caravan_crossed_junction = false
	shadow_crossed_junction = false
	lanterns_remaining = 3
	score = 0
	active_signal_id = &""
	active_signal_branch = BRANCH_LEFT
	active_signal_remaining = 0.0
	active_signal_crossings = 0
	signal_cooldown_remaining = 0.0
	lastlight_charge = 0.0
	lastlight_remaining = 0.0
	shade_active = false
	environment_definition = {}
	blocked_branch = &""
	hidden_branch = &""
	branch_speed_multipliers = {}
	environment_slow_remaining = 0.0
	environment_triggered = false


func configure_environment(definition: Dictionary) -> void:
	environment_definition = definition.duplicate(true)
	blocked_branch = &""
	hidden_branch = &""
	branch_speed_multipliers = {}
	environment_slow_remaining = 0.0
	environment_triggered = false
	var trigger_branch: StringName = StringName(str(definition.get("trigger_branch", "right")))
	var effect: String = str(definition.get("effect", ""))
	if effect == "branch_speed":
		branch_speed_multipliers[trigger_branch] = float(definition.get("speed_multiplier", 1.0))
	elif effect == "exclude_target_branch":
		hidden_branch = trigger_branch
	elif effect == "preblocked_branch":
		blocked_branch = trigger_branch


func place_signal(signal_id: StringName, branch_id: StringName = BRANCH_LEFT) -> bool:
	if status != STATUS_RUNNING or signal_cooldown_remaining > 0.0:
		return false
	if signal_id not in [SIGNAL_GUIDE, SIGNAL_ANCHOR, SIGNAL_BEACON]:
		return false
	if branch_id not in [BRANCH_LEFT, BRANCH_RIGHT]:
		return false
	active_signal_id = signal_id
	active_signal_branch = branch_id
	active_signal_crossings = 0
	active_signal_remaining = _signal_duration(signal_id)
	signal_cooldown_remaining = _setting_float("signal_cooldown_seconds")
	if branch_id == BRANCH_RIGHT:
		lastlight_charge = minf(_lastlight_required_charge(), lastlight_charge + _setting_float("lastlight_charge_per_risky_signal"))
	return true


func cancel_signal() -> bool:
	if active_signal_id == &"" or active_signal_crossings > 0:
		return false
	active_signal_id = &""
	active_signal_remaining = 0.0
	return true


func activate_lastlight() -> bool:
	if status != STATUS_RUNNING or lastlight_charge < _lastlight_required_charge() or lastlight_remaining > 0.0:
		return false
	lastlight_charge = 0.0
	lastlight_remaining = _setting_float("lastlight_duration_seconds")
	return true


func create_snapshot() -> Dictionary:
	return {
		"status": status,
		"elapsed_seconds": snappedf(elapsed_seconds, 0.000001),
		"caravan_progress": snappedf(caravan_progress, 0.000001),
		"shadow_progress": snappedf(shadow_progress, 0.000001),
		"advancing_shadow_progress": snappedf(advancing_shadow_progress, 0.000001),
		"caravan_branch": caravan_branch,
		"shadow_branch": shadow_branch,
		"lanterns_remaining": lanterns_remaining,
		"score": score,
		"active_signal_id": active_signal_id,
		"lastlight_charge": snappedf(lastlight_charge, 0.000001),
		"lastlight_remaining": snappedf(lastlight_remaining, 0.000001),
		"shade_active": shade_active,
	}


func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if status != STATUS_RUNNING or delta <= 0.0:
		return events
	elapsed_seconds += delta
	_tick_timers(delta)
	if not shade_active and elapsed_seconds >= _setting_float("shade_start_seconds"):
		shade_active = true
		events.append({"type": &"shade_started"})
	var previous_caravan_progress: float = caravan_progress
	var previous_shadow_progress: float = shadow_progress
	var world_multiplier: float = _environment_world_multiplier()
	var caravan_multiplier: float = _movement_multiplier_for(caravan_progress, caravan_branch, caravan_crossed_junction) * world_multiplier
	var shadow_multiplier: float = _movement_multiplier_for(shadow_progress, shadow_branch, shadow_crossed_junction) * world_multiplier
	var threat_multiplier: float = _lastlight_threat_multiplier()
	caravan_progress += _setting_float("caravan_speed") * caravan_multiplier * delta
	shadow_progress += _setting_float("pursuing_shadow_speed") * shadow_multiplier * threat_multiplier * delta
	var shade_pressure: float = 1.18 if shade_active else 1.0
	advancing_shadow_progress += _setting_float("advancing_shadow_speed") * threat_multiplier * shade_pressure * world_multiplier * delta
	_process_junction_crossing(&"caravan", previous_caravan_progress, caravan_progress, events)
	_process_junction_crossing(&"shadow", previous_shadow_progress, shadow_progress, events)
	if active_signal_id == SIGNAL_GUIDE and active_signal_crossings >= _setting_int("guide_crossing_limit"):
		active_signal_id = &""
		active_signal_remaining = 0.0
	_process_catches(events)
	if caravan_progress >= 1.0 and status == STATUS_RUNNING:
		status = STATUS_SUCCESS
		score += lanterns_remaining * 1000 + maxi(0, int(600.0 - elapsed_seconds * 5.0))
		events.append({"type": &"run_completed", "result": status})
	return events


func _tick_timers(delta: float) -> void:
	signal_cooldown_remaining = maxf(0.0, signal_cooldown_remaining - delta)
	lastlight_remaining = maxf(0.0, lastlight_remaining - delta)
	environment_slow_remaining = maxf(0.0, environment_slow_remaining - delta)
	if active_signal_id != &"":
		active_signal_remaining = maxf(0.0, active_signal_remaining - delta)
		if active_signal_remaining <= 0.0:
			active_signal_id = &""


func _process_junction_crossing(entity_id: StringName, previous_progress: float, current_progress: float, events: Array[Dictionary]) -> void:
	var junction_progress: float = _setting_float("junction_progress")
	if previous_progress >= junction_progress or current_progress < junction_progress:
		return
	var selected_branch: StringName = BRANCH_LEFT
	if entity_id == &"shadow" and caravan_crossed_junction:
		selected_branch = _opposite_branch(caravan_branch) if caravan_branch == hidden_branch else caravan_branch
	if active_signal_id in [SIGNAL_GUIDE, SIGNAL_BEACON]:
		selected_branch = active_signal_branch
		active_signal_crossings += 1
	if selected_branch == blocked_branch:
		selected_branch = _opposite_branch(selected_branch)
	if entity_id == &"caravan":
		caravan_branch = selected_branch
		caravan_crossed_junction = true
	else:
		shadow_branch = selected_branch
		shadow_crossed_junction = true
	events.append({"type": &"entity_branch_selected", "entity_id": entity_id, "branch_id": selected_branch})
	_process_environment_crossing(entity_id, selected_branch, events)


func _process_catches(events: Array[Dictionary]) -> void:
	var catch_distance: float = _setting_float("catch_distance")
	if shadow_crossed_junction and caravan_crossed_junction and shadow_branch == caravan_branch:
		if shadow_progress >= caravan_progress - catch_distance:
			_lose_lantern(&"pursuing_shadow", events)
			shadow_progress = caravan_progress - _setting_float("catch_recovery_distance")
	if advancing_shadow_progress >= caravan_progress - catch_distance and status == STATUS_RUNNING:
		_lose_lantern(&"advancing_shadow", events)
		advancing_shadow_progress = caravan_progress - _setting_float("catch_recovery_distance")


func _lose_lantern(reason: StringName, events: Array[Dictionary]) -> void:
	lanterns_remaining = maxi(0, lanterns_remaining - 1)
	lastlight_charge = minf(_lastlight_required_charge(), lastlight_charge + _setting_float("lastlight_charge_per_lantern_loss"))
	events.append({"type": &"lantern_lost", "reason": reason, "remaining": lanterns_remaining})
	if lanterns_remaining == 0:
		status = STATUS_FAILURE
		events.append({"type": &"run_completed", "result": status})


func _anchor_multiplier_for(progress: float) -> float:
	if active_signal_id != SIGNAL_ANCHOR:
		return 1.0
	var distance_to_junction: float = absf(progress - _setting_float("junction_progress"))
	if distance_to_junction <= _setting_float("anchor_radius_progress"):
		return _setting_float("anchor_speed_multiplier")
	return 1.0


func _movement_multiplier_for(progress: float, branch: StringName, crossed_junction: bool) -> float:
	var multiplier: float = _anchor_multiplier_for(progress)
	if crossed_junction and branch_speed_multipliers.has(branch):
		multiplier *= branch_speed_multipliers[branch]
	return multiplier


func _environment_world_multiplier() -> float:
	if environment_slow_remaining <= 0.0:
		return 1.0
	return float(environment_definition.get("speed_multiplier", 1.0))


func _process_environment_crossing(entity_id: StringName, branch: StringName, events: Array[Dictionary]) -> void:
	if environment_triggered or environment_definition.is_empty():
		return
	var trigger_branch: StringName = StringName(str(environment_definition.get("trigger_branch", "right")))
	if branch != trigger_branch:
		return
	var effect: String = str(environment_definition.get("effect", ""))
	if effect == "block_after_first_crossing":
		blocked_branch = branch
	elif effect == "world_slow_pulse":
		environment_slow_remaining = float(environment_definition.get("duration_seconds", 0.0))
		advancing_shadow_progress -= float(environment_definition.get("advancing_shadow_delay_progress", 0.0))
	else:
		return
	environment_triggered = true
	events.append({"type": &"environment_triggered", "entity_id": entity_id, "environment_id": environment_definition.get("id", "")})


func _opposite_branch(branch: StringName) -> StringName:
	return BRANCH_RIGHT if branch == BRANCH_LEFT else BRANCH_LEFT


func _lastlight_threat_multiplier() -> float:
	return _setting_float("lastlight_threat_speed_multiplier") if lastlight_remaining > 0.0 else 1.0


func _signal_duration(signal_id: StringName) -> float:
	match signal_id:
		SIGNAL_GUIDE:
			return _setting_float("guide_duration_seconds")
		SIGNAL_ANCHOR:
			return _setting_float("anchor_duration_seconds")
		SIGNAL_BEACON:
			return _setting_float("beacon_duration_seconds")
	return 0.0


func _setting_float(key: String) -> float:
	var value: Variant = settings.get(key, 0.0)
	return float(value)


func _setting_int(key: String) -> int:
	var value: Variant = settings.get(key, 0)
	return int(value)


func _lastlight_required_charge() -> float:
	return maxf(0.01, _setting_float("lastlight_required_charge"))
