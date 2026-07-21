extends SceneTree

const SaveServiceScript = preload("res://src/platform/save/save_service.gd")

var failures: Array[String] = []
var test_path: String = "user://lumen_trail_save_service_test.json"


func _init() -> void:
	_cleanup_test_files()
	_test_round_trip()
	_test_corrupt_save_keeps_defaults()
	_cleanup_test_files()
	if failures.is_empty():
		print("Lumen Trail save service tests passed.")
		quit(0)
		return
	for failure: String in failures:
		push_error(failure)
	quit(1)


func _test_round_trip() -> void:
	var writer: Variant = SaveServiceScript.new()
	writer.save_path = test_path
	writer.set_setting("locale", "fr")
	writer.set_setting("reduced_motion", true)
	writer.record_score(1234)
	writer.free()
	var reader: Variant = SaveServiceScript.new()
	reader.save_path = test_path
	reader.load_save()
	_assert_equal(reader.best_score, 1234, "Best score should survive save round trip")
	_assert_equal(reader.get_setting("locale", ""), "fr", "Locale should survive save round trip")
	_assert_equal(reader.get_setting("reduced_motion", false), true, "Reduced motion should survive save round trip")
	reader.free()


func _test_corrupt_save_keeps_defaults() -> void:
	var file: FileAccess = FileAccess.open(test_path, FileAccess.WRITE)
	file.store_string("not-json")
	file.close()
	var reader: Variant = SaveServiceScript.new()
	reader.save_path = test_path
	reader.load_save()
	_assert_equal(reader.best_score, 0, "Corrupt save should retain default score")
	_assert_equal(reader.get_setting("locale", ""), "en", "Corrupt save should retain default locale")
	reader.free()


func _cleanup_test_files() -> void:
	var absolute_path: String = ProjectSettings.globalize_path(test_path)
	for suffix: String in ["", ".tmp", ".bak"]:
		var candidate: String = absolute_path + suffix
		if FileAccess.file_exists(candidate):
			DirAccess.remove_absolute(candidate)


func _assert_equal(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [message, expected, actual])
