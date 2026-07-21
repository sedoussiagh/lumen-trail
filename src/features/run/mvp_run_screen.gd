extends "res://src/presentation/labs/gameplay_lab.gd"

signal run_completed(result: StringName, score: int)

const WorldGeneratorScript = preload("res://src/features/world_generation/world_generator.gd")
const MvpRunScript = preload("res://src/features/run/mvp_run_simulation.gd")

@onready var sector_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/SectorInfo/SectorLabel
@onready var environment_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/SectorInfo/EnvironmentLabel
@onready var shade_label: Label = $CanvasLayer/SafeArea/Layout/TopPanel/TopContent/SectorInfo/ShadeLabel
@onready var tutorial_panel: PanelContainer = $CanvasLayer/TutorialPanel
@onready var tutorial_step_label: Label = $CanvasLayer/TutorialPanel/TutorialContent/TutorialStep
@onready var tutorial_instruction_label: Label = $CanvasLayer/TutorialPanel/TutorialContent/TutorialInstruction
@onready var control_panel: PanelContainer = $CanvasLayer/SafeArea/Layout/ControlPanel
@onready var upgrade_panel: PanelContainer = $CanvasLayer/SafeArea/Layout/UpgradePanel
@onready var upgrade_title: Label = $CanvasLayer/SafeArea/Layout/UpgradePanel/UpgradeContent/UpgradeTitle
@onready var upgrade_buttons: Array[Button] = [
	$CanvasLayer/SafeArea/Layout/UpgradePanel/UpgradeContent/UpgradeButton1,
	$CanvasLayer/SafeArea/Layout/UpgradePanel/UpgradeContent/UpgradeButton2,
	$CanvasLayer/SafeArea/Layout/UpgradePanel/UpgradeContent/UpgradeButton3,
]

var upgrade_definitions: Dictionary[String, Dictionary] = {}
var environment_view: Node3D
var active_seed: int = 0
var content_registry: Variant
@export var use_tutorial_seed: bool = false
var applied_layout_id: String = ""
var tutorial_active: bool = false
var tutorial_step: int = 0
const TUTORIAL_SIGNALS: Array[StringName] = [&"guide", &"anchor", &"beacon"]


func _ready() -> void:
	super._ready()
	content_registry = get_node("/root/ContentRegistry")
	for upgrade: Dictionary in content_registry.get_run_upgrades():
		upgrade_definitions[str(upgrade.get("id", ""))] = upgrade
	for button_index: int in range(upgrade_buttons.size()):
		upgrade_buttons[button_index].pressed.connect(_choose_upgrade.bind(button_index))
		LumenThemeScript.make_accent_button(upgrade_buttons[button_index], Color("55c9d1") if button_index != 1 else Color("9a72d5"))
	upgrade_title.text = tr("run.upgrade.choose")
	_start_generated_run()
	if use_tutorial_seed:
		_begin_tutorial()


func _start_generated_run() -> void:
	var mvp_settings: Dictionary = content_registry.get_section("mvp_run")
	active_seed = _resolve_seed(mvp_settings)
	var generator: Variant = WorldGeneratorScript.new(content_registry.get_route_chunks())
	var route_plan: Dictionary = generator.generate(active_seed)
	if not bool(route_plan.get("accepted", false)):
		push_error("Unable to start generated run: %s" % route_plan.get("rejection_reason", "unknown"))
		return
	simulation = MvpRunScript.new(
		content_registry.get_section("gameplay_lab"),
		mvp_settings,
		route_plan,
		content_registry.get_route_chunks(),
		content_registry.get_environment_interactions(),
		content_registry.get_run_upgrades()
	)
	pending_signal_id = &""
	tick_accumulator = 0.0
	_refresh_sector_presentation()
	_update_views()
	_capture_mvp_if_requested.call_deferred()
	_profile_mvp_if_requested.call_deferred()


func _handle_events(events: Array[Dictionary]) -> void:
	super._handle_events(events)
	for event: Dictionary in events:
		var event_type: StringName = event.get("type", &"") as StringName
		if event_type == &"sector_completed":
			_refresh_sector_presentation()
		elif event_type == &"upgrade_offered":
			_show_upgrade_offer()
		elif event_type == &"run_completed":
			run_completed.emit(event.get("result", &"failure") as StringName, int(simulation.score))


func _restart_run() -> void:
	super._restart_run()
	_refresh_sector_presentation()
	control_panel.visible = true
	upgrade_panel.visible = false
	if use_tutorial_seed:
		_begin_tutorial()


func _select_signal(signal_id: StringName) -> void:
	if tutorial_active and signal_id != _tutorial_expected_signal():
		return
	super._select_signal(signal_id)


func _request_feedback(feedback_id: StringName, haptic_duration_ms: int) -> void:
	super._request_feedback(feedback_id, haptic_duration_ms)
	if not tutorial_active:
		return
	var expected_feedback: StringName = StringName("signal_%s_placed" % _tutorial_expected_signal())
	if feedback_id == expected_feedback:
		tutorial_step += 1
		if tutorial_step >= TUTORIAL_SIGNALS.size():
			_complete_tutorial()
		else:
			_update_tutorial_overlay()


func _refresh_sector_presentation() -> void:
	sector_label.text = tr("run.hud.sector").format({
		"current": simulation.sector_index + 1,
		"total": simulation.get_sector_count(),
	})
	var chunk: Dictionary = simulation.get_current_chunk()
	_apply_layout(str(chunk.get("layout_id", "open_fork")))
	var environment_id: String = str(chunk.get("environment_id", ""))
	var branch_id: StringName = _current_environment_branch()
	var branch_icon: String = "◀" if branch_id == &"left" else "▶"
	var display_name: String = _environment_display_name(environment_id)
	var environment: Dictionary = simulation.get_current_environment()
	var risk_score: int = int(environment.get("risk_score", 0))
	var risk_suffix: String = tr("run.hud.risk_score").format({"score": risk_score}) if risk_score > 0 else ""
	environment_label.text = "%s %s %s" % [branch_icon, display_name, risk_suffix] if not display_name.is_empty() else ""
	environment_label.visible = not environment_label.text.is_empty()
	if environment_view != null:
		environment_view.queue_free()
		environment_view = null
	var asset_name: String = ""
	if not environment.is_empty():
		asset_name = str(environment.get("asset", ""))
	elif environment_id == "threat.shadow_root":
		asset_name = "shadow_root.glb"
	if not asset_name.is_empty():
		var environment_position: Vector2 = route_graph.get_branch_target(branch_id)
		environment_view = WorldStyle.spawn_asset(world_root, asset_name, "SectorInteraction", Vector3(environment_position.x, 0.08, environment_position.y), Vector3.ONE * 0.78)
		if not reduced_motion:
			environment_view.scale = Vector3.ONE * 0.2
			var tween: Tween = create_tween()
			tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(environment_view, "scale", Vector3.ONE * 0.78, 0.32)
	var effect_id: String = str(environment.get("effect", ""))
	if environment_id == "threat.shadow_root":
		effect_id = "preblocked_branch"
	tactical_fx.set_environment_preview(branch_id, effect_id)


func _show_upgrade_offer() -> void:
	pending_signal_id = &""
	control_panel.visible = false
	upgrade_panel.visible = true
	for button_index: int in range(upgrade_buttons.size()):
		var button: Button = upgrade_buttons[button_index]
		if button_index >= simulation.offered_upgrade_ids.size():
			button.visible = false
			continue
		button.visible = true
		var upgrade_id: String = simulation.offered_upgrade_ids[button_index]
		var definition: Dictionary = upgrade_definitions.get(upgrade_id, {})
		button.text = "%s\n%s" % [tr(str(definition.get("name_key", upgrade_id))), tr(str(definition.get("description_key", "")))]


func _choose_upgrade(button_index: int) -> void:
	if button_index < 0 or button_index >= simulation.offered_upgrade_ids.size():
		return
	var upgrade_id: String = simulation.offered_upgrade_ids[button_index]
	if simulation.choose_upgrade(upgrade_id):
		upgrade_panel.visible = false
		control_panel.visible = true
		_refresh_sector_presentation()
		_update_views()


func _environment_display_name(environment_id: String) -> String:
	match environment_id:
		"environment.fragile_bridge":
			return "◇ " + tr("environment.fragile_bridge.name")
		"environment.wind_path":
			return "» " + tr("environment.wind_path.name")
		"environment.light_crystal":
			return "✦ " + tr("environment.light_crystal.name")
		"environment.hiding_grass":
			return "⌁ " + tr("environment.hiding_grass.name")
		"threat.shadow_root":
			return "✕ " + tr("threat.shadow_root.name")
		"threat.shade":
			return "▲ " + tr("threat.shade.name")
	return ""


func _current_environment_branch() -> StringName:
	return simulation.get_current_environment_branch()


func _update_views() -> void:
	super._update_views()
	if simulation == null or not simulation.has_method("get_sector_count"):
		return
	if simulation.shade_lock_telegraph_remaining > 0.0:
		shade_label.text = tr("run.hud.shade.telegraph").format({"branch": _shade_branch_name(simulation.shade_lock_branch)})
		shade_label.visible = true
	elif simulation.shade_lock_remaining > 0.0:
		shade_label.text = tr("run.hud.shade.active").format({"branch": _shade_branch_name(simulation.shade_lock_branch)})
		shade_label.visible = true
	else:
		shade_label.visible = false
	if tutorial_active:
		var expected_signal: StringName = _tutorial_expected_signal()
		guide_button.disabled = expected_signal != &"guide" or simulation.signal_cooldown_remaining > 0.0
		anchor_button.disabled = expected_signal != &"anchor" or simulation.signal_cooldown_remaining > 0.0
		beacon_button.disabled = expected_signal != &"beacon" or simulation.signal_cooldown_remaining > 0.0


func _apply_layout(layout_id: String) -> void:
	if layout_id == applied_layout_id:
		return
	applied_layout_id = layout_id
	route_graph.configure_layout(layout_id)
	LumenGameplayWorldBuilder.configure_route_layout(route_layout_root, layout_id)
	LumenGameplayWorldBuilder.configure_forest_composition(forest_composition_root, layout_id)
	world_input.set_layout(layout_id)
	tactical_fx.set_layout(layout_id)


func _shade_branch_name(branch_id: StringName) -> String:
	return tr("run.branch.left.short") if branch_id == &"left" else tr("run.branch.right.short")


func _resolve_seed(mvp_settings: Dictionary) -> int:
	if use_tutorial_seed:
		return int(mvp_settings.get("tutorial_seed", 481516))
	var epoch_seconds: int = int(Time.get_unix_time_from_system())
	var elapsed_milliseconds: int = Time.get_ticks_msec()
	var generated_seed: int = (epoch_seconds * 1103515245) ^ (elapsed_milliseconds * 12345)
	generated_seed = generated_seed & 0x7fffffff
	return generated_seed if generated_seed != 0 else 1


func _begin_tutorial() -> void:
	tutorial_active = true
	tutorial_step = 0
	tutorial_panel.visible = true
	_update_tutorial_overlay()


func _update_tutorial_overlay() -> void:
	tutorial_step_label.text = tr("tutorial.step").format({"current": tutorial_step + 1, "total": TUTORIAL_SIGNALS.size()})
	tutorial_instruction_label.text = tr(_tutorial_instruction_key())


func _complete_tutorial() -> void:
	tutorial_active = false
	tutorial_step_label.text = tr("tutorial.complete.title")
	tutorial_instruction_label.text = tr("tutorial.complete.body")
	await get_tree().create_timer(2.4).timeout
	if is_instance_valid(tutorial_panel):
		tutorial_panel.visible = false


func _tutorial_expected_signal() -> StringName:
	return TUTORIAL_SIGNALS[mini(tutorial_step, TUTORIAL_SIGNALS.size() - 1)]


func _tutorial_instruction_key() -> StringName:
	match _tutorial_expected_signal():
		&"guide":
			return &"tutorial.guide"
		&"anchor":
			return &"tutorial.anchor"
	return &"tutorial.beacon"


func _update_hint() -> void:
	if simulation == null or not simulation.has_method("get_sector_count"):
		super._update_hint()
		return
	if simulation.shade_active:
		hint_label.text = tr("run.hint.final_chase")
	elif pending_signal_id != &"":
		hint_label.text = tr("run.hint.tap_world")
	elif simulation.lastlight_charge >= float(simulation.settings.get("lastlight_required_charge", 1.0)):
		hint_label.text = tr("run.tutorial.lastlight_ready")
	else:
		match simulation.sector_index:
			0:
				hint_label.text = tr("run.tutorial.guide")
			1:
				hint_label.text = tr("run.tutorial.shared_rule")
			2:
				hint_label.text = tr("run.tutorial.anchor")
			3:
				hint_label.text = tr("run.tutorial.beacon")
			_:
				super._update_hint()


func _capture_mvp_if_requested() -> void:
	if not OS.get_cmdline_user_args().has("--capture-mvp"):
		return
	pending_signal_id = &"guide"
	simulation.sector_simulation.caravan_progress = 0.18
	simulation.sector_simulation.shadow_progress = 0.08
	simulation.sector_simulation.lastlight_charge = 0.72
	_update_views()
	for frame_index: int in range(10):
		await get_tree().process_frame
	var directory: String = "res://artifacts/screenshots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var screenshot: Image = get_viewport().get_texture().get_image()
	var result: Error = screenshot.save_png(directory + "/mvp_run_portrait.png")
	get_tree().quit(0 if result == OK else 1)


func _profile_mvp_if_requested() -> void:
	if not OS.get_cmdline_user_args().has("--profile-mvp"):
		return
	for frame_index: int in range(240):
		await get_tree().process_frame
	var report: Dictionary = {
		"renderer": ProjectSettings.get_setting("rendering/renderer/rendering_method", "unknown"),
		"viewport": "%dx%d" % [get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y],
		"fps_sample": Performance.get_monitor(Performance.TIME_FPS),
		"process_seconds": Performance.get_monitor(Performance.TIME_PROCESS),
		"physics_process_seconds": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS),
		"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"rendered_objects": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"static_memory_bytes": Performance.get_monitor(Performance.MEMORY_STATIC),
		"video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"physical_mobile_device": false,
	}
	var report_path: String = "res://reports/desktop_profile.json"
	var file: FileAccess = FileAccess.open(report_path, FileAccess.WRITE)
	if file == null:
		push_error("Unable to write desktop profile report.")
		get_tree().quit(1)
		return
	file.store_string(JSON.stringify(report, "  "))
	file.close()
	get_tree().quit(0)
