extends RefCounted

const T = preload("res://tests/t.gd")


func test_truth() -> void:
	T.ok(true, "smoke")
