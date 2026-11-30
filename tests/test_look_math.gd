extends RefCounted

const T = preload("res://tests/t.gd")
const LookMathScript = preload("res://scripts/player/look_math.gd")


func test_yaw_clamped_to_limit() -> void:
	T.eq(LookMathScript.clamp_look(150.0, 0.0, 100.0, -30.0, 45.0), Vector2(100, 0), "yaw 150 -> 100")


func test_negative_yaw_clamped() -> void:
	T.eq(LookMathScript.clamp_look(-130.0, 10.0, 100.0, -30.0, 45.0), Vector2(-100, 10), "yaw -130 -> -100")


func test_pitch_clamped_low() -> void:
	T.eq(LookMathScript.clamp_look(-20.0, -60.0, 100.0, -30.0, 45.0), Vector2(-20, -30), "pitch -60 -> -30")


func test_pitch_clamped_high() -> void:
	T.eq(LookMathScript.clamp_look(0.0, 90.0, 100.0, -30.0, 45.0), Vector2(0, 45), "pitch 90 -> 45")


func test_inside_limits_unchanged() -> void:
	T.eq(LookMathScript.clamp_look(42.0, 12.0, 100.0, -30.0, 45.0), Vector2(42, 12), "within limits")


# look_delta: mouse motion (pixels) -> (yaw change, pitch change) in degrees.
# Moving the mouse right/down turns right/looks down (negative); invert-Y flips pitch.

func test_look_delta_normal() -> void:
	T.eq(LookMathScript.look_delta(Vector2(10, 4), 0.5, false), Vector2(-5, -2), "normal")


func test_look_delta_invert_y_flips_pitch_only() -> void:
	T.eq(LookMathScript.look_delta(Vector2(10, 4), 0.5, true), Vector2(-5, 2), "inverted")


func test_look_delta_no_motion() -> void:
	T.eq(LookMathScript.look_delta(Vector2.ZERO, 1.0, true), Vector2.ZERO, "no motion")
