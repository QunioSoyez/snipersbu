extends RefCounted

const T = preload("res://tests/t.gd")
const RailMathScript = preload("res://scripts/player/rail_math.gd")


func test_advances_by_speed_times_delta() -> void:
	T.near(RailMathScript.advance(0.0, 6.0, 1.0, 300.0, true), 6.0, "0 + 6*1")


func test_wraps_at_end_when_looping() -> void:
	T.near(RailMathScript.advance(298.0, 6.0, 1.0, 300.0, true), 4.0, "298 + 6 wraps to 4")


func test_clamps_at_end_when_not_looping() -> void:
	T.near(RailMathScript.advance(298.0, 6.0, 1.0, 300.0, false), 300.0, "stops at the end")


func test_zero_length_path_stays_at_zero() -> void:
	T.near(RailMathScript.advance(0.0, 6.0, 1.0, 0.0, true), 0.0, "empty path")
