class_name LumenRouteGraph
extends RefCounted

const LEFT_BRANCH: StringName = &"left"
const RIGHT_BRANCH: StringName = &"right"
const RouteLayouts = preload("res://src/core/route_graph/route_layouts.gd")

var routes: Dictionary[StringName, PackedVector2Array] = {}
var layout_id: String = "open_fork"


func _init() -> void:
	configure_layout("open_fork")


func configure_layout(next_layout_id: String) -> void:
	layout_id = next_layout_id if RouteLayouts.is_valid(next_layout_id) else "open_fork"
	routes[LEFT_BRANCH] = RouteLayouts.route_points(layout_id, LEFT_BRANCH)
	routes[RIGHT_BRANCH] = RouteLayouts.route_points(layout_id, RIGHT_BRANCH)


func get_branch_target(branch_id: StringName) -> Vector2:
	return RouteLayouts.branch_target(layout_id, branch_id)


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
