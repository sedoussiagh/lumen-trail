class_name LumenSaveService
extends Node

signal settings_changed(settings: Dictionary)

const SAVE_SCHEMA_VERSION: int = 1
const DEFAULT_SAVE_PATH: String = "user://lumen_trail_save.json"

var save_path: String = DEFAULT_SAVE_PATH
var best_score: int = 0
var settings: Dictionary = {
	"locale": "en",
	"haptics_enabled": true,
	"reduced_motion": false,
}


func _ready() -> void:
	load_save()


func load_save() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var file: FileAccess = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		push_warning("Unable to read save; defaults retained.")
		return
	var parser: JSON = JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		push_warning("Corrupt save; defaults retained.")
		return
	var parsed: Variant = parser.data
	if not parsed is Dictionary:
		push_warning("Corrupt save; defaults retained.")
		return
	var root: Dictionary = parsed as Dictionary
	if int(root.get("schema_version", 0)) > SAVE_SCHEMA_VERSION:
		push_warning("Newer save schema found; defaults retained without overwriting it.")
		return
	best_score = maxi(0, int(root.get("best_score", 0)))
	var loaded_settings: Variant = root.get("settings", {})
	if loaded_settings is Dictionary:
		_apply_safe_settings(loaded_settings as Dictionary)


func record_score(score: int) -> void:
	if score <= best_score:
		return
	best_score = score
	write_save()


func set_setting(key: String, value: Variant) -> void:
	if not settings.has(key):
		push_warning("Unknown setting ignored: %s" % key)
		return
	settings[key] = value
	settings_changed.emit(settings.duplicate(true))
	write_save()


func get_setting(key: String, fallback: Variant) -> Variant:
	return settings.get(key, fallback)


func write_save() -> bool:
	var payload: Dictionary = {
		"schema_version": SAVE_SCHEMA_VERSION,
		"best_score": best_score,
		"settings": settings.duplicate(true),
	}
	var absolute_save_path: String = ProjectSettings.globalize_path(save_path)
	var temporary_path: String = absolute_save_path + ".tmp"
	var backup_path: String = absolute_save_path + ".bak"
	var temporary_file: FileAccess = FileAccess.open(temporary_path, FileAccess.WRITE)
	if temporary_file == null:
		push_warning("Unable to create temporary save file.")
		return false
	temporary_file.store_string(JSON.stringify(payload, "  "))
	temporary_file.close()
	if not _is_valid_save_file(temporary_path):
		push_warning("Temporary save validation failed; active save retained.")
		return false
	if FileAccess.file_exists(absolute_save_path):
		DirAccess.copy_absolute(absolute_save_path, backup_path)
		var remove_error: Error = DirAccess.remove_absolute(absolute_save_path)
		if remove_error != OK:
			push_warning("Unable to prepare atomic save replacement: %s" % error_string(remove_error))
			return false
	var rename_error: Error = DirAccess.rename_absolute(temporary_path, absolute_save_path)
	if rename_error != OK:
		push_warning("Unable to activate new save: %s" % error_string(rename_error))
		if FileAccess.file_exists(backup_path):
			DirAccess.copy_absolute(backup_path, absolute_save_path)
		return false
	return true


func _apply_safe_settings(loaded: Dictionary) -> void:
	var locale: String = str(loaded.get("locale", settings["locale"]))
	settings["locale"] = locale if locale in ["en", "fr"] else "en"
	settings["haptics_enabled"] = bool(loaded.get("haptics_enabled", true))
	settings["reduced_motion"] = bool(loaded.get("reduced_motion", false))


func _is_valid_save_file(path: String) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed is Dictionary and int((parsed as Dictionary).get("schema_version", 0)) == SAVE_SCHEMA_VERSION
