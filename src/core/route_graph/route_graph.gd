class_name LumenRouteGraph
extends RefCounted

const LEFT_BRANCH: StringName = &"left"
const RIGHT_BRANCH: StringName = &"right"

var routes: Dictionary[StringName, PackedVector2Array] = {}


func _init() -> void:
	routes[LEFT_BRANCH] = PackedVector2Array([
		Vector2(0.0, 6.0),
		Vector2(0.0, 2.0),
		Vector2(-3.0, 0.0),
		Vector2(-2.0, -3.0),
		Vector2(0.0, -6.0),
	])
	routes[RIGHT_BRANCH] = PackedVector2Array([
		Vector2(0.0, 6.0),
		Vector2(0.0, 2.0),
		Vector2(3.0, 0.0),
		Vector2(2.0, -3.0),
		Vector2(0.0, -6.0),
	])


func has_branch(branch_id: StringName) -> bool:
	return routes.has(branch_id)


func sample_route(branch_id: StringName, normalized_progress: float) -> Vector2:
	var selected_branch: StringName = branch_id if routes.has(branch_id) else LEFT_BRANCH
	var raw_points: Variant = routes[selected_branch]
	var points: PackedVector2Array = raw_points as PackedVector2Array
	var clamped_progress: float = clampf(normalized_progress, 0.0, 1.0)
	var segment_count: int = points.size() - 1
	var scaled_progress: float = clamped_progress * float(segment_count)
	var segment_index: int = mini(int(floor(scaled_progress)), segment_count - 1)
	var local_progress: float = scaled_progress - float(segment_index)
	return points[segment_index].lerp(points[segment_index + 1], local_progress)


func sample_center(normalized_progress: float) -> Vector2:
	return Vector2(0.0, lerpf(6.8, -6.2, clampf(normalized_progress, 0.0, 1.0)))
