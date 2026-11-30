extends RefCounted

const T = preload("res://tests/t.gd")
const ZoomMathScript = preload("res://scripts/player/zoom_math.gd")


# step_fov: moves FOV toward a target at a fixed rate (deg/s), never overshooting.

func test_zoom_in_moves_toward_target() -> void:
	T.near(ZoomMathScript.step_fov(75.0, 15.0, 40.0, 0.5), 55.0, "75 -> 15 at 40/s for 0.5 s")


func test_zoom_in_stops_at_limit() -> void:
	T.near(ZoomMathScript.step_fov(20.0, 15.0, 40.0, 0.5), 15.0, "no overshoot past full zoom")


func test_zoom_out_moves_toward_base() -> void:
	T.near(ZoomMathScript.step_fov(15.0, 75.0, 400.0, 0.1), 55.0, "15 -> 75 at 400/s for 0.1 s")


func test_zoom_out_stops_at_base() -> void:
	T.near(ZoomMathScript.step_fov(70.0, 75.0, 400.0, 0.1), 75.0, "no overshoot past base FOV")


func test_at_target_stays() -> void:
	T.near(ZoomMathScript.step_fov(15.0, 15.0, 40.0, 1.0), 15.0, "already at target")


# sens_mult: sensitivity multiplier so aim feels the same on screen at any zoom.

func test_sens_mult_is_one_at_base_fov() -> void:
	T.near(ZoomMathScript.sens_mult(75.0, 75.0), 1.0, "no zoom = full sensitivity")


func test_sens_mult_at_full_zoom() -> void:
	# tan(7.5 deg) / tan(37.5 deg)
	T.near(ZoomMathScript.sens_mult(15.0, 75.0), 0.1716, "FOV 15 vs 75", 0.001)


func test_sens_mult_drops_as_zoom_increases() -> void:
	T.ok(ZoomMathScript.sens_mult(40.0, 75.0) < ZoomMathScript.sens_mult(60.0, 75.0), "more zoom = lower sensitivity")
