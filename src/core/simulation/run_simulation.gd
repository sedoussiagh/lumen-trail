class_name LumenRunSimulation
extends RefCounted

const SignalRules = preload("res://src/core/simulation/signal_rules.gd")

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
var last_loss_reason: StringName = &""
var active_signal_id: StringName = &""
var active_signal_branch: StringName = BRANCH_LEFT
var active_signal_remaining: float = 0.0
var active_signal_crossings: int = 0
var signal_cooldown_remaining: float = 0.0
var lastlight_charge: float = 0.0
var lastlight_remaining: float = 0.0
var shade_active: bool = false
var shade_lock_branch: StringName = &""
var shade_lock_telegraph_remaining: float = 0.0
var shade_lock_remaining: float = 0.0
var shade_lock_telegraph_pending: bool = false
var environment_definition: Dictionary = {}
var blocked_branch: StringName = &""
var hidden_branch: StringName = &""
var branch_speed_multipliers: Dictionary[StringName, float] = {}
var environment_slow_remaining: float = 0.0
var environment_triggered: bool = false
var beacon_latched_entities: Dictionary[StringName, bool] = {}
var beacon_latched_branch: StringName = BRANCH_LEFT
var shared_signal_rewarded: bool = false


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
	last_loss_reason = &""
	active_signal_id = &""
	active_signal_branch = BRANCH_LEFT
	active_signal_remaining = 0.0
	active_signal_crossings = 0
	signal_cooldown_remaining = 0.0
	lastlight_charge = 0.0
	lastlight_remaining = 0.0
	shade_active = false
	shade_lock_branch = &""
	shade_lock_telegraph_remaining = 0.0
	shade_lock_remaining = 0.0
	shade_lock_telegraph_pending = false
	environment_definition = {}
	blocked_branch = &""
	hidden_branch = &""
	branch_speed_multipliers = {}
	environment_slow_remaining = 0.0
	environment_triggered = false
	beacon_latched_entities = {}
	beacon_latched_branch = BRANCH_LEFT
	shared_signal_rewarded = false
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


func configure_shade_lock(definition: Dictionary) -> void:
	var branch: StringName = StringName(str(definition.get("branch", "")))
	if branch not in [BRANCH_LEFT, BRANCH_RIGHT]:
		shade_lock_branch = &""
		shade_lock_telegraph_remaining = 0.0
		shade_lock_remaining = 0.0
		shade_lock_telegraph_pending = false
		return
	shade_lock_branch = branch
	shade_lock_telegraph_remaining = maxf(0.0, float(definition.get("telegraph_seconds", _setting_float("shade_lock_telegraph_seconds"))))
	shade_lock_remaining = 0.0
	shade_lock_telegraph_pending = true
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
	active_signal_remaining = SignalRules.duration_for(signal_id, settings)
	signal_cooldown_remaining = _setting_float("signal_cooldown_seconds")
	shared_signal_rewarded = false
	beacon_latched_entities = {}
	if signal_id == SIGNAL_BEACON:
		beacon_latched_branch = branch_id
		_update_beacon_latches()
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
		"last_loss_reason": last_loss_reason,
		"active_signal_id": active_signal_id,
		"active_signal_branch": active_signal_branch,
		"beacon_latched_entities": beacon_latched_entities.duplicate(),
		"lastlight_charge": snappedf(lastlight_charge, 0.000001),
		"lastlight_remaining": snappedf(lastlight_remaining, 0.000001),
		"shade_active": shade_active,
		"shade_lock_branch": shade_lock_branch,
		"shade_lock_telegraph_remaining": snappedf(shade_lock_telegraph_remaining, 0.000001),
		"shade_lock_remaining": snappedf(shade_lock_remaining, 0.000001),
	}
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if status != STATUS_RUNNING or delta <= 0.0:
		return events
	elapsed_seconds += delta
	if shade_lock_telegraph_pending:
		shade_lock_telegraph_pending = false
		events.append({"type": &"shade_lock_telegraphed", "branch_id": shade_lock_branch})
	_tick_timers(delta, events)
	if not shade_active and elapsed_seconds >= _setting_float("shade_start_seconds"):
		shade_active = true
		events.append({"type": &"shade_started"})
		configure_shade_lock({"branch": settings.get("shade_lock_branch", "right")})
	var previous_caravan_progress: float = caravan_progress
	var previous_shadow_progress: float = shadow_progress
	var world_multiplier: float = _environment_world_multiplier()
	var caravan_multiplier: float = SignalRules.movement_multiplier_for(caravan_progress, caravan_branch, caravan_crossed_junction, active_signal_id, branch_speed_multipliers, settings) * world_multiplier * _shade_lock_multiplier(caravan_branch)
	var shadow_multiplier: float = SignalRules.movement_multiplier_for(shadow_progress, shadow_branch, shadow_crossed_junction, active_signal_id, branch_speed_multipliers, settings) * world_multiplier * _shade_lock_multiplier(shadow_branch)
	var threat_multiplier: float = _lastlight_threat_multiplier()
	caravan_progress += _setting_float("caravan_speed") * caravan_multiplier * delta
	shadow_progress += _setting_float("pursuing_shadow_speed") * shadow_multiplier * threat_multiplier * delta
	var shade_pressure: float = 1.18 if shade_active else 1.0
	advancing_shadow_progress += _setting_float("advancing_shadow_speed") * threat_multiplier * shade_pressure * world_multiplier * delta
	_update_beacon_latches()
	_process_junction_crossing(&"caravan", previous_caravan_progress, caravan_progress, events)
	_process_junction_crossing(&"shadow", previous_shadow_progress, shadow_progress, events)
	if active_signal_id == SIGNAL_GUIDE and active_signal_crossings >= _setting_int("guide_crossing_limit"):
		active_signal_id = &""
		active_signal_remaining = 0.0
	_process_catches(events)
	if caravan_progress >= 1.0 and status == STATUS_RUNNING:
		status = STATUS_SUCCESS
		score += lanterns_remaining * 1000 + maxi(0, int(600.0 - elapsed_seconds * 5.0))
		events.append({"type": &"run_completed", "result": status, "reason": &""})
	return events
func _tick_timers(delta: float, events: Array[Dictionary]) -> void:
	signal_cooldown_remaining = maxf(0.0, signal_cooldown_remaining - delta)
	lastlight_remaining = maxf(0.0, lastlight_remaining - delta)
	environment_slow_remaining = maxf(0.0, environment_slow_remaining - delta)
	if shade_lock_telegraph_remaining > 0.0:
		shade_lock_telegraph_remaining = maxf(0.0, shade_lock_telegraph_remaining - delta)
		if shade_lock_telegraph_remaining <= 0.0:
			shade_lock_remaining = maxf(0.0, _setting_float("shade_lock_duration_seconds"))
			events.append({"type": &"shade_lock_activated", "branch_id": shade_lock_branch})
	elif shade_lock_remaining > 0.0:
		shade_lock_remaining = maxf(0.0, shade_lock_remaining - delta)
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
		selected_branch = SignalRules.opposite_branch(caravan_branch) if caravan_branch == hidden_branch else caravan_branch
	var beacon_latched: bool = beacon_latched_entities.get(entity_id, false)
	if active_signal_id in [SIGNAL_GUIDE, SIGNAL_BEACON] or beacon_latched:
		selected_branch = beacon_latched_branch if beacon_latched and active_signal_id != SIGNAL_GUIDE else active_signal_branch
		active_signal_crossings += 1
		beacon_latched_entities.erase(entity_id)
		_reward_shared_signal_if_earned()
	if selected_branch == blocked_branch:
		selected_branch = SignalRules.opposite_branch(selected_branch)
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
	last_loss_reason = reason
	lastlight_charge = minf(_lastlight_required_charge(), lastlight_charge + _setting_float("lastlight_charge_per_lantern_loss"))
	events.append({"type": &"lantern_lost", "reason": reason, "remaining": lanterns_remaining})
	if lanterns_remaining == 0:
		status = STATUS_FAILURE
		events.append({"type": &"run_completed", "result": status, "reason": last_loss_reason})


func _environment_world_multiplier() -> float:
	if environment_slow_remaining <= 0.0:
		return 1.0
	return float(environment_definition.get("speed_multiplier", 1.0))


func _shade_lock_multiplier(branch_id: StringName) -> float:
	if shade_lock_remaining <= 0.0 or branch_id != shade_lock_branch:
		return 1.0
	return float(settings.get("shade_lock_speed_multiplier", 1.0))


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
	elif effect not in ["branch_speed", "exclude_target_branch"]:
		return
	environment_triggered = true
	if entity_id == &"caravan":
		var risk_charge: float = float(environment_definition.get("risk_charge", 0.0))
		lastlight_charge = minf(_lastlight_required_charge(), lastlight_charge + risk_charge)
		var risk_score: int = int(environment_definition.get("risk_score", 0))
		score += risk_score
		events.append({"type": &"environment_triggered", "entity_id": entity_id, "environment_id": environment_definition.get("id", ""), "risk_score": risk_score})


func _update_beacon_latches() -> void:
	if active_signal_id != SIGNAL_BEACON:
		return
	var radius: float = _setting_float("beacon_radius_progress")
	var junction: float = _setting_float("junction_progress")
	if not caravan_crossed_junction and absf(caravan_progress - junction) <= radius:
		beacon_latched_entities[&"caravan"] = true
	if not shadow_crossed_junction and absf(shadow_progress - junction) <= radius:
		beacon_latched_entities[&"shadow"] = true


func _reward_shared_signal_if_earned() -> void:
	if shared_signal_rewarded or active_signal_crossings < 2:
		return
	shared_signal_rewarded = true
	lastlight_charge = minf(
		_lastlight_required_charge(),
		lastlight_charge + _setting_float("lastlight_charge_per_shared_signal")
	)


func _lastlight_threat_multiplier() -> float:
	return _setting_float("lastlight_threat_speed_multiplier") if lastlight_remaining > 0.0 else 1.0


func _setting_float(key: String) -> float:
	var value: Variant = settings.get(key, 0.0)
	return float(value)


func _setting_int(key: String) -> int:
	var value: Variant = settings.get(key, 0)
	return int(value)


func _lastlight_required_charge() -> float:
	return maxf(0.01, _setting_float("lastlight_required_charge"))
