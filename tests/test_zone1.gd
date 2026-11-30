extends RefCounted

const T = preload("res://tests/t.gd")
const ZoneScene = preload("res://scenes/levels/zone1_forest.tscn")
const BestScript = preload("res://scripts/core/best_score.gd")

const TMP := "user://test_zone_scores.cfg"
const PERFECT := {"tier": "Perfect Toast", "points": 100}

var tree: SceneTree


func _cleanup() -> void:
	if FileAccess.file_exists(TMP):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP))


func _zone() -> Node3D:
	var z: Node3D = ZoneScene.instantiate()
	z.best_path = TMP
	tree.root.add_child(z)
	return z


func _done(z: Node) -> void:
	z.free()
	tree.paused = false
	_cleanup()


func _weapon(z: Node) -> Node:
	return z.get_node("Route/Rider/ToastRig/Weapon")


func _text(z: Node, name: String) -> String:
	return z.get_node("ResultsScreen").get_node("%" + name).text


func test_counts_creatures() -> void:
	_cleanup()
	var z := _zone()
	T.eq(z.creature_count, 12, "12 creatures")
	_done(z)


func test_rider_rides_one_lap_from_past_the_ribbon() -> void:
	_cleanup()
	var z := _zone()
	var rider: Node = z.get_node("Route/Rider")
	T.ok(not rider.loop_route, "one lap, no looping")
	T.near(rider.start_progress, 8.0, "starts 8 m in")
	_done(z)


func test_finish_shows_results_and_saves_new_best() -> void:
	_cleanup()
	var z := _zone()
	var w := _weapon(z)
	w.shot_fired.emit(Vector3.ZERO, true)
	w.shot_fired.emit(Vector3.ZERO, false)
	w.hit_scored.emit(PERFECT)
	z.finish()
	T.ok(z.get_node("ResultsScreen").visible, "results shown")
	T.eq(_text(z, "Total"), "100 PTS", "total")
	T.eq(_text(z, "Accuracy"), "50%", "1 hit / 2 shots")
	T.eq(_text(z, "Best"), "NEW BEST!", "first run is a new best")
	T.eq(BestScript.load_best(TMP, "zone1"), 100, "best saved")
	T.ok(not w.enabled, "weapon off")
	T.ok(not z.get_node("PauseMenu").enabled, "pause menu off")
	T.ok(not z.get_node("Route/Rider/ToastRig/Hud").visible, "HUD hidden")
	T.ok(z.get_node("FinishLine").is_broken, "ribbon snapped")
	_done(z)


func test_finish_twice_and_late_hits_change_nothing() -> void:
	_cleanup()
	var z := _zone()
	var w := _weapon(z)
	var snaps := [0]
	z.get_node("FinishLine").ribbon_broken.connect(func(): snaps[0] += 1)
	w.shot_fired.emit(Vector3.ZERO, true)
	w.hit_scored.emit(PERFECT)
	z.finish()
	w.hit_scored.emit(PERFECT)
	z.finish()
	T.eq(_text(z, "Total"), "100 PTS", "still 100")
	T.eq(snaps[0], 1, "ribbon snapped once")
	T.eq(BestScript.load_best(TMP, "zone1"), 100, "saved once, still 100")
	_done(z)


func test_worse_run_shows_old_best() -> void:
	_cleanup()
	BestScript.save_best(TMP, "zone1", 500)
	var z := _zone()
	var w := _weapon(z)
	w.shot_fired.emit(Vector3.ZERO, true)
	w.hit_scored.emit(PERFECT)
	z.finish()
	T.eq(_text(z, "Best"), "BEST: 500", "old best shown")
	T.eq(BestScript.load_best(TMP, "zone1"), 500, "file unchanged")
	_done(z)


func test_zero_shot_run() -> void:
	_cleanup()
	var z := _zone()
	z.finish()
	T.eq(_text(z, "Accuracy"), "0%", "no shots -> 0%")
	T.eq(_text(z, "Best"), "BEST: 0", "no new best")
	T.ok(not FileAccess.file_exists(TMP), "nothing saved")
	_done(z)


func test_rider_end_triggers_finish() -> void:
	_cleanup()
	var z := _zone()
	z.get_node("Route/Rider").reached_end.emit()
	T.ok(z.finished, "finished via the rider")
	T.ok(z.get_node("ResultsScreen").visible, "results shown")
	_done(z)
