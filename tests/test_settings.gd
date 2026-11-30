extends RefCounted

const T = preload("res://tests/t.gd")
const SettingsData = preload("res://scripts/core/settings_data.gd")
const SettingsNode = preload("res://scripts/core/settings.gd")

const TMP := "user://test_settings.cfg"


func _cleanup() -> void:
	if FileAccess.file_exists(TMP):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP))


func _write_text(text: String) -> void:
	var f := FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func test_clamp_sensitivity() -> void:
	T.near(SettingsData.clamp_sensitivity(0.1), 0.25, "below min")
	T.near(SettingsData.clamp_sensitivity(5.0), 3.0, "above max")
	T.near(SettingsData.clamp_sensitivity(1.3), 1.3, "in range")


func test_missing_file_gives_defaults() -> void:
	T.eq(SettingsData.load_file("user://does_not_exist.cfg"), SettingsData.DEFAULTS, "defaults")


func test_save_load_round_trip() -> void:
	_cleanup()
	var values := {"sensitivity": 2.0, "invert_y": true, "fullscreen": true}
	T.eq(SettingsData.save_file(values, TMP), OK, "saved")
	T.eq(SettingsData.load_file(TMP), values, "loaded back")
	_cleanup()


func test_damaged_file_gives_defaults() -> void:
	_cleanup()
	T.allow_errors("ConfigFile")  # Godot may log the parse error; that's expected here
	_write_text("not a config [[[\n")
	T.eq(SettingsData.load_file(TMP), SettingsData.DEFAULTS, "damaged -> defaults")
	_cleanup()


func test_wrong_type_value_gives_default() -> void:
	_cleanup()
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "sensitivity", "abc")
	cfg.save(TMP)
	var loaded := SettingsData.load_file(TMP)
	T.near(loaded["sensitivity"], 1.0, "bad type -> default sensitivity")
	T.eq(loaded["invert_y"], false, "missing invert_y -> default")
	T.eq(loaded["fullscreen"], false, "missing fullscreen -> default")
	_cleanup()


func test_out_of_range_value_is_clamped_on_load() -> void:
	_cleanup()
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "sensitivity", 9.0)
	cfg.save(TMP)
	T.near(SettingsData.load_file(TMP)["sensitivity"], 3.0, "9.0 -> 3.0")
	_cleanup()


func test_settings_node_set_value_clamps_saves_and_signals() -> void:
	_cleanup()
	var s: Node = SettingsNode.new()
	s.save_path = TMP
	s.reload()
	var emitted := [0]
	s.changed.connect(func(_v): emitted[0] += 1)
	s.set_value("sensitivity", 0.1)
	T.near(s.get_value("sensitivity"), 0.25, "clamped")
	T.eq(emitted[0], 1, "changed emitted once")
	T.near(SettingsData.load_file(TMP)["sensitivity"], 0.25, "saved to disk")
	s.free()
	_cleanup()
