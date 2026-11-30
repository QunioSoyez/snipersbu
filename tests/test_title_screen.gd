extends RefCounted

const T = preload("res://tests/t.gd")
const TitleScene = preload("res://scenes/ui/title_screen.tscn")
const TitleScript = preload("res://scripts/ui/title_screen.gd")

const ZONE := "res://scenes/levels/zone1_forest.tscn"

var tree: SceneTree


func _title(played_before: bool) -> Node:
	TitleScript.intro_played = played_before
	var t: Node = TitleScene.instantiate()
	tree.root.add_child(t)
	return t


func _done(t: Node) -> void:
	t.free()
	TitleScript.intro_played = false


func test_orbit_position() -> void:
	var a: Vector3 = TitleScript.orbit_position(Vector3.ZERO, 10.0, 3.0, 0.0)
	T.ok(a.is_equal_approx(Vector3(10, 3, 0)), "angle 0 -> %s" % a)
	var b: Vector3 = TitleScript.orbit_position(Vector3.ZERO, 10.0, 3.0, PI / 2.0)
	T.ok(b.is_equal_approx(Vector3(0, 3, 10)), "angle PI/2 -> %s" % b)


func test_first_launch_plays_intro() -> void:
	var t := _title(false)
	T.ok(not t.intro_done, "intro running")
	_done(t)


func test_skip_intro_finishes_everything() -> void:
	var t := _title(false)
	var finished := [0]
	t.intro_finished.connect(func(): finished[0] += 1)
	t.skip_intro()
	T.ok(t.intro_done, "intro done")
	T.ok(TitleScript.intro_played, "remembered as played")
	T.near(t.get_node("%List").modulate.a, 1.0, "buttons fully shown")
	T.eq(finished[0], 1, "intro_finished once")
	t.skip_intro()
	T.eq(finished[0], 1, "skipping again does nothing")
	_done(t)


func test_any_key_skips_intro() -> void:
	var t := _title(false)
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	t._input(key)
	T.ok(t.intro_done, "key skipped the intro")
	_done(t)


func test_returning_to_title_skips_intro() -> void:
	var t := _title(true)
	T.ok(t.intro_done, "already finished")
	T.near(t.get_node("%List").modulate.a, 1.0, "buttons shown")
	_done(t)


func test_play_loads_zone1() -> void:
	TitleScript.intro_played = true
	var t: Node = TitleScene.instantiate()
	var calls: Array = []
	t.change_scene = func(path: String): calls.append(path)
	tree.root.add_child(t)
	t.get_node("%PlayButton").pressed.emit()
	T.eq(calls, [ZONE], "Play -> Zone 1")
	_done(t)


func test_esc_in_panel_goes_back() -> void:
	var t := _title(true)
	t.get_node("%SettingsButton").pressed.emit()
	T.ok(t.get_node("%SettingsPanel").visible, "settings shown")
	var ev := InputEventAction.new()
	ev.action = "pause"
	ev.pressed = true
	t._unhandled_input(ev)
	T.ok(not t.get_node("%SettingsPanel").visible, "panel closed")
	T.ok(t.get_node("%List").visible, "buttons back")
	_done(t)
