extends Control

const APP_SCENE_PATH: String = "res://src/app/app.tscn"

@onready var title_label: Label = $Content/Title
@onready var tagline_label: Label = $Content/Tagline
@onready var loading_label: Label = $Content/Loading

var is_transitioning: bool = false


func _ready() -> void:
	title_label.text = tr("game.title")
	tagline_label.text = tr("splash.tagline")
	loading_label.text = tr("splash.loading")
	modulate.a = 0.0
	var intro: Tween = create_tween()
	intro.tween_property(self, "modulate:a", 1.0, 0.35)
	if OS.get_cmdline_user_args().has("--capture-splash"):
		await _capture_splash()
		return
	await get_tree().create_timer(_display_seconds()).timeout
	_transition_to_menu()


func _display_seconds() -> float:
	return 0.08 if OS.get_cmdline_user_args().has("--capture-menu") else 2.1


func _transition_to_menu() -> void:
	if is_transitioning:
		return
	is_transitioning = true
	var outro: Tween = create_tween()
	outro.tween_property(self, "modulate:a", 0.0, 0.22)
	await outro.finished
	get_tree().change_scene_to_file(APP_SCENE_PATH)


func _capture_splash() -> void:
	for frame_index: int in range(12):
		await get_tree().process_frame
	var directory: String = "res://artifacts/screenshots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var screenshot: Image = get_viewport().get_texture().get_image()
	var result: Error = screenshot.save_png(directory + "/splash_portrait.png")
	get_tree().quit(0 if result == OK else 1)
