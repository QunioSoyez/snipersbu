extends RefCounted

const T = preload("res://tests/t.gd")
const TracerMathScript = preload("res://scripts/player/tracer_math.gd")


# shot_end: where the visible shot ends — the hit point, or max range on a miss.

func test_shot_end_uses_hit_position() -> void:
	var hit := {"position": Vector3(4, 1, -20)}
	T.eq(TracerMathScript.shot_end(hit, Vector3.ZERO, Vector3.FORWARD, 400.0), Vector3(4, 1, -20), "hit point")


func test_shot_end_on_miss_is_max_range() -> void:
	T.eq(TracerMathScript.shot_end({}, Vector3(0, 2, 0), Vector3.FORWARD, 400.0), Vector3(0, 2, -400), "from + dir * range")


# place: transform for a unit box stretched from start to end.

func test_place_centers_between_points() -> void:
	var xf := TracerMathScript.place(Vector3(0, 0, 0), Vector3(0, 0, -10), 0.05)
	T.ok(xf.origin.is_equal_approx(Vector3(0, 0, -5)), "midpoint, got %s" % xf.origin)


func test_place_length_and_direction() -> void:
	var start := Vector3(1, 2, 3)
	var end := Vector3(4, 6, 3)  # 5 m away
	var xf := TracerMathScript.place(start, end, 0.05)
	T.near(xf.basis.z.length(), 5.0, "long axis = distance")
	T.ok(xf.basis.z.normalized().is_equal_approx((end - start).normalized()), "long axis points at end")


func test_place_thickness() -> void:
	var xf := TracerMathScript.place(Vector3.ZERO, Vector3(0, 0, -10), 0.05)
	T.near(xf.basis.x.length(), 0.05, "width")
	T.near(xf.basis.y.length(), 0.05, "height")


func test_place_straight_up_does_not_break() -> void:
	var xf := TracerMathScript.place(Vector3.ZERO, Vector3(0, 10, 0), 0.05)
	T.near(xf.basis.z.length(), 10.0, "vertical shot length")
	T.ok(xf.basis.determinant() > 0.0, "valid, non-flat basis")


func test_place_zero_length_does_not_break() -> void:
	var xf := TracerMathScript.place(Vector3(1, 1, 1), Vector3(1, 1, 1), 0.05)
	T.ok(xf.origin.is_equal_approx(Vector3(1, 1, 1)), "stays at the point")
	T.ok(not is_nan(xf.basis.z.x), "no NaN")
