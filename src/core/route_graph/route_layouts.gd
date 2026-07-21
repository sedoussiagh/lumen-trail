class_name LumenRouteLayouts
extends RefCounted

const LEFT_BRANCH: StringName = &"left"
const RIGHT_BRANCH: StringName = &"right"
const LAYOUT_IDS: PackedStringArray = [
	"open_fork",
	"left_sweep",
	"right_sweep",
	"narrow_fork",
	"split_curve",
	"shade_gate",
]


static func is_valid(layout_id: String) -> bool:
	return layout_id in LAYOUT_IDS


static func route_points(layout_id: String, branch_id: StringName) -> PackedVector2Array:
	var selected_layout: String = layout_id if is_valid(layout_id) else "open_fork"
	match selected_layout:
		"left_sweep":
			return _left_sweep(branch_id)
		"right_sweep":
			return _right_sweep(branch_id)
		"narrow_fork":
			return _narrow_fork(branch_id)
		"split_curve":
			return _split_curve(branch_id)
		"shade_gate":
			return _shade_gate(branch_id)
	return _open_fork(branch_id)


static func branch_target(layout_id: String, branch_id: StringName) -> Vector2:
	var points: PackedVector2Array = route_points(layout_id, branch_id)
	var target_index: int = mini(2, points.size() - 1)
	return points[target_index]


static func _open_fork(branch_id: StringName) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0, 6.0), Vector2(0.0, 2.0), Vector2(-3.0 if branch_id == LEFT_BRANCH else 3.0, 0.0),
		Vector2(-2.0 if branch_id == LEFT_BRANCH else 2.0, -3.0), Vector2(0.0, -6.0),
	])


static func _left_sweep(branch_id: StringName) -> PackedVector2Array:
	if branch_id == LEFT_BRANCH:
		return PackedVector2Array([Vector2(0.0, 6.0), Vector2(-0.4, 2.3), Vector2(-3.8, 0.5), Vector2(-3.1, -2.8), Vector2(0.0, -6.0)])
	return PackedVector2Array([Vector2(0.0, 6.0), Vector2(0.3, 2.3), Vector2(2.1, 0.7), Vector2(1.6, -2.8), Vector2(0.0, -6.0)])


static func _right_sweep(branch_id: StringName) -> PackedVector2Array:
	var mirrored_branch: StringName = RIGHT_BRANCH if branch_id == LEFT_BRANCH else LEFT_BRANCH
	var mirrored: PackedVector2Array = _left_sweep(mirrored_branch)
	for index: int in range(mirrored.size()):
		var point: Vector2 = mirrored[index]
		point.x = -point.x
		mirrored[index] = point
	return mirrored


static func _narrow_fork(branch_id: StringName) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0, 6.0), Vector2(0.0, 2.0), Vector2(-1.85 if branch_id == LEFT_BRANCH else 3.45, 0.2),
		Vector2(-1.25 if branch_id == LEFT_BRANCH else 2.75, -3.2), Vector2(0.0, -6.0),
	])


static func _split_curve(branch_id: StringName) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0, 6.0), Vector2(0.0, 2.2), Vector2(-3.25 if branch_id == LEFT_BRANCH else 3.25, 0.85),
		Vector2(-2.5 if branch_id == LEFT_BRANCH else 2.5, -1.8), Vector2(0.0, -6.0),
	])


static func _shade_gate(branch_id: StringName) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0, 6.0), Vector2(0.0, 2.4), Vector2(-3.55 if branch_id == LEFT_BRANCH else 3.55, 0.25),
		Vector2(-2.75 if branch_id == LEFT_BRANCH else 2.75, -3.0), Vector2(0.0, -6.0),
	])
