extends SceneTree

const WorldGeneratorScript = preload("res://src/features/world_generation/world_generator.gd")
const DEFAULT_SEED_COUNT: int = 1000
const TUTORIAL_SEED: int = 481516

var failures: Array[String] = []
var difficulty_by_chunk: Dictionary[String, int] = {}


func _init() -> void:
	var chunks: Array[Dictionary] = _load_chunks()
	var generator: Variant = WorldGeneratorScript.new(chunks)
	_test_catalog(generator)
	_test_named_seed_is_deterministic(generator)
	var seed_count: int = _read_seed_count()
	_test_seed_range(generator, seed_count)
	if failures.is_empty():
		_write_report_if_requested(seed_count, true, "")
		print("Lumen Trail generation tests passed for %d seeds." % seed_count)
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	_write_report_if_requested(seed_count, false, failures[0])
	quit(1)


func _test_catalog(generator: Variant) -> void:
	var error_reason: String = generator.validate_catalog()
	_assert_equal(error_reason, "", "Chunk catalog should be valid")


func _test_named_seed_is_deterministic(generator: Variant) -> void:
	var first: Dictionary = generator.generate(TUTORIAL_SEED)
	var second: Dictionary = generator.generate(TUTORIAL_SEED)
	_assert_equal(first, second, "Tutorial seed should reproduce the complete plan")


func _test_seed_range(generator: Variant, seed_count: int) -> void:
	for run_seed: int in range(seed_count):
		var plan: Dictionary = generator.generate(run_seed)
		if not bool(plan.get("accepted", false)):
			failures.append(_failure_report(plan))
			return
		var raw_ids: Variant = plan.get("chunk_ids", [])
		var ids: Array = raw_ids as Array
		if ids.size() != 12:
			failures.append("Seed %d returned %d chunks" % [run_seed, ids.size()])
			return
		var previous_difficulty: int = 0
		for plan_index: int in range(1, 10):
			var chunk_id: String = str(ids[plan_index])
			var current_difficulty: int = _difficulty_for_chunk(chunk_id)
			if current_difficulty < previous_difficulty:
				failures.append("Seed %d violates difficulty pacing at chunk %s" % [run_seed, chunk_id])
				return
			previous_difficulty = current_difficulty


func _load_chunks() -> Array[Dictionary]:
	var file: FileAccess = FileAccess.open("res://data/routes/chunks.json", FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	var root: Dictionary = parsed as Dictionary
	var raw_chunks: Variant = root.get("chunks", [])
	var result: Array[Dictionary] = []
	for raw_chunk: Variant in raw_chunks as Array:
		var chunk: Dictionary = (raw_chunk as Dictionary).duplicate(true)
		result.append(chunk)
		difficulty_by_chunk[str(chunk.get("id", ""))] = int(chunk.get("difficulty", 0))
	return result


func _read_seed_count() -> int:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--seed-count="):
			return maxi(1, int(argument.trim_prefix("--seed-count=")))
	return DEFAULT_SEED_COUNT


func _difficulty_for_chunk(chunk_id: String) -> int:
	return difficulty_by_chunk.get(chunk_id, -1)


func _failure_report(plan: Dictionary) -> String:
	return "Generation failed: seed=%s generator=%s content=%s balance=%s reason=%s" % [
		plan.get("seed", "unknown"),
		plan.get("generator_version", "unknown"),
		plan.get("content_version", "unknown"),
		plan.get("balance_version", "unknown"),
		plan.get("rejection_reason", "unknown"),
	]


func _write_report_if_requested(seed_count: int, passed: bool, failure: String) -> void:
	var report_path: String = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--report-path="):
			report_path = argument.trim_prefix("--report-path=")
	if report_path.is_empty():
		return
	var report: Dictionary = {
		"passed": passed,
		"seed_count": seed_count,
		"generator_version": "mvp.1",
		"content_version": "mvp.1",
		"balance_version": "mvp.1",
		"failure": failure,
	}
	var file: FileAccess = FileAccess.open(report_path, FileAccess.WRITE)
	if file == null:
		push_error("Unable to write generation report: %s" % report_path)
		return
	file.store_string(JSON.stringify(report, "  "))


func _assert_equal(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [message, expected, actual])
