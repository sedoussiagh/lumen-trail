extends SceneTree

const SPLASH_SCENE: PackedScene = preload("res://src/app/splash_screen.tscn")

var failures: Array[String] = []


func _init() -> void:
	_run_test.call_deferred()


func _run_test() -> void:
	var splash: Control = SPLASH_SCENE.instantiate() as Control
	root.add_child(splash)
	await process_frame
	_assert_true(splash.get_node_or_null("Background") is TextureRect, "Splash must expose a background texture")
	_assert_true(splash.get_node_or_null("Content/Signature") is LumenSignature, "Splash must expose the shared Lumen signature")
	var title: Label = splash.get_node_or_null("Content/Title") as Label
	_assert_true(title != null and title.text == tr("game.title"), "Splash title must use the localized game title")
	splash.queue_free()
	await process_frame
	if failures.is_empty():
		print("Lumen Trail splash screen tests passed.")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


func _assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
