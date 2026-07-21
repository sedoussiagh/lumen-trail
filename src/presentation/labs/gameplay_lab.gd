extends Node3D

signal feedback_requested(feedback_id: StringName)

const RunSimulationScript = preload("res://src/core/simulation/run_simulation.gd")
const RouteGraphScript = preload("res://src/core/route_graph/route_graph.gd")
const WorldStyle = preload("res://src/presentation/world/world_style.gd")
const WorldBuilder = preload("res://src/presentation/world/gameplay_world_builder.gd")
const LumenThemeScript = preload("res://src/presentation/ui/lumen_theme.gd")
const WorldInputScript = preload("res://src/presentation/ui/world_input_controller.gd")
const TacticalFxScript = preload("res://src/presentation/effects/tactical_fx.gd")

@onready var world_environment: WorldEnvironment = $WorldEnvironment
@onready var directional_light: DirectionalLight3D = $DirectionalLight3D
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var world_root: Node3D = $WorldRoot
@onready var signal_fx_root: Node3D = $SignalFxRoot
@onready var safe_area: MarginContainer = $CanvasLayer/SafeArea
@onready var lanterns_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/Stats/Lanterns
@onready var time_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/Stats/Time
@onready var score_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/Stats/Score
@onready var hint_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/Hint
@onready var guide_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/SignalButtons/GuideButton
@onready var anchor_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/SignalButtons/AnchorButton
@onready var beacon_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/SignalButtons/BeaconButton
@onready var tap_prompt: Label = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/TapPrompt
@onready var branch_buttons: HBoxContainer = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/BranchButtons
@onready var left_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/BranchButtons/LeftButton
@onready var cancel_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/BranchButtons/CancelButton
@onready var right_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/BranchButtons/RightButton
@onready var lastlight_meter: ProgressBar = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/LastlightRow/LastlightMeter
@onready var lastlight_button: Button = $CanvasLayer/SafeArea/Layout/ControlPanel/Controls/LastlightRow/LastlightButton
@onready var result_panel: PanelContainer = $CanvasLayer/SafeArea/Layout/ResultPanel
@onready var result_label: Label = $CanvasLayer/SafeArea/Layout/ResultPanel/ResultContent/ResultLabel
@onready var result_detail_label: Label = $CanvasLayer/SafeArea/Layout/ResultPanel/ResultContent/ResultDetail
@onready var restart_button: Button = $CanvasLayer/SafeArea/Layout/ResultPanel/ResultContent/RestartButton

var simulation: Variant
var route_graph: Variant
var fixed_tick_seconds: float = 0.0
var tick_accumulator: float = 0.0
var tactical_time_scale: float = 1.0
var pending_signal_id: StringName = &""
var caravan_view: Node3D
var route_layout_root: Node3D
var forest_composition_root: Node3D
var shadow_view: Node3D
var shade_view: Node3D
var advancing_shadow_view: Node3D
var lantern_glows: Array[MeshInstance3D] = []
var signal_views: Dictionary[StringName, Node3D] = {}
var world_input: LumenWorldInputController
var tactical_fx: LumenTacticalFx
var visual_time: float = 0.0
var reduced_motion: bool = false
var last_loss_reason: StringName = &""
var caravan_base_scale: Vector3 = Vector3.ONE
var shadow_base_scale: Vector3 = Vector3.ONE
var shade_base_scale: Vector3 = Vector3.ONE


func _ready() -> void:
	WorldStyle.configure_scene(get_viewport(), world_environment, directional_light, camera)
	safe_area.theme = LumenThemeScript.create()
	LumenThemeScript.make_signal_button(guide_button, Color("55dce5"))
	LumenThemeScript.make_signal_button(anchor_button, Color("77aeea"))
	LumenThemeScript.make_signal_button(beacon_button, Color("a985ee"))
	LumenThemeScript.make_accent_button(lastlight_button, Color("ffbd4a"))
	var content_registry: Variant = get_node("/root/ContentRegistry")
	var settings: Dictionary = content_registry.get_section("gameplay_lab")
	var tactical_settings: Dictionary = content_registry.get_section("tactical_selection")
	fixed_tick_seconds = float(settings.get("fixed_tick_seconds", 0.0333333333))
	tactical_time_scale = float(tactical_settings.get("time_scale", 0.35))
	simulation = RunSimulationScript.new(settings)
	route_graph = RouteGraphScript.new()
	_build_world()
	_setup_interaction_and_fx()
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
	var chase_pressure: float = clampf(simulation.shadow_progress - simulation.caravan_progress + 0.34, 0.0, 1.0)
	if caravan_view != null:
		caravan_view.position.y = 0.12 + sin(visual_time * 3.6) * 0.06
		caravan_view.rotation.z = sin(visual_time * 3.6) * 0.026
		caravan_view.scale = caravan_base_scale * (1.0 + sin(visual_time * 7.2) * 0.018)
	if shadow_view != null:
		shadow_view.position.y = 0.1 + sin(visual_time * (2.5 + chase_pressure)) * (0.07 + chase_pressure * 0.05)
		shadow_view.rotation.y = sin(visual_time * 2.2) * (0.08 + chase_pressure * 0.08)
		shadow_view.scale = shadow_base_scale * (1.0 + sin(visual_time * 4.4) * 0.025 + chase_pressure * 0.07)
	if shade_view != null and shade_view.visible:
		shade_view.position.y = sin(visual_time * 1.8) * 0.12
		shade_view.scale = shade_base_scale * (1.0 + sin(visual_time * 2.5) * 0.045)
	for signal_id: StringName in signal_views:
		var signal_view: Node3D = signal_views[signal_id]
		if signal_view.visible:
			signal_view.position.y = 0.08 + sin(visual_time * 4.0) * 0.06
			signal_view.rotation.y += delta * 0.9


func _build_world() -> void:
	var views: Dictionary = WorldBuilder.build(world_root, signal_fx_root)
	caravan_view = views["caravan"] as Node3D
	caravan_base_scale = caravan_view.scale
	route_layout_root = views["route_layout_root"] as Node3D
	forest_composition_root = views["forest_composition_root"] as Node3D
	shadow_view = views["shadow"] as Node3D
	shadow_base_scale = shadow_view.scale
	shade_view = views["shade"] as Node3D
	shade_base_scale = shade_view.scale
	advancing_shadow_view = views["advancing_shadow"] as Node3D
	lantern_glows = views["lantern_glows"] as Array[MeshInstance3D]
	signal_views = views["signals"] as Dictionary[StringName, Node3D]


func _setup_interaction_and_fx() -> void:
	world_input = WorldInputScript.new()
	add_child(world_input)
	world_input.configure(camera)
	world_input.branch_selected.connect(_commit_world_target)
	world_input.selection_cancelled.connect(_cancel_pending_signal)
	tactical_fx = TacticalFxScript.new()
	signal_fx_root.add_child(tactical_fx)
	tactical_fx.set_reduced_motion(reduced_motion)


func _connect_controls() -> void:
	guide_button.pressed.connect(_select_signal.bind(&"guide"))
	anchor_button.pressed.connect(_select_signal.bind(&"anchor"))
	beacon_button.pressed.connect(_select_signal.bind(&"beacon"))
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
	tap_prompt.text = tr("run.hint.tap_world")


func _select_signal(signal_id: StringName) -> void:
	if simulation.signal_cooldown_remaining > 0.0:
		return
	pending_signal_id = &"" if pending_signal_id == signal_id else signal_id
	_update_views()


func _commit_world_target(target_id: StringName) -> void:
	if pending_signal_id == &"anchor":
		if simulation.place_signal(&"anchor", &"left"):
			_request_feedback(&"signal_anchor_placed", 24)
		pending_signal_id = &""
		_update_views()
		return
	_commit_directional_signal(target_id)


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
	last_loss_reason = &""
	pending_signal_id = &""
	tick_accumulator = 0.0
	_update_views()


func _handle_events(events: Array[Dictionary]) -> void:
	for event: Dictionary in events:
		var event_type: StringName = event.get("type", &"") as StringName
		if event_type == &"run_completed":
			pending_signal_id = &""
			var result: StringName = event.get("result", &"failure") as StringName
			last_loss_reason = event.get("reason", last_loss_reason) as StringName
			_request_feedback(&"run_success" if result == &"success" else &"run_failure", 80)
		elif event_type == &"lantern_lost":
			last_loss_reason = event.get("reason", &"") as StringName
			_request_feedback(&"lantern_lost", 90)
		elif event_type == &"shade_started":
			_request_feedback(&"shade_started", 42)
		elif event_type == &"shade_lock_activated":
			_request_feedback(&"shade_lock_activated", 34)
		elif event_type == &"environment_triggered":
			_request_feedback(&"environment_triggered", 36)


func _request_feedback(feedback_id: StringName, haptic_duration_ms: int) -> void:
	feedback_requested.emit(feedback_id)
	var audio_service: LumenAudioService = get_node_or_null("/root/AudioService") as LumenAudioService
	if audio_service != null:
		audio_service.play_cue(feedback_id)
	if tactical_fx != null:
		var feedback_position: Vector3 = caravan_view.position if feedback_id != &"environment_triggered" else Vector3(0.0, 0.0, 0.6)
		tactical_fx.pulse(feedback_id, feedback_position)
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
	_update_lantern_glows()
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
	world_input.set_selection(pending_signal_id != &"", pending_signal_id)
	tap_prompt.visible = pending_signal_id != &""
	if pending_signal_id != &"":
		tap_prompt.text = tr(_signal_prompt_key(pending_signal_id))
	var preview_branch: StringName = simulation.active_signal_branch if pending_signal_id == &"" else &""
	var beacon_radius: float = float(simulation.settings.get("beacon_radius_progress", 0.2))
	tactical_fx.set_preview(visible_signal, preview_branch, beacon_radius)
	tactical_fx.update_entity_previews(caravan_view.position, shadow_view.position, visible_signal)
	tactical_fx.update_threat_intent(shadow_view.position, simulation.shadow_branch if simulation.shadow_crossed_junction else simulation.caravan_branch)
	tactical_fx.set_shade_lock_preview(simulation.shade_lock_branch, simulation.shade_lock_telegraph_remaining > 0.0, simulation.shade_lock_remaining > 0.0)
	left_button.disabled = pending_signal_id == &""
	right_button.disabled = pending_signal_id == &""
	var directional_signal_selected: bool = pending_signal_id in [&"guide", &"beacon"]
	left_button.visible = directional_signal_selected
	right_button.visible = directional_signal_selected
	var signal_on_cooldown: bool = simulation.signal_cooldown_remaining > 0.0
	guide_button.disabled = signal_on_cooldown
	anchor_button.disabled = signal_on_cooldown
	beacon_button.disabled = signal_on_cooldown
	guide_button.button_pressed = pending_signal_id == &"guide"
	beacon_button.button_pressed = pending_signal_id == &"beacon"
	anchor_button.button_pressed = pending_signal_id == &"anchor"
	var active_signal_cancellable: bool = simulation.active_signal_id != &"" and simulation.active_signal_crossings == 0
	branch_buttons.visible = pending_signal_id != &"" or active_signal_cancellable
	cancel_button.disabled = not (pending_signal_id != &"" or active_signal_cancellable)
	var required_charge: float = float(simulation.settings.get("lastlight_required_charge", 1.0))
	lastlight_meter.max_value = required_charge
	lastlight_meter.value = simulation.lastlight_charge
	lastlight_button.disabled = simulation.lastlight_charge < required_charge or simulation.lastlight_remaining > 0.0
	lastlight_button.text = tr("run.hud.lastlight").format({"percent": int(simulation.lastlight_charge / required_charge * 100.0)})
	lanterns_label.text = tr("run.hud.lanterns").format({"count": simulation.lanterns_remaining})
	time_label.text = tr("run.hud.time").format({"seconds": int(simulation.elapsed_seconds)})
	score_label.text = tr("run.hud.score").format({"score": simulation.score})
	_update_hint()
	result_panel.visible = simulation.status != &"running"
	result_label.text = tr("run.result.success") if simulation.status == &"success" else tr("run.result.failure")
	if simulation.status == &"success":
		result_detail_label.text = tr("run.result.success.detail")
	else:
		result_detail_label.text = tr(_loss_reason_key())


func _update_lantern_glows() -> void:
	for index: int in range(lantern_glows.size()):
		var glow: MeshInstance3D = lantern_glows[index]
		if glow == null:
			continue
		glow.visible = index < simulation.lanterns_remaining
		if glow.visible and not reduced_motion:
			glow.position.y = 0.92 + (0.1 if index == 1 else 0.0) + sin(visual_time * 3.4 + float(index)) * 0.035


func _loss_reason_key() -> StringName:
	match last_loss_reason:
		&"pursuing_shadow":
			return &"run.result.failure.pursuing_shadow"
		&"advancing_shadow":
			return &"run.result.failure.advancing_shadow"
	return &"run.result.failure.unknown"


func _signal_prompt_key(signal_id: StringName) -> StringName:
	match signal_id:
		&"guide":
			return &"signal.guide.prompt"
		&"anchor":
			return &"signal.anchor.prompt"
		&"beacon":
			return &"signal.beacon.prompt"
	return &"run.hint.tap_world"


func _update_hint() -> void:
	if simulation.shade_active:
		hint_label.text = tr("run.hint.final_chase")
	elif pending_signal_id != &"":
		hint_label.text = tr("run.hint.tap_world")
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
