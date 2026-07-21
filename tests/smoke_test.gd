extends SceneTree


func _init() -> void:
	var failures: Array[String] = []
	_check_project_name(failures)
	_check_json_file("res://data/gameplay_balance.json", failures)
	_check_json_file("res://data/routes/chunks.json", failures)
	_check_json_file("res://data/environment/interactions.json", failures)
	_check_json_file("res://data/upgrades/run_upgrades.json", failures)
	_check_json_file("res://data/telemetry.json", failures)
	_check_json_file("res://localization/en.json", failures)
	_check_json_file("res://localization/fr.json", failures)
	_check_localization_keys(failures)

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


func _check_localization_keys(failures: Array[String]) -> void:
	var english: Dictionary = _read_json_object("res://localization/en.json")
	var french: Dictionary = _read_json_object("res://localization/fr.json")
	var english_keys: Array = english.keys()
	var french_keys: Array = french.keys()
	english_keys.sort()
	french_keys.sort()
	if english_keys != french_keys:
		failures.append("English and French localization keys differ")


func _read_json_object(path: String) -> Dictionary:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return (parsed as Dictionary) if parsed is Dictionary else {}
