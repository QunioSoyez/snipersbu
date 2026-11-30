extends RefCounted

const T = preload("res://tests/t.gd")
const ResultsScene = preload("res://scenes/ui/results_screen.tscn")
const ResultsScript = preload("res://scripts/ui/results_screen.gd")

const ZONE := "res://scenes/levels/zone1_forest.tscn"
const TITLE := "res://scenes/ui/title_screen.tscn"
const RUN := {"points": 1245, "shots": 12, "hits": 9, "creatures": 12, "accuracy": 75, "perfects": 3}

var tree: SceneTree


func _results(calls: Array = []) -> CanvasLayer:
	var r: CanvasLayer = ResultsScene.instantiate()
	r.change_scene = func(path: String): calls.append(path)
	tree.root.add_child(r)
	return r


func _text(r: Node, name: String) -> String:
	return r.get_node("%" + name).text


func test_format_points() -> void:
	T.eq(ResultsScript.format_points(1245), "1,245", "1245")
	T.eq(ResultsScript.format_points(0), "0", "0")
	T.eq(ResultsScript.format_points(999), "999", "999")
	T.eq(ResultsScript.format_points(1000000), "1,000,000", "a million")


func test_hidden_until_shown() -> void:
	var r := _results()
	T.ok(not r.visible, "hidden at start")
	r.free()


func test_show_results_fills_the_toast() -> void:
	var r := _results()
	r.show_results(RUN, 1410, false)
	T.ok(r.visible, "visible")
	T.eq(_text(r, "Total"), "1,245 PTS", "total")
	T.eq(_text(r, "Creatures"), "9 / 12", "creatures")
	T.eq(_text(r, "Accuracy"), "75%", "accuracy")
	T.eq(_text(r, "Perfects"), "3", "perfects")
	T.eq(_text(r, "Best"), "BEST: 1,410", "best line")
	r.free()


func test_new_best_line() -> void:
	var r := _results()
	r.show_results(RUN, 1245, true)
	T.eq(_text(r, "Best"), "NEW BEST!", "new best")
	r.free()


func test_skip_anim_shows_everything() -> void:
	var r := _results()
	r.show_results(RUN, 1410, false)
	T.ok(not r.anim_done, "animating")
	r.skip_anim()
	T.ok(r.anim_done, "done")
	T.near(r.get_node("%Buttons").modulate.a, 1.0, "buttons shown")
	r.free()


func test_key_skips_anim() -> void:
	var r := _results()
	r.show_results(RUN, 1410, false)
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	r._input(key)
	T.ok(r.anim_done, "key skipped")
	r.free()


func test_buttons_change_scene() -> void:
	var calls: Array = []
	var r := _results(calls)
	r.show_results(RUN, 1410, false)
	r.skip_anim()
	r.get_node("%PlayAgainButton").pressed.emit()
	r.get_node("%TitleButton").pressed.emit()
	T.eq(calls, [ZONE, TITLE], "play again, then title")
	r.free()
