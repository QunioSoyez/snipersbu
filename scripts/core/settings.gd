## Autoload "Settings": the live player settings. Loads user://settings.cfg on start,
## saves on every change, applies fullscreen, emits `changed`.
## Other scripts reach it with get_node_or_null("/root/Settings") (not the global name),
## so they still work in headless tests where it may be missing.
extends Node

signal changed(values: Dictionary)

const SettingsDataScript = preload("res://scripts/core/settings_data.gd")

var save_path := "user://settings.cfg"
var values: Dictionary = SettingsDataScript.DEFAULTS.duplicate()


func _ready() -> void:
	reload()


## Loads from save_path (defaults if missing/damaged) and applies.
func reload() -> void:
	values = SettingsDataScript.load_file(save_path)
	_apply()


func get_value(key: String) -> Variant:
	return values.get(key, SettingsDataScript.DEFAULTS.get(key))


## Changes one setting: clamps it, saves the file, applies it, emits `changed`.
func set_value(key: String, value: Variant) -> void:
	if not SettingsDataScript.DEFAULTS.has(key):
		push_warning("Unknown setting: %s" % key)
		return
	if key == "sensitivity":
		value = SettingsDataScript.clamp_sensitivity(float(value))
	values[key] = value
	SettingsDataScript.save_file(values, save_path)
	_apply()
	changed.emit(values)


func _apply() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.window_get_mode()
	var is_full := mode in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	if bool(values.get("fullscreen", false)) and not is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not bool(values.get("fullscreen", false)) and is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
