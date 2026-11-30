extends RefCounted

const T = preload("res://tests/t.gd")
const PauseMenuScene = preload("res://scenes/ui/pause_menu.tscn")
const RigScene = preload("res://scenes/player/toast_rig.tscn")

const TITLE := "res://scenes/ui/title_screen.tscn"

var tree: SceneTree


func _menu() -> CanvasLayer:
	var m: CanvasLayer = PauseMenuScene.instantiate()
	tree.root.add_child(m)
	return m


func _esc() -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = "pause"
	ev.pressed = true
	return ev


func _done(m: Node) -> void:
	tree.paused = false
	m.free()


func test_open_pauses_and_close_resumes() -> void:
	var m := _menu()
	m.open()
	T.ok(tree.paused, "paused after open")
	T.ok(m.is_open, "is_open after open")
	T.ok(m.get_node("%List").visible, "button list shown")
	m.close()
	T.ok(not tree.paused, "unpaused after close")
	T.ok(not m.is_open, "is_open false after close")
	_done(m)


func test_esc_toggles() -> void:
	var m := _menu()
	m._unhandled_input(_esc())
	T.ok(m.is_open and tree.paused, "Esc opens")
	m._unhandled_input(_esc())
	T.ok(not m.is_open and not tree.paused, "Esc again resumes")
	_done(m)


func test_esc_in_panel_goes_back_and_stays_paused() -> void:
	var m := _menu()
	m.open()
	m.get_node("%SettingsButton").pressed.emit()
	T.ok(m.get_node("%SettingsPanel").visible, "settings panel shown")
	T.ok(not m.get_node("%List").visible, "list hidden behind panel")
	m._unhandled_input(_esc())
	T.ok(m.get_node("%List").visible, "back to the list")
	T.ok(not m.get_node("%SettingsPanel").visible, "panel hidden")
	T.ok(m.is_open and tree.paused, "still paused")
	_done(m)


func test_panel_back_button_returns_to_list() -> void:
	var m := _menu()
	m.open()
	m.get_node("%HowToButton").pressed.emit()
	T.ok(m.get_node("%HowToPlayPanel").visible, "how to play shown")
	m.get_node("%HowToPlayPanel").back_pressed.emit()
	T.ok(m.get_node("%List").visible, "list back")
	T.ok(not m.get_node("%HowToPlayPanel").visible, "panel hidden")
	_done(m)


func test_focus_out_pauses_but_never_toggles() -> void:
	var m := _menu()
	m.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	T.ok(m.is_open and tree.paused, "focus lost while riding -> paused")
	m.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	T.ok(m.is_open and tree.paused, "focus lost again -> still paused")
	_done(m)


func test_restart_unpauses_before_changing_scene() -> void:
	var m := _menu()
	var calls: Array = []
	m.change_scene = func(path: String): calls.append([path, tree.paused])
	m.level_path = "res://scenes/levels/zone1_forest.tscn"
	m.open()
	m.restart()
	T.eq(calls, [["res://scenes/levels/zone1_forest.tscn", false]], "reload zone, unpaused first")
	_done(m)


func test_quit_to_title_unpauses_before_changing_scene() -> void:
	var m := _menu()
	var calls: Array = []
	m.change_scene = func(path: String): calls.append([path, tree.paused])
	m.open()
	m.quit_to_title()
	T.eq(calls, [[TITLE, false]], "title, unpaused first")
	_done(m)


func test_rig_unscopes_when_paused() -> void:
	var rig: Node3D = RigScene.instantiate()
	tree.root.add_child(rig)
	rig.is_scoped = true
	rig.camera.fov = 15.0
	rig.notification(Node.NOTIFICATION_PAUSED)
	T.ok(not rig.is_scoped, "scope released")
	T.near(rig.camera.fov, rig.base_fov, "zoomed all the way out")
	rig.free()


func test_disabled_menu_ignores_esc_and_focus_out() -> void:
	var m := _menu()
	m.enabled = false
	m._unhandled_input(_esc())
	m.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	m.open()
	T.ok(not m.is_open, "stays closed")
	T.ok(not tree.paused, "game not paused")
	_done(m)


func test_rig_drop_scope() -> void:
	var rig: Node3D = RigScene.instantiate()
	tree.root.add_child(rig)
	rig.is_scoped = true
	rig.camera.fov = 15.0
	rig.drop_scope()
	T.ok(not rig.is_scoped, "scope released")
	T.near(rig.camera.fov, rig.base_fov, "zoomed all the way out")
	rig.free()
