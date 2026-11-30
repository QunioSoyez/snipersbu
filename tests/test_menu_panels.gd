extends RefCounted

const T = preload("res://tests/t.gd")
const HowToPlayScene = preload("res://scenes/ui/how_to_play_panel.tscn")
const HowToPlayScript = preload("res://scripts/ui/how_to_play_panel.gd")
const SettingsPanelScene = preload("res://scenes/ui/settings_panel.tscn")
const SettingsPanelScript = preload("res://scripts/ui/settings_panel.gd")
const SettingsNode = preload("res://scripts/core/settings.gd")

const TMP := "user://test_panel_settings.cfg"

var tree: SceneTree


func _cleanup() -> void:
	if FileAccess.file_exists(TMP):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP))


func _settings() -> Node:
	_cleanup()
	var s: Node = SettingsNode.new()
	s.save_path = TMP
	s.reload()
	return s


func _settings_panel(s: Node) -> Control:
	var p: Control = SettingsPanelScene.instantiate()
	p.settings = s
	tree.root.add_child(p)
	return p


func test_tier_lines_come_from_scoring() -> void:
	T.eq(HowToPlayScript.tier_lines(),
			PackedStringArray(["PERFECT TOAST · 100", "GREAT · 50", "GOOD · 25", "EDGE · 10"]), "tier lines")


func test_sens_label_format() -> void:
	T.eq(SettingsPanelScript.sens_label(1.0), "1.00×", "1.0")
	T.eq(SettingsPanelScript.sens_label(0.25), "0.25×", "0.25")


func test_settings_panel_shows_current_values() -> void:
	var s := _settings()
	s.set_value("invert_y", true)
	var p := _settings_panel(s)
	T.near(p.get_node("%SensSlider").value, 1.0, "slider shows 1.0")
	T.eq(p.get_node("%SensValue").text, "1.00×", "label shows 1.00×")
	T.ok(p.get_node("%InvertCheck").button_pressed, "invert box checked")
	T.ok(not p.get_node("%FullscreenCheck").button_pressed, "fullscreen box unchecked")
	p.free()
	s.free()
	_cleanup()


func test_slider_changes_sensitivity() -> void:
	var s := _settings()
	var p := _settings_panel(s)
	p.get_node("%SensSlider").value = 2.0
	T.near(s.get_value("sensitivity"), 2.0, "setting updated")
	T.eq(p.get_node("%SensValue").text, "2.00×", "label updated")
	p.free()
	s.free()
	_cleanup()


func test_invert_checkbox_changes_setting() -> void:
	var s := _settings()
	var p := _settings_panel(s)
	p.get_node("%InvertCheck").button_pressed = true
	T.eq(s.get_value("invert_y"), true, "invert_y on")
	p.free()
	s.free()
	_cleanup()


func test_back_buttons_emit_back_pressed() -> void:
	var s := _settings()
	var sp := _settings_panel(s)
	var hp: Control = HowToPlayScene.instantiate()
	tree.root.add_child(hp)
	var counts := [0, 0]
	sp.back_pressed.connect(func(): counts[0] += 1)
	hp.back_pressed.connect(func(): counts[1] += 1)
	sp.get_node("%BackButton").pressed.emit()
	hp.get_node("%BackButton").pressed.emit()
	T.eq(counts, [1, 1], "each panel emits back_pressed once")
	sp.free()
	hp.free()
	s.free()
	_cleanup()
