## Settings panel: mouse sensitivity, invert-Y, fullscreen. Changes apply and save at once
## (through the Settings autoload). Shared by the title screen and pause menu.
class_name SettingsPanel
extends Control

signal back_pressed

const SettingsDataScript = preload("res://scripts/core/settings_data.gd")

## The Settings node to edit. Left empty, uses the /root/Settings autoload.
## (Untyped: the autoload has no class_name.)
var settings = null

@onready var _slider: HSlider = %SensSlider
@onready var _value: Label = %SensValue
@onready var _invert: CheckBox = %InvertCheck
@onready var _fullscreen: CheckBox = %FullscreenCheck
@onready var _back: Button = %BackButton


func _ready() -> void:
	if settings == null:
		settings = get_node_or_null("/root/Settings")
	_slider.min_value = SettingsDataScript.SENS_MIN
	_slider.max_value = SettingsDataScript.SENS_MAX
	_slider.step = 0.05
	_slider.value_changed.connect(_on_sens_changed)
	_invert.toggled.connect(func(on: bool): _change("invert_y", on))
	_fullscreen.toggled.connect(func(on: bool): _change("fullscreen", on))
	_back.pressed.connect(func(): back_pressed.emit())
	visibility_changed.connect(_on_visibility_changed)
	refresh()


## Shows the current values (without re-saving them).
func refresh() -> void:
	if settings == null:
		return
	var sens := float(settings.get_value("sensitivity"))
	_slider.set_value_no_signal(sens)
	_value.text = sens_label(sens)
	_invert.set_pressed_no_signal(bool(settings.get_value("invert_y")))
	_fullscreen.set_pressed_no_signal(bool(settings.get_value("fullscreen")))


## Gives keyboard focus to the panel's default control.
func focus_default() -> void:
	_slider.grab_focus()


static func sens_label(v: float) -> String:
	return "%.2f×" % v


func _on_visibility_changed() -> void:
	if visible:
		refresh()


func _on_sens_changed(v: float) -> void:
	_change("sensitivity", v)
	_value.text = sens_label(float(settings.get_value("sensitivity")) if settings else v)


func _change(key: String, value: Variant) -> void:
	if settings:
		settings.set_value(key, value)
