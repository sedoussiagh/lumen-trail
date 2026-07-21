extends Node3D

const WorldStyle = preload("res://src/presentation/world/world_style.gd")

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
	WorldStyle.configure_scene(get_viewport(), world_environment, directional_light, camera)


func _build_visual_target() -> void:
	_spawn_asset("route_junction.glb", "RouteJunction", Vector3.ZERO, Vector3.ONE)
	_spawn_asset("route_straight.glb", "RouteExit", Vector3(0.0, 0.0, -9.5), Vector3.ONE)
	_spawn_asset("route_straight.glb", "RouteEntry", Vector3(0.0, 0.0, 9.5), Vector3.ONE)
	_spawn_asset("sanctuary.glb", "Sanctuary", Vector3(0.0, 0.0, -6.7), Vector3.ONE * 0.68)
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
	return WorldStyle.spawn_asset(world_root, file_name, node_name, world_position, world_scale)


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
