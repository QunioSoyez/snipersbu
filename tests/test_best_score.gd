extends RefCounted

const T = preload("res://tests/t.gd")
const BestScript = preload("res://scripts/core/best_score.gd")

const TMP := "user://test_scores.cfg"


func _cleanup() -> void:
	if FileAccess.file_exists(TMP):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP))


func test_missing_file_is_zero() -> void:
	_cleanup()
	T.eq(BestScript.load_best(TMP, "zone1"), 0, "no best yet")


func test_save_then_load() -> void:
	_cleanup()
	T.eq(BestScript.save_best(TMP, "zone1", 1410), OK, "saved")
	T.eq(BestScript.load_best(TMP, "zone1"), 1410, "loaded")
	T.eq(BestScript.load_best(TMP, "zone2"), 0, "other zone untouched")
	_cleanup()


func test_damaged_file_is_zero() -> void:
	_cleanup()
	T.allow_errors("ConfigFile")
	var f := FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("not a config [[[\n")
	f.close()
	T.eq(BestScript.load_best(TMP, "zone1"), 0, "damaged -> 0")
	_cleanup()


func test_wrong_type_is_zero() -> void:
	_cleanup()
	var cfg := ConfigFile.new()
	cfg.set_value("zone1", "best", "abc")
	cfg.save(TMP)
	T.eq(BestScript.load_best(TMP, "zone1"), 0, "bad value -> 0")
	_cleanup()


func test_is_new_best() -> void:
	T.ok(not BestScript.is_new_best(1245, 1410), "lower")
	T.ok(BestScript.is_new_best(1500, 1410), "higher")
	T.ok(not BestScript.is_new_best(1410, 1410), "equal is not new")
	T.ok(not BestScript.is_new_best(0, 0), "zero run")
	T.ok(BestScript.is_new_best(10, 0), "first scoring run")
