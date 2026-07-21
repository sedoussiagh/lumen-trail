extends Node3D

const ASSET_ROOT: String = "res://assets/models/exported/"

@onready var world_environment: WorldEnvironment = $WorldEnvironment
@onready var directional_light: DirectionalLight3D = $DirectionalLight3D
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var world_root: Node3D = $WorldRoot
@onready var title_label: Label = $CanvasLayer/SafeArea/TopPanel/Content/Title
@onready var subtitle_label: Label = $CanvasLayer/SafeArea/TopPanel/Content/Subtitle

var caravan_view: Node3D
var elapsed_visual_time: float = 0.0


func _ready() -> void:
	_setup_environment()
	_build_visual_target()
	title_label.text = tr("game.title")
	subtitle_label.text = tr("lab.visual.subtitle")
	_capture_visual_target_if_requested.call_deferred()


func _process(delta: float) -> void:
	elapsed_visual_time += delta
	if caravan_view != null:
		caravan_view.position.y = 0.12 + sin(elapsed_visual_time * 2.0) * 0.08


func _setup_environment() -> void:
	get_viewport().msaa_3d = Viewport.MSAA_2X
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("081226")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("38516a")
	environment.ambient_light_energy = 0.58
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment

	directional_light.light_color = Color("b8d8ff")
	directional_light.light_energy = 0.78
	directional_light.shadow_enabled = true
	directional_light.shadow_opacity = 0.48
	directional_light.shadow_blur = 2.0
	directional_light.rotation_degrees = Vector3(-52.0, -28.0, 0.0)

	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 20.0
	camera.position = Vector3(0.0, 15.5, 14.5)
	camera.look_at(Vector3(0.0, 0.0, -0.5), Vector3.UP)


func _build_visual_target() -> void:
	_spawn_asset("route_junction.glb", "RouteJunction", Vector3.ZERO, Vector3.ONE)
	_spawn_asset("route_straight.glb", "RouteExit", Vector3(0.0, 0.0, -9.5), Vector3.ONE)
	_spawn_asset("route_straight.glb", "RouteEntry", Vector3(0.0, 0.0, 9.5), Vector3.ONE)
	_spawn_asset("sanctuary.glb", "Sanctuary", Vector3(0.0, 0.0, -6.7), Vector3(0.78, 0.78, 0.78))
	caravan_view = _spawn_asset("lantern_caravan.glb", "Caravan", Vector3(0.0, 0.12, 4.1), Vector3(0.82, 0.82, 0.82))
	_spawn_asset("pursuing_shadow.glb", "PursuingShadow", Vector3(-2.8, 0.05, 1.8), Vector3(0.82, 0.82, 0.82))
	_spawn_asset("signal_guide.glb", "Guide", Vector3(2.55, 0.05, 1.4), Vector3(0.95, 0.95, 0.95))

	var prop_layout: Array[Dictionary] = [
		{"asset": "tree.glb", "position": Vector3(-4.9, 0.0, -4.8), "scale": 1.05},
		{"asset": "tree.glb", "position": Vector3(4.8, 0.0, -4.2), "scale": 0.9},
		{"asset": "tree.glb", "position": Vector3(-4.5, 0.0, 3.7), "scale": 0.8},
		{"asset": "tree.glb", "position": Vector3(4.7, 0.0, 3.4), "scale": 1.0},
		{"asset": "rock.glb", "position": Vector3(-3.8, 0.0, -0.8), "scale": 0.8},
		{"asset": "rock.glb", "position": Vector3(3.9, 0.0, -1.5), "scale": 0.62},
		{"asset": "grass_cluster.glb", "position": Vector3(-3.4, 0.0, 2.7), "scale": 1.25},
		{"asset": "grass_cluster.glb", "position": Vector3(3.3, 0.0, 2.3), "scale": 1.1},
	]
	for prop: Dictionary in prop_layout:
		var position_value: Vector3 = prop["position"] as Vector3
		var scale_value: float = float(prop["scale"])
		_spawn_asset(str(prop["asset"]), "EnvironmentProp", position_value, Vector3.ONE * scale_value)


func _spawn_asset(file_name: String, node_name: String, world_position: Vector3, world_scale: Vector3) -> Node3D:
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
	_apply_mobile_palette(node_3d)
	return node_3d


func _apply_mobile_palette(root_node: Node) -> void:
	if root_node is MeshInstance3D:
		var mesh_instance: MeshInstance3D = root_node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index: int in range(mesh_instance.mesh.get_surface_count()):
				var source_material: Material = mesh_instance.mesh.surface_get_material(surface_index)
				if source_material == null:
					continue
				var material_name: String = source_material.resource_name
				var replacement: StandardMaterial3D = _palette_material(material_name)
				if replacement != null:
					mesh_instance.set_surface_override_material(surface_index, replacement)
	for child: Node in root_node.get_children():
		_apply_mobile_palette(child)


func _palette_material(material_name: String) -> StandardMaterial3D:
	var colors: Dictionary[String, Color] = {
		"mat_ground": Color("102635"),
		"mat_path": Color("57706c"),
		"mat_bark": Color("43291f"),
		"mat_leaf": Color("14554c"),
		"mat_rock": Color("495461"),
		"mat_grass": Color("18705d"),
		"mat_gold": Color("ffb52f"),
		"mat_cyan": Color("35c7d2"),
		"mat_violet": Color("713095"),
		"mat_shadow": Color("100a22"),
		"mat_crystal": Color("71dfc6"),
	}
	if not colors.has(material_name):
		return null
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = colors[material_name]
	material.roughness = 0.72
	if material_name in ["mat_gold", "mat_cyan", "mat_violet", "mat_crystal"]:
		material.emission_enabled = true
		material.emission = colors[material_name]
		material.emission_energy_multiplier = 1.25 if material_name == "mat_gold" else 0.55
	return material


func _capture_visual_target_if_requested() -> void:
	if not OS.get_cmdline_user_args().has("--capture-visual"):
		return
	for frame_index: int in range(4):
		await get_tree().process_frame
	var capture_directory: String = "res://artifacts/screenshots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(capture_directory))
	var screenshot: Image = get_viewport().get_texture().get_image()
	var result: Error = screenshot.save_png(capture_directory + "/visual_lab_portrait.png")
	if result != OK:
		push_error("Unable to save visual lab screenshot: %s" % error_string(result))
		get_tree().quit(1)
		return
	print("Saved visual lab screenshot.")
	get_tree().quit(0)
