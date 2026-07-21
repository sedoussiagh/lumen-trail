extends Node

const RUN_SCENE: PackedScene = preload("res://src/features/run/mvp_run_screen.tscn")
const LumenThemeScript = preload("res://src/presentation/ui/lumen_theme.gd")

@onready var screen_root: Node = $ScreenRoot
@onready var menu_layer: CanvasLayer = $MenuLayer
@onready var menu_safe_area: MarginContainer = $MenuLayer/SafeArea
@onready var title_label: Label = $MenuLayer/SafeArea/MenuLayout/Title
@onready var subtitle_label: Label = $MenuLayer/SafeArea/MenuLayout/Subtitle
@onready var best_score_label: Label = $MenuLayer/SafeArea/MenuLayout/BestScore
@onready var start_button: Button = $MenuLayer/SafeArea/MenuLayout/StartButton
@onready var tutorial_button: Button = $MenuLayer/SafeArea/MenuLayout/TutorialButton
@onready var settings_button: Button = $MenuLayer/SafeArea/MenuLayout/SettingsButton
@onready var settings_panel: PanelContainer = $MenuLayer/SafeArea/MenuLayout/SettingsPanel
@onready var language_button: Button = $MenuLayer/SafeArea/MenuLayout/SettingsPanel/SettingsContent/LanguageButton
@onready var haptics_toggle: CheckButton = $MenuLayer/SafeArea/MenuLayout/SettingsPanel/SettingsContent/HapticsToggle
@onready var reduced_motion_toggle: CheckButton = $MenuLayer/SafeArea/MenuLayout/SettingsPanel/SettingsContent/ReducedMotionToggle
@onready var close_settings_button: Button = $MenuLayer/SafeArea/MenuLayout/SettingsPanel/SettingsContent/CloseSettingsButton
@onready var pause_button: Button = $OverlayLayer/PauseButton
@onready var pause_overlay: ColorRect = $OverlayLayer/PauseOverlay
@onready var pause_title: Label = $OverlayLayer/PauseOverlay/PauseContent/PauseTitle
@onready var resume_button: Button = $OverlayLayer/PauseOverlay/PauseContent/ResumeButton
@onready var menu_button: Button = $OverlayLayer/PauseOverlay/PauseContent/MenuButton

var active_run: Variant
var content_registry: Variant
var save_service: Variant


func _ready() -> void:
	content_registry = get_node("/root/ContentRegistry")
	save_service = get_node("/root/SaveService")
	menu_safe_area.theme = LumenThemeScript.create()
	LumenThemeScript.make_accent_button(start_button, Color("ffbd4a"))
	settings_panel.theme = menu_safe_area.theme
	pause_overlay.theme = menu_safe_area.theme
	start_button.pressed.connect(_start_run)
	tutorial_button.pressed.connect(_start_tutorial)
	settings_button.pressed.connect(_open_settings)
	language_button.pressed.connect(_cycle_language)
	haptics_toggle.toggled.connect(_set_haptics)
	reduced_motion_toggle.toggled.connect(_set_reduced_motion)
	close_settings_button.pressed.connect(_close_settings)
	pause_button.pressed.connect(_pause_run)
	resume_button.pressed.connect(_resume_run)
	menu_button.pressed.connect(_return_to_menu)
	var saved_locale: String = str(save_service.get_setting("locale", "en"))
	content_registry.set_locale(saved_locale)
	_sync_settings_controls()
	_localize_menu()
	_capture_menu_if_requested.call_deferred()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		if active_run != null and not get_tree().paused:
			_pause_run()


func _start_run() -> void:
	_start_run_with_mode(false)


func _start_tutorial() -> void:
	_start_run_with_mode(true)


func _start_run_with_mode(use_tutorial_seed: bool) -> void:
	if active_run != null:
		active_run.queue_free()
	active_run = RUN_SCENE.instantiate()
	active_run.use_tutorial_seed = use_tutorial_seed
	active_run.reduced_motion = bool(save_service.get_setting("reduced_motion", false))
	screen_root.add_child(active_run)
	active_run.run_completed.connect(_on_run_completed)
	menu_layer.visible = false
	pause_button.visible = true
	pause_overlay.visible = false
	_get_audio_service().play_cue(&"ui_start")


func _pause_run() -> void:
	if active_run == null:
		return
	_get_audio_service().play_cue(&"ui_pause")
	get_tree().paused = true
	pause_button.visible = false
	pause_overlay.visible = true


func _resume_run() -> void:
	get_tree().paused = false
	_get_audio_service().play_cue(&"ui_resume")
	pause_overlay.visible = false
	pause_button.visible = active_run != null


func _return_to_menu() -> void:
	get_tree().paused = false
	if active_run != null:
		active_run.queue_free()
		active_run = null
	pause_overlay.visible = false
	pause_button.visible = false
	menu_layer.visible = true
	_update_best_score()


func _open_settings() -> void:
	settings_panel.visible = true
	start_button.visible = false
	settings_button.visible = false


func _close_settings() -> void:
	settings_panel.visible = false
	start_button.visible = true
	settings_button.visible = true


func _cycle_language() -> void:
	var current_locale: String = str(save_service.get_setting("locale", "en"))
	var next_locale: String = "fr" if current_locale == "en" else "en"
	save_service.set_setting("locale", next_locale)
	content_registry.set_locale(next_locale)
	_localize_menu()


func _set_haptics(enabled: bool) -> void:
	save_service.set_setting("haptics_enabled", enabled)


func _set_reduced_motion(enabled: bool) -> void:
	save_service.set_setting("reduced_motion", enabled)


func _sync_settings_controls() -> void:
	haptics_toggle.set_pressed_no_signal(bool(save_service.get_setting("haptics_enabled", true)))
	reduced_motion_toggle.set_pressed_no_signal(bool(save_service.get_setting("reduced_motion", false)))


func _localize_menu() -> void:
	title_label.text = tr("game.title")
	subtitle_label.text = tr("menu.subtitle")
	start_button.text = tr("run.action.start")
	tutorial_button.text = tr("run.action.tutorial")
	settings_button.text = tr("menu.settings.open")
	language_button.text = tr("menu.settings.language").format({"locale": str(save_service.get_setting("locale", "en")).to_upper()})
	haptics_toggle.text = tr("accessibility.haptics.label")
	reduced_motion_toggle.text = tr("accessibility.reduced_motion.label")
	close_settings_button.text = tr("menu.settings.close")
	pause_button.text = tr("run.action.pause")
	pause_title.text = tr("run.state.paused")
	resume_button.text = tr("run.action.resume")
	menu_button.text = tr("run.action.menu")
	_update_best_score()


func _update_best_score() -> void:
	best_score_label.text = tr("menu.best_score").format({"score": save_service.best_score})


func _on_run_completed(_result: StringName, run_score: int) -> void:
	save_service.record_score(run_score)


func _get_audio_service() -> LumenAudioService:
	return get_node("/root/AudioService") as LumenAudioService


func _capture_menu_if_requested() -> void:
	if not OS.get_cmdline_user_args().has("--capture-menu"):
		return
	for frame_index: int in range(10):
		await get_tree().process_frame
	var directory: String = "res://artifacts/screenshots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var screenshot: Image = get_viewport().get_texture().get_image()
	var result: Error = screenshot.save_png(directory + "/menu_portrait.png")
	get_tree().quit(0 if result == OK else 1)
