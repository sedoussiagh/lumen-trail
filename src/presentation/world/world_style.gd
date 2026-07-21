class_name LumenWorldStyle
extends RefCounted

const ASSET_ROOT: String = "res://assets/models/exported/"

static var _material_cache: Dictionary[String, StandardMaterial3D] = {}


static func configure_scene(viewport: Viewport, world_environment: WorldEnvironment, light: DirectionalLight3D, camera: Camera3D) -> void:
	viewport.msaa_3d = Viewport.MSAA_2X
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("081226")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("38516a")
	environment.ambient_light_energy = 0.48
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	light.light_color = Color("b9d9ff")
	light.light_energy = 0.92
	light.shadow_enabled = true
	light.shadow_opacity = 0.56
	light.shadow_blur = 2.0
	light.rotation_degrees = Vector3(-48.0, -34.0, 0.0)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 18.8
	camera.position = Vector3(0.0, 10.9, 17.0)
	camera.look_at(Vector3(0.0, 0.25, -1.0), Vector3.UP)


static func spawn_asset(world_root: Node3D, file_name: String, node_name: String, world_position: Vector3, world_scale: Vector3 = Vector3.ONE) -> Node3D:
	var resource: Resource = load(ASSET_ROOT + file_name)
	if not resource is PackedScene:
		push_error("Unable to load visual asset: %s" % file_name)
		return Node3D.new()
	var instance: Node = (resource as PackedScene).instantiate()
	if not instance is Node3D:
		push_error("Visual asset root is not Node3D: %s" % file_name)
		return Node3D.new()
	var node_3d: Node3D = instance as Node3D
	node_3d.name = node_name
	node_3d.position = world_position
	node_3d.scale = world_scale
	world_root.add_child(node_3d)
	apply_mobile_palette(node_3d)
	return node_3d


static func apply_mobile_palette(root_node: Node) -> void:
	if root_node is MeshInstance3D:
		var mesh_instance: MeshInstance3D = root_node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index: int in range(mesh_instance.mesh.get_surface_count()):
				var source_material: Material = mesh_instance.mesh.surface_get_material(surface_index)
				if source_material == null:
					continue
				var replacement: StandardMaterial3D = palette_material(source_material.resource_name)
				if replacement != null:
					mesh_instance.set_surface_override_material(surface_index, replacement)
				if source_material.resource_name in ["mat_ground", "mat_path", "mat_moss", "mat_grass", "mat_gold", "mat_glass", "mat_cyan", "mat_violet", "mat_crystal", "mat_ember"]:
					mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child: Node in root_node.get_children():
		apply_mobile_palette(child)


static func palette_material(material_name: String) -> StandardMaterial3D:
	if _material_cache.has(material_name):
		return _material_cache[material_name]
	var colors: Dictionary[String, Color] = {
		"mat_ground": Color("102635"),
		"mat_path": Color("607f7a"),
		"mat_bark": Color("43291f"),
		"mat_leaf": Color("176158"),
		"mat_rock": Color("536474"),
		"mat_grass": Color("18705d"),
		"mat_gold": Color("ffb52f"),
		"mat_cyan": Color("35c7d2"),
		"mat_violet": Color("713095"),
		"mat_shadow": Color("100a22"),
		"mat_crystal": Color("71dfc6"),
		"mat_stone": Color("647789"),
		"mat_moss": Color("287161"),
		"mat_root": Color("35231f"),
		"mat_glass": Color("ffe6a0"),
		"mat_ember": Color("ff773d"),
	}
	if not colors.has(material_name):
		return null
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.resource_name = material_name
	material.albedo_color = colors[material_name]
	material.roughness = 0.76
	if material_name in ["mat_gold", "mat_cyan", "mat_violet", "mat_crystal", "mat_glass", "mat_ember"]:
		material.emission_enabled = true
		material.emission = colors[material_name]
		material.emission_energy_multiplier = 1.5 if material_name in ["mat_gold", "mat_glass"] else 0.72
	if material_name == "mat_gold":
		material.metallic = 0.25
		material.roughness = 0.42
	_material_cache[material_name] = material
	return material
