## Pause menu (Esc during the ride). Freezes the whole game (get_tree().paused) while this
## layer keeps running (process mode Always). Resume / Restart / How to Play / Settings /
## Quit to Title. Esc backs out of a panel, or resumes from the button list.
## Also pauses when the window loses focus (alt-tab).
class_name PauseMenu
extends CanvasLayer

const TITLE_SCENE := "res://scenes/ui/title_screen.tscn"

var is_open := false
## Off = Esc and alt-tab do nothing (e.g. while the results screen is up)
var enabled := true
## Changes scene: (path: String) -> void. Defaults to SceneTree.change_scene_to_file;
## tests swap in a recorder.
var change_scene: Callable
## Scene RESTART reloads. Empty = the current scene.
var level_path := ""

@onready var _list: Control = %List
@onready var _resume: Button = %ResumeButton
@onready var _how_to: Control = %HowToPlayPanel
@onready var _settings: Control = %SettingsPanel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not change_scene.is_valid():
		change_scene = get_tree().change_scene_to_file
	_resume.pressed.connect(close)
	%RestartButton.pressed.connect(restart)
	%HowToButton.pressed.connect(_show_panel.bind(_how_to))
	%SettingsButton.pressed.connect(_show_panel.bind(_settings))
	%QuitButton.pressed.connect(quit_to_title)
	_how_to.back_pressed.connect(_show_list)
	_settings.back_pressed.connect(_show_list)
	visible = false


func open() -> void:
	if is_open or not enabled:
		return
	is_open = true
	get_tree().paused = true
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_list()


func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func restart() -> void:
	var path := level_path
	if path == "" and get_tree().current_scene:
		path = get_tree().current_scene.scene_file_path
	get_tree().paused = false
	change_scene.call(path)


func quit_to_title() -> void:
	get_tree().paused = false
	change_scene.call(TITLE_SCENE)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or not event.is_action_pressed("pause"):
		return
	get_viewport().set_input_as_handled()
	if _how_to.visible or _settings.visible:
		_show_list()
	elif is_open:
		close()
	else:
		open()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not is_open and is_node_ready():
		open()


func _show_list() -> void:
	_how_to.hide()
	_settings.hide()
	_list.show()
	_resume.grab_focus()


func _show_panel(panel: Control) -> void:
	_list.hide()
	panel.show()
	panel.focus_default()
