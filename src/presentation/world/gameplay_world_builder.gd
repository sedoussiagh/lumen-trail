class_name LumenGameplayWorldBuilder
extends RefCounted

const WorldStyle = preload("res://src/presentation/world/world_style.gd")


static func build(world_root: Node3D, signal_root: Node3D) -> Dictionary:
	WorldStyle.spawn_asset(world_root, "route_junction.glb", "RouteJunction", Vector3.ZERO)
	WorldStyle.spawn_asset(world_root, "route_straight.glb", "RouteExit", Vector3(0.0, 0.0, -9.5))
	WorldStyle.spawn_asset(world_root, "route_straight.glb", "RouteEntry", Vector3(0.0, 0.0, 9.5))
	var sanctuary: Node3D = WorldStyle.spawn_asset(world_root, "sanctuary.glb", "Sanctuary", Vector3(0.0, 0.0, -6.7), Vector3.ONE * 0.68)
	var caravan: Node3D = WorldStyle.spawn_asset(world_root, "lantern_caravan.glb", "Caravan", Vector3.ZERO, Vector3.ONE * 0.82)
	var shadow: Node3D = WorldStyle.spawn_asset(world_root, "pursuing_shadow.glb", "PursuingShadow", Vector3.ZERO, Vector3.ONE * 0.82)
	var shade: Node3D = WorldStyle.spawn_asset(world_root, "shade.glb", "Shade", Vector3.ZERO, Vector3.ONE * 0.74)
	shade.visible = false
	var signals: Dictionary[StringName, Node3D] = {}
	signals[&"guide"] = WorldStyle.spawn_asset(signal_root, "signal_guide.glb", "GuidePreview", Vector3.ZERO, Vector3.ONE * 0.86)
	signals[&"anchor"] = WorldStyle.spawn_asset(signal_root, "signal_anchor.glb", "AnchorPreview", Vector3.ZERO, Vector3.ONE * 0.86)
	signals[&"beacon"] = WorldStyle.spawn_asset(signal_root, "signal_beacon.glb", "BeaconPreview", Vector3.ZERO, Vector3.ONE * 0.86)
	for signal_view: Node3D in signals.values():
		signal_view.visible = false
	_spawn_forest(world_root)
	var advancing_shadow: Node3D = _build_advancing_shadow(world_root)
	return {
		"sanctuary": sanctuary,
		"caravan": caravan,
		"shadow": shadow,
		"shade": shade,
		"signals": signals,
		"advancing_shadow": advancing_shadow,
	}


static func _spawn_forest(world_root: Node3D) -> void:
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
	for prop: Dictionary in props:
		var instance: Node3D = WorldStyle.spawn_asset(
			world_root,
			str(prop["asset"]),
			"ForestProp",
			prop["position"] as Vector3,
			Vector3.ONE * float(prop["scale"])
		)
		instance.rotation_degrees.y = float(prop["yaw"])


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
