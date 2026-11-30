## Title screen: the bread-slice logo pops up out of the title text like toast from a
## toaster, then PLAY / HOW TO PLAY / SETTINGS / QUIT fade in, over a small forest
## diorama with a slowly orbiting camera. Any click or key skips the intro.
## The intro plays on game launch only (returning from the pause menu skips it).
class_name TitleScreen
extends Node

signal intro_finished

const ZONE_SCENE := "res://scenes/levels/zone1_forest.tscn"

## Intro timing (seconds): ≈1.5 s total
const SHIMMY_TIME := 0.3
const POP_TIME := 1.0
const FADE_TIME := 0.3
## Logo y inside its clip: hidden below the slot line -> resting spot above the text
const LOGO_START_Y := 450.0
const LOGO_FINAL_Y := 100.0

## Diorama camera orbit
const ORBIT_CENTER := Vector3(0, 0, 0)
const ORBIT_RADIUS := 12.0
const ORBIT_HEIGHT := 3.5
const ORBIT_SPEED := 0.06  # radians per second
const LOOK_AT := Vector3(0, 1.5, 0)

## True once the intro has been seen this run (so Quit to Title doesn't replay it).
static var intro_played := false

var intro_done := false
## Changes scene: (path: String) -> void. Defaults to SceneTree.change_scene_to_file;
## tests swap in a recorder.
var change_scene: Callable

var _intro_tween: Tween
var _angle := 0.0

@onready var _camera: Camera3D = %Camera
@onready var _header: Control = %Header
@onready var _logo: TextureRect = %Logo
@onready var _title: Label = %TitleText
@onready var _subtitle: Label = %Subtitle
@onready var _list: Control = %List
@onready var _play: Button = %PlayButton
@onready var _how_to: Control = %HowToPlayPanel
@onready var _settings: Control = %SettingsPanel


func _ready() -> void:
	if not change_scene.is_valid():
		change_scene = get_tree().change_scene_to_file
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_play.pressed.connect(func(): change_scene.call(ZONE_SCENE))
	%HowToButton.pressed.connect(_show_panel.bind(_how_to))
	%SettingsButton.pressed.connect(_show_panel.bind(_settings))
	%QuitButton.pressed.connect(func(): get_tree().quit())
	_how_to.back_pressed.connect(_show_list)
	_settings.back_pressed.connect(_show_list)
	_place_camera()
	if intro_played:
		skip_intro()
	else:
		_play_intro()


func _process(delta: float) -> void:
	_angle += ORBIT_SPEED * delta
	_place_camera()


## Jumps to the finished title (logo in place, buttons shown, PLAY focused).
func skip_intro() -> void:
	if intro_done:
		return
	if _intro_tween:
		_intro_tween.kill()
	_logo.position.y = LOGO_FINAL_Y
	_logo.scale = Vector2.ONE
	_logo.rotation_degrees = 0.0
	_title.rotation_degrees = 0.0
	_subtitle.modulate.a = 1.0
	_list.modulate.a = 1.0
	_finish_intro()


static func orbit_position(center: Vector3, radius: float, height: float, angle: float) -> Vector3:
	return center + Vector3(cos(angle) * radius, height, sin(angle) * radius)


func _input(event: InputEvent) -> void:
	# Any click or key during the intro skips it (and isn't passed on to the buttons).
	if intro_done:
		return
	if (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		skip_intro()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and (_how_to.visible or _settings.visible):
		_show_list()
		get_viewport().set_input_as_handled()


func _play_intro() -> void:
	_logo.position.y = LOGO_START_Y
	_subtitle.modulate.a = 0.0
	_list.modulate.a = 0.0
	_intro_tween = create_tween()
	# 1. Toasting: the title (toaster) shimmies.
	_intro_tween.tween_property(_title, "rotation_degrees", -2.0, SHIMMY_TIME / 3.0)
	_intro_tween.tween_property(_title, "rotation_degrees", 2.0, SHIMMY_TIME / 3.0)
	_intro_tween.tween_property(_title, "rotation_degrees", 0.0, SHIMMY_TIME / 3.0)
	# 2. Pop: the slice shoots up past its spot and settles (back easing = overshoot),
	#    stretched tall on the way up, squashing back to normal, with a small wobble.
	_intro_tween.tween_property(_logo, "position:y", LOGO_FINAL_Y, POP_TIME) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_intro_tween.parallel().tween_property(_logo, "scale", Vector2(0.85, 1.15), POP_TIME * 0.25)
	_intro_tween.parallel().tween_property(_logo, "rotation_degrees", 6.0, POP_TIME * 0.3)
	_intro_tween.tween_property(_logo, "scale", Vector2.ONE, POP_TIME * 0.2) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_intro_tween.parallel().tween_property(_logo, "rotation_degrees", 0.0, POP_TIME * 0.2) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	# 3. Subtitle and buttons fade in.
	_intro_tween.tween_property(_subtitle, "modulate:a", 1.0, FADE_TIME)
	_intro_tween.parallel().tween_property(_list, "modulate:a", 1.0, FADE_TIME)
	_intro_tween.tween_callback(_finish_intro)


func _finish_intro() -> void:
	if intro_done:
		return
	intro_done = true
	intro_played = true
	_play.grab_focus()
	intro_finished.emit()


func _place_camera() -> void:
	_camera.position = orbit_position(ORBIT_CENTER, ORBIT_RADIUS, ORBIT_HEIGHT, _angle)
	_camera.look_at(LOOK_AT)


func _show_list() -> void:
	_how_to.hide()
	_settings.hide()
	_header.show()
	_list.show()
	_play.grab_focus()


func _show_panel(panel: Control) -> void:
	_header.hide()
	_list.hide()
	panel.show()
	panel.focus_default()
