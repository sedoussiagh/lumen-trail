extends SceneTree

const AppScene: PackedScene = preload("res://src/app/app.tscn")
const ContentRegistryScript = preload("res://src/autoload/content_registry.gd")
const SaveServiceScript = preload("res://src/platform/save/save_service.gd")

var failures: Array[String] = []


func _init() -> void:
	create_timer(8.0, true).timeout.connect(_on_watchdog_timeout)
	_run_test.call_deferred()


func _run_test() -> void:
	print("Lifecycle test: instantiate app")
	var content_registry: Node = ContentRegistryScript.new()
	content_registry.name = "ContentRegistry"
	root.add_child(content_registry)
	var save_service: Node = SaveServiceScript.new()
	save_service.name = "SaveService"
	root.add_child(save_service)
	var app: Node = AppScene.instantiate()
	root.add_child(app)
	await process_frame
	print("Lifecycle test: start run")
	app.call("_start_run")
	_assert_true(app.get("active_run") != null, "Start should create an offline run")
	app.call("_pause_run")
	print("Lifecycle test: paused")
	_assert_true(paused, "Pause should suspend the SceneTree")
	_assert_true(bool(app.get_node("OverlayLayer/PauseOverlay").visible), "Pause overlay should be visible")
	app.call("_resume_run")
	print("Lifecycle test: resumed")
	_assert_true(not paused, "Resume should reactivate the SceneTree")
	app.call("_return_to_menu")
	print("Lifecycle test: menu")
	_assert_true(app.get("active_run") == null, "Return to menu should release the active run")
	_assert_true(bool(app.get_node("MenuLayer").visible), "Return to menu should show offline menu")
	app.queue_free()
	await process_frame
	if failures.is_empty():
		print("Lumen Trail app lifecycle tests passed.")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


func _on_watchdog_timeout() -> void:
	push_error("Lifecycle test watchdog timed out.")
	paused = false
	quit(1)


func _assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
