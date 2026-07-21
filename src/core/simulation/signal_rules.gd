class_name LumenSignalRules
extends RefCounted

const SIGNAL_ANCHOR: StringName = &"anchor"
const BRANCH_LEFT: StringName = &"left"
const BRANCH_RIGHT: StringName = &"right"


static func movement_multiplier_for(
	progress: float,
	branch: StringName,
	crossed_junction: bool,
	active_signal_id: StringName,
	branch_speed_multipliers: Dictionary[StringName, float],
	settings: Dictionary
) -> float:
	var multiplier: float = 1.0
	if active_signal_id == SIGNAL_ANCHOR:
		var junction: float = float(settings.get("junction_progress", 0.0))
		var radius: float = float(settings.get("anchor_radius_progress", 0.0))
		if absf(progress - junction) <= radius:
			multiplier = float(settings.get("anchor_speed_multiplier", 1.0))
	if crossed_junction and branch_speed_multipliers.has(branch):
		multiplier *= branch_speed_multipliers[branch]
	return multiplier


static func duration_for(signal_id: StringName, settings: Dictionary) -> float:
	match signal_id:
		&"guide":
			return float(settings.get("guide_duration_seconds", 0.0))
		&"anchor":
			return float(settings.get("anchor_duration_seconds", 0.0))
		&"beacon":
			return float(settings.get("beacon_duration_seconds", 0.0))
	return 0.0


static func opposite_branch(branch: StringName) -> StringName:
	return BRANCH_RIGHT if branch == BRANCH_LEFT else BRANCH_LEFT
