extends SceneTree

const RouteLayouts = preload("res://src/core/route_graph/route_layouts.gd")
const WorldBuilder = preload("res://src/presentation/world/gameplay_world_builder.gd")

var failures: Array[String] = []


func _init() -> void:
	var root: Node3D = Node3D.new()
	get_root().add_child(root)
	for layout_id: String in RouteLayouts.LAYOUT_IDS:
		var layout_root: Node3D = Node3D.new()
		var forest_root: Node3D = Node3D.new()
		root.add_child(layout_root)
		root.add_child(forest_root)
		WorldBuilder.configure_route_layout(layout_root, layout_id)
		WorldBuilder.configure_forest_composition(forest_root, layout_id)
		_assert_true(layout_root.get_child_count() >= 11, "Layout %s should build routes, landmarks, and reusable route assets" % layout_id)
		_assert_true(forest_root.get_child_count() >= 12, "Layout %s should build a varied forest composition" % layout_id)
		layout_root.queue_free()
		forest_root.queue_free()
	if failures.is_empty():
		print("Lumen Trail route layout presentation tests passed.")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


func _assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
