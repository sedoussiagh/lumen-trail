extends SceneTree


func _init() -> void:
	var failures: Array[String] = []
	_check_project_name(failures)
	_check_json_file("res://data/gameplay_balance.json", failures)
	_check_json_file("res://localization/en.json", failures)
	_check_json_file("res://localization/fr.json", failures)

	if not failures.is_empty():
		for failure: String in failures:
			push_error(failure)
		quit(1)
		return

	print("Lumen Trail smoke test passed.")
	quit(0)


func _check_project_name(failures: Array[String]) -> void:
	var project_name: String = ProjectSettings.get_setting("application/config/name", "")
	if project_name != "Lumen Trail":
		failures.append("Unexpected project name: %s" % project_name)


func _check_json_file(path: String, failures: Array[String]) -> void:
	if not FileAccess.file_exists(path):
		failures.append("Missing required JSON file: %s" % path)
		return

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		failures.append("Unable to open JSON file: %s" % path)
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		failures.append("Expected a JSON object in: %s" % path)

