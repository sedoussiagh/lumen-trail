extends SceneTree

const GameplayScene: PackedScene = preload("res://src/presentation/labs/gameplay_lab.tscn")
const ContentRegistryScript = preload("res://src/autoload/content_registry.gd")
const SaveServiceScript = preload("res://src/platform/save/save_service.gd")

var failures: Array[String] = []


func _init() -> void:
	create_timer(8.0, true).timeout.connect(_on_watchdog_timeout)
	_run_test.call_deferred()


func _run_test() -> void:
	var content_registry: Node = ContentRegistryScript.new()
	content_registry.name = "ContentRegistry"
	root.add_child(content_registry)
	var save_service: Node = SaveServiceScript.new()
	save_service.name = "SaveService"
	root.add_child(save_service)
	var gameplay: Node = GameplayScene.instantiate()
	root.add_child(gameplay)
	await process_frame
	await process_frame
	gameplay.call("_select_signal", &"guide")
	var world_input: Variant = gameplay.get("world_input")
	var touch_position: Vector2 = world_input.get_branch_screen_position(&"right")
	var release: InputEventMouseButton = InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = touch_position
	world_input.call("_unhandled_input", release)
	var simulation: Variant = gameplay.get("simulation")
	_assert_equal(simulation.active_signal_id, &"guide", "World touch should place selected Guide")
	_assert_equal(simulation.active_signal_branch, &"right", "World touch should select the touched branch")
	_assert_equal(gameplay.get("pending_signal_id"), &"", "World touch should close tactical selection")
	simulation.signal_cooldown_remaining = 0.0
	gameplay.call("_select_signal", &"anchor")
	gameplay.call("_commit_world_target", &"center")
	_assert_equal(simulation.active_signal_id, &"anchor", "Anchor should confirm on its world zone")
	gameplay.queue_free()
	await process_frame
	if failures.is_empty():
		print("Lumen Trail touch interaction tests passed.")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


func _on_watchdog_timeout() -> void:
	push_error("Touch interaction test watchdog timed out.")
	quit(1)


func _assert_equal(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [message, expected, actual])
