class_name LumenGameplayWorldBuilder
extends RefCounted

const WorldStyle = preload("res://src/presentation/world/world_style.gd")
const RouteLayouts = preload("res://src/core/route_graph/route_layouts.gd")


static func build(world_root: Node3D, signal_root: Node3D) -> Dictionary:
	var route_layout_root: Node3D = Node3D.new()
	route_layout_root.name = "RouteLayout"
	world_root.add_child(route_layout_root)
	configure_route_layout(route_layout_root, "open_fork")
	var forest_composition_root: Node3D = Node3D.new()
	forest_composition_root.name = "ForestComposition"
	world_root.add_child(forest_composition_root)
	configure_forest_composition(forest_composition_root, "open_fork")
	var sanctuary: Node3D = WorldStyle.spawn_asset(world_root, "sanctuary.glb", "Sanctuary", Vector3(0.0, 0.0, -6.7), Vector3.ONE * 0.68)
	var caravan: Node3D = WorldStyle.spawn_asset(world_root, "lantern_caravan.glb", "Caravan", Vector3.ZERO, Vector3.ONE * 0.82)
	var lantern_glows: Array[MeshInstance3D] = _build_lantern_glows(caravan)
	var shadow: Node3D = WorldStyle.spawn_asset(world_root, "pursuing_shadow.glb", "PursuingShadow", Vector3.ZERO, Vector3.ONE * 0.82)
	var shade: Node3D = WorldStyle.spawn_asset(world_root, "shade.glb", "Shade", Vector3.ZERO, Vector3.ONE * 0.74)
	shade.visible = false
	var signals: Dictionary[StringName, Node3D] = {}
	signals[&"guide"] = WorldStyle.spawn_asset(signal_root, "signal_guide.glb", "GuidePreview", Vector3.ZERO, Vector3.ONE * 0.86)
	signals[&"anchor"] = WorldStyle.spawn_asset(signal_root, "signal_anchor.glb", "AnchorPreview", Vector3.ZERO, Vector3.ONE * 0.86)
	signals[&"beacon"] = WorldStyle.spawn_asset(signal_root, "signal_beacon.glb", "BeaconPreview", Vector3.ZERO, Vector3.ONE * 0.86)
	for signal_view: Node3D in signals.values():
		signal_view.visible = false
	var advancing_shadow: Node3D = _build_advancing_shadow(world_root)
	return {
		"sanctuary": sanctuary,
		"route_layout_root": route_layout_root,
		"forest_composition_root": forest_composition_root,
		"caravan": caravan,
		"lantern_glows": lantern_glows,
		"shadow": shadow,
		"shade": shade,
		"signals": signals,
		"advancing_shadow": advancing_shadow,
	}


static func configure_route_layout(route_layout_root: Node3D, layout_id: String) -> void:
	for child: Node in route_layout_root.get_children():
		child.queue_free()
	var selected_layout: String = layout_id if RouteLayouts.is_valid(layout_id) else "open_fork"
	var junction: Node3D = WorldStyle.spawn_asset(route_layout_root, "route_junction.glb", "RouteJunction", Vector3.ZERO, _junction_scale(selected_layout))
	junction.rotation_degrees.y = _junction_yaw(selected_layout)
	WorldStyle.spawn_asset(route_layout_root, "route_straight.glb", "RouteExit", Vector3(0.0, 0.0, -9.5))
	WorldStyle.spawn_asset(route_layout_root, "route_straight.glb", "RouteEntry", Vector3(0.0, 0.0, 9.5))
	if selected_layout in ["left_sweep", "right_sweep", "split_curve"]:
		var curve_yaw: float = -32.0 if selected_layout == "left_sweep" else 32.0
		WorldStyle.spawn_asset(route_layout_root, "route_curve.glb", "RouteCurveAccent", Vector3(0.0, 0.01, -1.0), Vector3.ONE * 0.92).rotation_degrees.y = curve_yaw
	_build_route_ribbons(route_layout_root, selected_layout)
	if not route_layout_root.is_queued_for_deletion():
		route_layout_root.scale = Vector3.ONE * 0.92
		var tween: Tween = route_layout_root.create_tween()
		tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(route_layout_root, "scale", Vector3.ONE, 0.24)


static func configure_forest_composition(forest_root: Node3D, layout_id: String) -> void:
	for child: Node in forest_root.get_children():
		child.queue_free()
	var selected_layout: String = layout_id if RouteLayouts.is_valid(layout_id) else "open_fork"
	for prop: Dictionary in _forest_props(selected_layout):
		var instance: Node3D = WorldStyle.spawn_asset(
			forest_root,
			str(prop["asset"]),
			"ForestProp",
			prop["position"] as Vector3,
			Vector3.ONE * float(prop["scale"])
		)
		instance.rotation_degrees.y = float(prop["yaw"])
	_build_terrain_silhouettes(forest_root, selected_layout)


static func _build_route_ribbons(parent: Node3D, layout_id: String) -> void:
	var material: StandardMaterial3D = WorldStyle.palette_material("mat_path")
	for branch_id: StringName in [&"left", &"right"]:
		var points: PackedVector2Array = RouteLayouts.route_points(layout_id, branch_id)
		for index: int in range(points.size() - 1):
			var start: Vector3 = Vector3(points[index].x, 0.065, points[index].y)
			var end: Vector3 = Vector3(points[index + 1].x, 0.065, points[index + 1].y)
			var ribbon: MeshInstance3D = MeshInstance3D.new()
			var mesh: BoxMesh = BoxMesh.new()
			mesh.size = Vector3(_branch_width(layout_id, branch_id), 0.11, start.distance_to(end))
			ribbon.mesh = mesh
			ribbon.material_override = material
			ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ribbon.look_at_from_position(start.lerp(end, 0.5), end, Vector3.UP)
			parent.add_child(ribbon)


static func _junction_scale(layout_id: String) -> Vector3:
	return Vector3.ONE * (0.76 if layout_id == "narrow_fork" else 1.08 if layout_id == "shade_gate" else 1.0)


static func _junction_yaw(layout_id: String) -> float:
	match layout_id:
		"left_sweep":
			return -18.0
		"right_sweep":
			return 18.0
		"split_curve":
			return 8.0
		"shade_gate":
			return 180.0
	return 0.0


static func _branch_width(layout_id: String, branch_id: StringName) -> float:
	if layout_id == "narrow_fork" and branch_id == &"left":
		return 0.78
	return 1.12


static func _build_lantern_glows(caravan: Node3D) -> Array[MeshInstance3D]:
	var glows: Array[MeshInstance3D] = []
	var positions: Array[Vector3] = [Vector3(-0.55, 0.92, -0.03), Vector3(0.0, 1.02, -0.03), Vector3(0.55, 0.92, -0.03)]
	var material: StandardMaterial3D = WorldStyle.palette_material("mat_gold")
	for position: Vector3 in positions:
		var glow: MeshInstance3D = MeshInstance3D.new()
		glow.name = "LanternGlow"
		var mesh: CylinderMesh = CylinderMesh.new()
		mesh.top_radius = 0.025
		mesh.bottom_radius = 0.16
		mesh.height = 0.46
		mesh.radial_segments = 6
		glow.mesh = mesh
		glow.material_override = material
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		glow.position = position
		caravan.add_child(glow)
		glows.append(glow)
	return glows


static func _forest_props(layout_id: String) -> Array[Dictionary]:
	var props: Array[Dictionary] = [
		{"asset": "tree.glb", "position": Vector3(-4.9, 0.0, -4.7), "scale": 0.94, "yaw": -12.0},
		{"asset": "tree.glb", "position": Vector3(4.9, 0.0, -4.2), "scale": 0.86, "yaw": 26.0},
		{"asset": "tree.glb", "position": Vector3(-4.7, 0.0, 3.8), "scale": 0.76, "yaw": 18.0},
		{"asset": "tree.glb", "position": Vector3(4.8, 0.0, 3.5), "scale": 0.88, "yaw": -30.0},
		{"asset": "tree.glb", "position": Vector3(-5.4, 0.0, -8.0), "scale": 1.08, "yaw": 8.0},
		{"asset": "tree.glb", "position": Vector3(5.5, 0.0, -7.6), "scale": 1.0, "yaw": -18.0},
		{"asset": "rock.glb", "position": Vector3(-3.9, 0.0, -0.8), "scale": 0.72, "yaw": 30.0},
		{"asset": "rock.glb", "position": Vector3(4.0, 0.0, -1.7), "scale": 0.55, "yaw": -14.0},
		{"asset": "grass_cluster.glb", "position": Vector3(-3.6, 0.0, 2.7), "scale": 1.15, "yaw": 0.0},
		{"asset": "grass_cluster.glb", "position": Vector3(3.7, 0.0, 2.5), "scale": 1.05, "yaw": 35.0},
	]
	match layout_id:
		"left_sweep":
			props.append_array([
				{"asset": "tree.glb", "position": Vector3(-3.8, 0.0, -0.4), "scale": 0.62, "yaw": 44.0},
				{"asset": "rock.glb", "position": Vector3(3.2, 0.0, -3.6), "scale": 0.95, "yaw": -28.0},
			])
		"right_sweep":
			props.append_array([
				{"asset": "tree.glb", "position": Vector3(3.8, 0.0, -0.4), "scale": 0.62, "yaw": -44.0},
				{"asset": "rock.glb", "position": Vector3(-3.2, 0.0, -3.6), "scale": 0.95, "yaw": 28.0},
			])
		"narrow_fork":
			props.append_array([
				{"asset": "tree.glb", "position": Vector3(-2.35, 0.0, 0.2), "scale": 1.12, "yaw": 14.0},
				{"asset": "grass_cluster.glb", "position": Vector3(2.9, 0.0, -0.2), "scale": 1.36, "yaw": 20.0},
			])
		"split_curve":
			props.append_array([
				{"asset": "rock.glb", "position": Vector3(-2.9, 0.0, 1.0), "scale": 1.04, "yaw": 12.0},
				{"asset": "rock.glb", "position": Vector3(2.9, 0.0, -0.6), "scale": 0.86, "yaw": -18.0},
				{"asset": "grass_cluster.glb", "position": Vector3(-3.2, 0.0, -2.3), "scale": 1.28, "yaw": 44.0},
			])
		"shade_gate":
			props.append_array([
				{"asset": "tree.glb", "position": Vector3(-3.4, 0.0, -1.0), "scale": 1.24, "yaw": -6.0},
				{"asset": "tree.glb", "position": Vector3(3.4, 0.0, -1.0), "scale": 1.24, "yaw": 6.0},
			])
	return props


static func _build_terrain_silhouettes(parent: Node3D, layout_id: String) -> void:
	var material: StandardMaterial3D = WorldStyle.palette_material("mat_moss")
	var offsets: Array[Vector3] = [Vector3(-5.1, 0.1, 0.4), Vector3(5.1, 0.1, -2.4)]
	if layout_id == "left_sweep":
		offsets[0] = Vector3(-4.6, 0.1, -1.5)
	elif layout_id == "right_sweep":
		offsets[1] = Vector3(4.6, 0.1, -1.5)
	elif layout_id == "shade_gate":
		offsets = [Vector3(-4.8, 0.1, -0.9), Vector3(4.8, 0.1, -0.9)]
	for index: int in range(offsets.size()):
		var silhouette: MeshInstance3D = MeshInstance3D.new()
		var mesh: PrismMesh = PrismMesh.new()
		mesh.size = Vector3(2.6, 0.48 + float(index) * 0.12, 2.2)
		silhouette.mesh = mesh
		silhouette.material_override = material
		silhouette.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		silhouette.position = offsets[index]
		parent.add_child(silhouette)


static func _build_advancing_shadow(world_root: Node3D) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "AdvancingShadowBoundary"
	world_root.add_child(root)
	var shadow_material: StandardMaterial3D = WorldStyle.palette_material("mat_shadow")
	for index: int in range(5):
		var column: MeshInstance3D = MeshInstance3D.new()
		var mesh: PrismMesh = PrismMesh.new()
		mesh.size = Vector3(2.2, 0.2 + float(index % 3) * 0.07, 0.62)
		column.mesh = mesh
		column.material_override = shadow_material
		column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		column.position = Vector3(-4.4 + float(index) * 2.2, 0.08, 0.0)
		column.rotation_degrees.y = -8.0 + float(index % 3) * 8.0
		root.add_child(column)
	return root
