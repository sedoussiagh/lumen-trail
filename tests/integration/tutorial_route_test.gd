extends SceneTree

const TutorialScene: PackedScene = preload("res://src/features/run/mvp_run_screen.tscn")

var failures: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var run: Node = TutorialScene.instantiate()
	run.use_tutorial_seed = true
	get_root().add_child(run)
	await process_frame
	await process_frame
	_assert_true(run.tutorial_active, "Tutorial route should begin in the guided state")
	_assert_equal(run.tutorial_step, 0, "Tutorial should begin with Guide")
	run.call("_request_feedback", &"signal_guide_placed", 0)
	_assert_equal(run.tutorial_step, 1, "Guide placement should advance the tutorial")
	run.call("_request_feedback", &"signal_anchor_placed", 0)
	_assert_equal(run.tutorial_step, 2, "Anchor placement should advance the tutorial")
	run.call("_request_feedback", &"signal_beacon_placed", 0)
	_assert_true(not run.tutorial_active, "Beacon placement should complete the tutorial")
	await create_timer(2.6).timeout
	var audio_service: Node = get_root().get_node("AudioService")
	audio_service.call("stop_all_cues")
	run.queue_free()
	if failures.is_empty():
		print("Lumen Trail tutorial route tests passed.")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


func _assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _assert_equal(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [message, expected, actual])
