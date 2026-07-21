class_name LumenContentRegistry
extends Node

signal content_ready

const BALANCE_PATH: String = "res://data/gameplay_balance.json"
const LOCALE_PATHS: Dictionary[String, String] = {
	"en": "res://localization/en.json",
	"fr": "res://localization/fr.json",
}

var balance: Dictionary = {}
var is_ready: bool = false


func _ready() -> void:
	balance = _load_json_object(BALANCE_PATH)
	_register_translations()
	is_ready = true
	content_ready.emit()


func get_section(section_name: String) -> Dictionary:
	var value: Variant = balance.get(section_name, {})
	if value is Dictionary:
		return value as Dictionary
	push_error("Balance section is not an object: %s" % section_name)
	return {}


func set_locale(locale: String) -> void:
	if not LOCALE_PATHS.has(locale):
		push_warning("Unsupported locale requested: %s" % locale)
		return
	TranslationServer.set_locale(locale)


func _register_translations() -> void:
	for locale: String in LOCALE_PATHS:
		var messages: Dictionary = _load_json_object(LOCALE_PATHS[locale])
		var translation: Translation = Translation.new()
		translation.locale = locale
		for raw_key: Variant in messages.keys():
			var key: String = str(raw_key)
			var translated_value: String = str(messages[raw_key])
			translation.add_message(StringName(key), StringName(translated_value))
		TranslationServer.add_translation(translation)

	var system_locale: String = OS.get_locale_language()
	TranslationServer.set_locale(system_locale if LOCALE_PATHS.has(system_locale) else "en")


func _load_json_object(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Missing required content file: %s" % path)
		return {}

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Unable to open required content file: %s" % path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Expected a JSON object in required content file: %s" % path)
		return {}
	return parsed as Dictionary
