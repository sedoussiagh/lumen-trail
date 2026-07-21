class_name LumenTacticalFx
extends Node3D

const LEFT_BRANCH: StringName = &"left"
const RIGHT_BRANCH: StringName = &"right"
const CYAN: Color = Color("55e2e8")
const GOLD: Color = Color("ffc34f")
const VIOLET: Color = Color("9b62db")
const AMBER: Color = Color("ff9854")
const RouteLayouts = preload("res://src/core/route_graph/route_layouts.gd")

var preview_root: Node3D
var intent_root: Node3D
var environment_root: Node3D
var shade_root: Node3D
var beacon_tether_root: Node3D
var entity_rings: Array[MeshInstance3D] = []
var intent_dots: Array[MeshInstance3D] = []
var material_cache: Dictionary[String, StandardMaterial3D] = {}
var preview_key: String = ""
var environment_key: String = ""
var shade_key: String = ""
var reduced_motion: bool = false
var layout_id: String = "open_fork"


func _ready() -> void:
	preview_root = _new_root("SignalPreview")
	intent_root = _new_root("ThreatIntent")
	environment_root = _new_root("EnvironmentPreview")
	shade_root = _new_root("ShadePreview")
	beacon_tether_root = _new_root("BeaconTethers")
	for index: int in range(2):
		var tether: MeshInstance3D = _create_box(Vector3(0.08, 0.05, 0.1), CYAN)
		tether.visible = false
		beacon_tether_root.add_child(tether)
	for index: int in range(2):
		var ring: MeshInstance3D = _create_ring(CYAN, 0.58, 0.045)
		ring.visible = false
		add_child(ring)
		entity_rings.append(ring)
	for index: int in range(3):
		var dot: MeshInstance3D = _create_box(Vector3(0.16, 0.06, 0.36), VIOLET)
		intent_root.add_child(dot)
		intent_dots.append(dot)


func set_reduced_motion(enabled: bool) -> void:
	reduced_motion = enabled


func set_layout(next_layout_id: String) -> void:
	layout_id = next_layout_id if RouteLayouts.is_valid(next_layout_id) else "open_fork"
	preview_key = ""
	environment_key = ""
	shade_key = ""


func set_preview(signal_id: StringName, branch_id: StringName, beacon_radius: float) -> void:
	var key: String = "%s:%s:%.3f" % [signal_id, branch_id, beacon_radius]
	if key == preview_key:
		return
	preview_key = key
	_clear_children(preview_root)
	for ring: MeshInstance3D in entity_rings:
		ring.visible = signal_id != &""
	if signal_id == &"":
		return
	if signal_id == &"anchor":
		var anchor_ring: MeshInstance3D = _create_ring(CYAN, 2.25, 0.09)
		anchor_ring.position = Vector3(0.0, 0.09, 0.7)
		preview_root.add_child(anchor_ring)
		_add_cross(preview_root, Vector3(0.0, 0.1, 0.7), CYAN, 0.7)
		return
	var branches: Array[StringName] = []
	if branch_id in [LEFT_BRANCH, RIGHT_BRANCH]:
		branches.append(branch_id)
	else:
		branches.append(LEFT_BRANCH)
		branches.append(RIGHT_BRANCH)
	for target_branch: StringName in branches:
		_add_branch_path(preview_root, target_branch, CYAN, signal_id == &"guide")
	if signal_id == &"beacon":
		var radius_scale: float = clampf(beacon_radius * 9.0, 1.3, 3.3)
		var beacon_ring: MeshInstance3D = _create_ring(CYAN, radius_scale, 0.075)
		beacon_ring.position = Vector3(0.0, 0.11, 0.65)
		preview_root.add_child(beacon_ring)


func update_entity_previews(caravan_position: Vector3, shadow_position: Vector3, signal_id: StringName) -> void:
	if entity_rings.size() != 2:
		return
	var visible: bool = signal_id != &""
	entity_rings[0].visible = visible
	entity_rings[1].visible = visible
	entity_rings[0].position = caravan_position + Vector3(0.0, 0.04, 0.0)
	entity_rings[1].position = shadow_position + Vector3(0.0, 0.04, 0.0)
	var tether_visible: bool = signal_id == &"beacon"
	for index: int in range(beacon_tether_root.get_child_count()):
		var tether: MeshInstance3D = beacon_tether_root.get_child(index) as MeshInstance3D
		var source: Vector3 = caravan_position if index == 0 else shadow_position
		var target: Vector3 = Vector3(0.0, 0.18, 0.7)
		var length: float = source.distance_to(target)
		tether.visible = tether_visible
		if tether_visible:
			(tether.mesh as BoxMesh).size = Vector3(0.075, 0.045, length)
			tether.look_at_from_position(source.lerp(target, 0.5) + Vector3(0.0, 0.12, 0.0), target + Vector3(0.0, 0.12, 0.0), Vector3.UP)


func update_threat_intent(shadow_position: Vector3, branch_id: StringName) -> void:
	var target_point: Vector2 = RouteLayouts.branch_target(layout_id, branch_id)
	var target: Vector3 = Vector3(target_point.x, 0.13, target_point.y)
	for index: int in range(intent_dots.size()):
		var weight: float = float(index + 1) / float(intent_dots.size() + 1)
		intent_dots[index].position = shadow_position.lerp(target, weight) + Vector3(0.0, 0.1, 0.0)
		intent_dots[index].rotation.y = -0.65 if branch_id == LEFT_BRANCH else 0.65


func set_environment_preview(branch_id: StringName, effect_id: String) -> void:
	var key: String = "%s:%s" % [branch_id, effect_id]
	if key == environment_key:
		return
	environment_key = key
	_clear_children(environment_root)
	if effect_id.is_empty():
		return
	var target_point: Vector2 = RouteLayouts.branch_target(layout_id, branch_id)
	var marker_position: Vector3 = Vector3(target_point.x, 0.14, target_point.y)
	var warning_ring: MeshInstance3D = _create_ring(AMBER, 0.9, 0.08)
	warning_ring.position = marker_position
	environment_root.add_child(warning_ring)
	if effect_id in ["block_after_first_crossing", "preblocked_branch"]:
		_add_cross(environment_root, marker_position, AMBER, 0.9)
	else:
		var diamond: MeshInstance3D = _create_box(Vector3(0.36, 0.09, 0.36), AMBER)
		diamond.position = marker_position
		diamond.rotation.y = PI * 0.25
		environment_root.add_child(diamond)


func set_shade_lock_preview(branch_id: StringName, telegraphed: bool, active: bool) -> void:
	var key: String = "%s:%s:%s" % [branch_id, telegraphed, active]
	if key == shade_key:
		return
	shade_key = key
	_clear_children(shade_root)
	if branch_id == &"" or not (telegraphed or active):
		return
	var color: Color = VIOLET if active else AMBER
	var route_points: PackedVector2Array = RouteLayouts.route_points(layout_id, branch_id)
	for index: int in range(1, route_points.size() - 1):
		var point: Vector2 = route_points[index]
		var marker: MeshInstance3D = _create_box(Vector3(0.32, 0.11, 0.32), color)
		marker.position = Vector3(point.x, 0.15, point.y)
		marker.rotation.y = PI * 0.25
		shade_root.add_child(marker)
	var branch_target: Vector2 = RouteLayouts.branch_target(layout_id, branch_id)
	var ring: MeshInstance3D = _create_ring(color, 0.82 if active else 0.64, 0.075)
	ring.position = Vector3(branch_target.x, 0.12, branch_target.y)
	shade_root.add_child(ring)


func pulse(feedback_id: StringName, world_position: Vector3) -> void:
	var color: Color = GOLD if feedback_id in [&"lastlight_activated", &"run_completed"] else CYAN
	if feedback_id in [&"lantern_lost", &"shade_lock_activated"]:
		color = VIOLET
	var pulse_ring: MeshInstance3D = _create_ring(color, 0.7, 0.08)
	pulse_ring.position = world_position + Vector3(0.0, 0.18, 0.0)
	pulse_ring.scale = Vector3.ONE * 0.4
	add_child(pulse_ring)
	if reduced_motion:
		pulse_ring.scale = Vector3.ONE
		get_tree().create_timer(0.18).timeout.connect(pulse_ring.queue_free)
		return
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(pulse_ring, "scale", Vector3.ONE * 2.25, 0.42)
	tween.tween_callback(pulse_ring.queue_free)


func _add_branch_path(parent: Node3D, branch_id: StringName, color: Color, chevrons: bool) -> void:
	var route_points: PackedVector2Array = RouteLayouts.route_points(layout_id, branch_id)
	var points: Array[Vector3] = []
	for route_point: Vector2 in route_points.slice(1, 4):
		points.append(Vector3(route_point.x, 0.11, route_point.y))
	for index: int in range(points.size() - 1):
		parent.add_child(_create_segment(points[index], points[index + 1], color, 0.22))
	if chevrons:
		for weight: float in [0.48, 0.82]:
			var marker: MeshInstance3D = _create_box(Vector3(0.25, 0.065, 0.25), color)
			marker.position = points[0].lerp(points[2], weight)
			marker.rotation.y = PI * 0.25
			parent.add_child(marker)


func _add_cross(parent: Node3D, position_value: Vector3, color: Color, size: float) -> void:
	for rotation_value: float in [PI * 0.25, -PI * 0.25]:
		var bar: MeshInstance3D = _create_box(Vector3(0.12, 0.1, size), color)
		bar.position = position_value
		bar.rotation.y = rotation_value
		parent.add_child(bar)


func _create_segment(start: Vector3, end: Vector3, color: Color, width: float) -> MeshInstance3D:
	var midpoint: Vector3 = start.lerp(end, 0.5)
	var length: float = start.distance_to(end)
	var segment: MeshInstance3D = _create_box(Vector3(width, 0.055, length), color)
	segment.look_at_from_position(midpoint, end, Vector3.UP)
	return segment


func _create_ring(color: Color, radius: float, ring_width: float) -> MeshInstance3D:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	var mesh: TorusMesh = TorusMesh.new()
	mesh.inner_radius = maxf(0.05, radius - ring_width)
	mesh.outer_radius = radius
	mesh.rings = 24
	mesh.ring_segments = 8
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _emissive_material(color)
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh_instance


func _create_box(size: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _emissive_material(color)
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh_instance


func _emissive_material(color: Color) -> StandardMaterial3D:
	var key: String = color.to_html()
	if material_cache.has(key):
		return material_cache[key]
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.9
	material.roughness = 0.55
	material_cache[key] = material
	return material


func _new_root(node_name: String) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = node_name
	add_child(root)
	return root


func _clear_children(root: Node) -> void:
	for child: Node in root.get_children():
		child.queue_free()
