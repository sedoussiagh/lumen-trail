extends Node3D

signal feedback_requested(feedback_id: StringName)

const RunSimulationScript = preload("res://src/core/simulation/run_simulation.gd")
const RouteGraphScript = preload("res://src/core/route_graph/route_graph.gd")
const WorldStyle = preload("res://src/presentation/world/world_style.gd")

@onready var world_environment: WorldEnvironment = $WorldEnvironment
@onready var directional_light: DirectionalLight3D = $DirectionalLight3D
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var world_root: Node3D = $WorldRoot
@onready var signal_fx_root: Node3D = $SignalFxRoot
@onready var lanterns_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/Stats/Lanterns
@onready var time_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/Stats/Time
@onready var score_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/Stats/Score
@onready var hint_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/Hint
@onready var guide_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/SignalButtons/GuideButton
@onready var anchor_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/SignalButtons/AnchorButton
@onready var beacon_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/SignalButtons/BeaconButton
@onready var left_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/BranchButtons/LeftButton
@onready var cancel_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/BranchButtons/CancelButton
@onready var right_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/BranchButtons/RightButton
@onready var lastlight_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/LastlightButton
@onready var result_panel: PanelContainer = $CanvasLayer/SafeArea/Layout/ResultPanel
@onready var result_label: Label = $CanvasLayer/SafeArea/Layout/ResultPanel/ResultContent/ResultLabel
@onready var restart_button: Button = $CanvasLayer/SafeArea/Layout/ResultPanel/ResultContent/RestartButton

var simulation: Variant
var route_graph: Variant
var fixed_tick_seconds: float = 0.0
var tick_accumulator: float = 0.0
var tactical_time_scale: float = 1.0
var pending_signal_id: StringName = &""
var caravan_view: Node3D
var shadow_view: Node3D
var shade_view: Node3D
var advancing_shadow_view: MeshInstance3D
var signal_views: Dictionary[StringName, Node3D] = {}
var visual_time: float = 0.0
var reduced_motion: bool = false


func _ready() -> void:
	WorldStyle.configure_scene(get_viewport(), world_environment, directional_light, camera)
	var content_registry: Variant = get_node("/root/ContentRegistry")
	var settings: Dictionary = content_registry.get_section("gameplay_lab")
	var tactical_settings: Dictionary = content_registry.get_section("tactical_selection")
	fixed_tick_seconds = float(settings.get("fixed_tick_seconds", 0.0333333333))
	tactical_time_scale = float(tactical_settings.get("time_scale", 0.35))
	simulation = RunSimulationScript.new(settings)
	route_graph = RouteGraphScript.new()
	_build_world()
	_connect_controls()
	_localize_controls()
	_update_views()
	_prepare_capture_if_requested.call_deferred()


func _physics_process(delta: float) -> void:
	if simulation.status != &"running":
		return
	var simulation_scale: float = tactical_time_scale if pending_signal_id != &"" else 1.0
	tick_accumulator += delta * simulation_scale
	var ticks_processed: int = 0
	while tick_accumulator >= fixed_tick_seconds and ticks_processed < 8:
		var events: Array[Dictionary] = simulation.tick(fixed_tick_seconds)
		_handle_events(events)
		tick_accumulator -= fixed_tick_seconds
		ticks_processed += 1
	_update_views()


func _process(delta: float) -> void:
	if reduced_motion:
		if caravan_view != null:
			caravan_view.position.y = 0.12
		if shadow_view != null:
			shadow_view.rotation.y = 0.0
		return
	visual_time += delta
	if caravan_view != null:
		caravan_view.position.y = 0.12 + sin(visual_time * 3.0) * 0.06
	if shadow_view != null:
		shadow_view.rotation.y = sin(visual_time * 2.2) * 0.08


func _build_world() -> void:
	WorldStyle.spawn_asset(world_root, "route_junction.glb", "RouteJunction", Vector3.ZERO)
	WorldStyle.spawn_asset(world_root, "route_straight.glb", "RouteExit", Vector3(0.0, 0.0, -9.5))
	WorldStyle.spawn_asset(world_root, "route_straight.glb", "RouteEntry", Vector3(0.0, 0.0, 9.5))
	WorldStyle.spawn_asset(world_root, "sanctuary.glb", "Sanctuary", Vector3(0.0, 0.0, -6.7), Vector3.ONE * 0.78)
	caravan_view = WorldStyle.spawn_asset(world_root, "lantern_caravan.glb", "Caravan", Vector3.ZERO, Vector3.ONE * 0.78)
	shadow_view = WorldStyle.spawn_asset(world_root, "pursuing_shadow.glb", "PursuingShadow", Vector3.ZERO, Vector3.ONE * 0.78)
	shade_view = WorldStyle.spawn_asset(world_root, "shade.glb", "Shade", Vector3.ZERO, Vector3.ONE * 0.7)
	shade_view.visible = false
	signal_views[&"guide"] = WorldStyle.spawn_asset(signal_fx_root, "signal_guide.glb", "GuidePreview", Vector3.ZERO, Vector3.ONE * 0.82)
	signal_views[&"anchor"] = WorldStyle.spawn_asset(signal_fx_root, "signal_anchor.glb", "AnchorPreview", Vector3.ZERO, Vector3.ONE * 0.82)
	signal_views[&"beacon"] = WorldStyle.spawn_asset(signal_fx_root, "signal_beacon.glb", "BeaconPreview", Vector3.ZERO, Vector3.ONE * 0.82)
	for signal_view: Node3D in signal_views.values():
		signal_view.visible = false
	for position: Vector3 in [Vector3(-4.7, 0.0, -4.2), Vector3(4.7, 0.0, -3.7), Vector3(-4.5, 0.0, 3.8), Vector3(4.6, 0.0, 3.5)]:
		WorldStyle.spawn_asset(world_root, "tree.glb", "Tree", position, Vector3.ONE * 0.82)
	WorldStyle.spawn_asset(world_root, "rock.glb", "Rock", Vector3(-3.9, 0.0, -0.7), Vector3.ONE * 0.7)
	WorldStyle.spawn_asset(world_root, "grass_cluster.glb", "Grass", Vector3(3.6, 0.0, 2.4), Vector3.ONE * 1.2)
	_build_advancing_shadow_marker()


func _build_advancing_shadow_marker() -> void:
	advancing_shadow_view = MeshInstance3D.new()
	advancing_shadow_view.name = "AdvancingShadowBoundary"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(10.5, 0.28, 0.8)
	advancing_shadow_view.mesh = mesh
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color("2a103f")
	material.emission_enabled = true
	material.emission = Color("4d1767")
	material.emission_energy_multiplier = 0.35
	advancing_shadow_view.material_override = material
	world_root.add_child(advancing_shadow_view)


func _connect_controls() -> void:
	guide_button.pressed.connect(_select_directional_signal.bind(&"guide"))
	anchor_button.pressed.connect(_place_anchor)
	beacon_button.pressed.connect(_select_directional_signal.bind(&"beacon"))
	left_button.pressed.connect(_commit_directional_signal.bind(&"left"))
	right_button.pressed.connect(_commit_directional_signal.bind(&"right"))
	cancel_button.pressed.connect(_cancel_pending_signal)
	lastlight_button.pressed.connect(_activate_lastlight)
	restart_button.pressed.connect(_restart_run)


func _localize_controls() -> void:
	guide_button.text = tr("signal.guide.button")
	anchor_button.text = tr("signal.anchor.button")
	beacon_button.text = tr("signal.beacon.button")
	left_button.text = tr("run.branch.left")
	right_button.text = tr("run.branch.right")
	cancel_button.text = tr("run.action.cancel")
	lastlight_button.text = tr("lastlight.action.activate")
	restart_button.text = tr("run.action.restart")


func _select_directional_signal(signal_id: StringName) -> void:
	if simulation.signal_cooldown_remaining > 0.0:
		return
	pending_signal_id = signal_id
	_update_views()


func _place_anchor() -> void:
	pending_signal_id = &""
	if simulation.place_signal(&"anchor", &"left"):
		_request_feedback(&"signal_anchor_placed", 24)
	_update_views()


func _commit_directional_signal(branch_id: StringName) -> void:
	if pending_signal_id == &"":
		return
	if simulation.place_signal(pending_signal_id, branch_id):
		_request_feedback(StringName("signal_%s_placed" % pending_signal_id), 24)
		pending_signal_id = &""
	_update_views()


func _cancel_pending_signal() -> void:
	pending_signal_id = &""
	if simulation.active_signal_crossings == 0:
		simulation.cancel_signal()
	_update_views()


func _activate_lastlight() -> void:
	if simulation.activate_lastlight():
		_request_feedback(&"lastlight_activated", 60)
	_update_views()


func _restart_run() -> void:
	simulation.reset()
	pending_signal_id = &""
	tick_accumulator = 0.0
	_update_views()


func _handle_events(events: Array[Dictionary]) -> void:
	for event: Dictionary in events:
		var event_type: StringName = event.get("type", &"") as StringName
		if event_type == &"run_completed":
			pending_signal_id = &""
			_request_feedback(&"run_completed", 80)
		elif event_type == &"lantern_lost":
			_request_feedback(&"lantern_lost", 90)
		elif event_type == &"environment_triggered":
			_request_feedback(&"environment_triggered", 36)


func _request_feedback(feedback_id: StringName, haptic_duration_ms: int) -> void:
	feedback_requested.emit(feedback_id)
	var save_service: Node = get_node_or_null("/root/SaveService")
	if save_service == null:
		return
	if bool(save_service.call("get_setting", "haptics_enabled", true)):
		Input.vibrate_handheld(haptic_duration_ms)


func _update_views() -> void:
	var caravan_position: Vector2 = route_graph.sample_route(simulation.caravan_branch, simulation.caravan_progress)
	var shadow_position: Vector2 = route_graph.sample_route(simulation.shadow_branch, simulation.shadow_progress)
	var boundary_position: Vector2 = route_graph.sample_center(simulation.advancing_shadow_progress)
	caravan_view.position.x = caravan_position.x
	caravan_view.position.z = caravan_position.y
	shadow_view.position = Vector3(shadow_position.x, 0.08, shadow_position.y)
	advancing_shadow_view.position = Vector3(boundary_position.x, 0.1, boundary_position.y)
	shade_view.visible = simulation.shade_active
	shade_view.position = Vector3(boundary_position.x, 0.0, boundary_position.y + 0.9)
	var visible_signal: StringName = pending_signal_id if pending_signal_id != &"" else simulation.active_signal_id
	for signal_id: StringName in signal_views:
		var signal_view: Node3D = signal_views[signal_id]
		signal_view.visible = signal_id == visible_signal
		var branch_offset: float = -2.3 if simulation.active_signal_branch == &"left" else 2.3
		if pending_signal_id != &"":
			branch_offset = 0.0
		signal_view.position = Vector3(branch_offset, 0.08, 0.7)
	left_button.disabled = pending_signal_id == &""
	right_button.disabled = pending_signal_id == &""
	guide_button.button_pressed = pending_signal_id == &"guide"
	beacon_button.button_pressed = pending_signal_id == &"beacon"
	cancel_button.disabled = pending_signal_id == &"" and simulation.active_signal_crossings > 0
	var required_charge: float = float(simulation.settings.get("lastlight_required_charge", 1.0))
	lastlight_button.disabled = simulation.lastlight_charge < required_charge or simulation.lastlight_remaining > 0.0
	lastlight_button.text = tr("run.hud.lastlight").format({"percent": int(simulation.lastlight_charge / required_charge * 100.0)})
	lanterns_label.text = tr("run.hud.lanterns").format({"count": simulation.lanterns_remaining})
	time_label.text = tr("run.hud.time").format({"seconds": int(simulation.elapsed_seconds)})
	score_label.text = tr("run.hud.score").format({"score": simulation.score})
	_update_hint()
	result_panel.visible = simulation.status != &"running"
	result_label.text = tr("run.result.success") if simulation.status == &"success" else tr("run.result.failure")


func _update_hint() -> void:
	if simulation.shade_active:
		hint_label.text = tr("run.hint.final_chase")
	elif not simulation.caravan_crossed_junction:
		hint_label.text = tr("run.hint.select_guide")
	elif not simulation.shadow_crossed_junction:
		hint_label.text = tr("run.hint.redirect_shadow")
	else:
		hint_label.text = tr("run.hint.use_anchor")


func _prepare_capture_if_requested() -> void:
	if not OS.get_cmdline_user_args().has("--capture-gameplay"):
		return
	simulation.caravan_progress = 0.22
	simulation.shadow_progress = 0.12
	simulation.lastlight_charge = 0.68
	pending_signal_id = &"guide"
	_update_views()
	for frame_index: int in range(10):
		await get_tree().process_frame
	var directory: String = "res://artifacts/screenshots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var screenshot: Image = get_viewport().get_texture().get_image()
	var result: Error = screenshot.save_png(directory + "/gameplay_lab_portrait.png")
	get_tree().quit(0 if result == OK else 1)
