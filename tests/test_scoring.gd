extends RefCounted

const T = preload("res://tests/t.gd")
const ScoringScript = preload("res://scripts/combat/scoring.gd")


func test_dead_center_is_perfect_toast() -> void:
	T.eq(ScoringScript.score_hit(0.0, 1.0), {"tier": "Perfect Toast", "points": 100}, "offset 0")


func test_perfect_boundary_is_inclusive() -> void:
	T.eq(ScoringScript.score_hit(0.10, 1.0), {"tier": "Perfect Toast", "points": 100}, "offset 0.10")


func test_great() -> void:
	T.eq(ScoringScript.score_hit(0.25, 1.0), {"tier": "Great", "points": 50}, "offset 0.25")


func test_good() -> void:
	T.eq(ScoringScript.score_hit(0.6, 1.0), {"tier": "Good", "points": 25}, "offset 0.6")


func test_beyond_radius_is_edge() -> void:
	T.eq(ScoringScript.score_hit(1.5, 1.0), {"tier": "Edge", "points": 10}, "offset 1.5")


func test_offset_normalized_by_radius() -> void:
	T.eq(ScoringScript.score_hit(0.2, 2.0), {"tier": "Perfect Toast", "points": 100}, "0.2 of radius 2")


func test_zero_radius_does_not_divide_by_zero() -> void:
	T.eq(ScoringScript.score_hit(0.5, 0.0), {"tier": "Edge", "points": 10}, "radius 0")


# ray_offset: how close the aim line passes to the creature's center (meters).
# A ray always hits the sphere hitbox on its surface, so the hit point's distance
# to the center is always ~radius; the aim line's distance is what matters.

func test_ray_through_center_has_zero_offset() -> void:
	T.near(ScoringScript.ray_offset(Vector3(0, 0, -10), Vector3(0, 0, -9.4), Vector3.FORWARD), 0.0, "straight through")


func test_ray_passing_to_the_side() -> void:
	T.near(ScoringScript.ray_offset(Vector3(0, 0, -10), Vector3(0.3, 0, -9.5), Vector3.FORWARD), 0.3, "0.3 m to the side")


func test_ray_dir_does_not_need_to_be_normalized() -> void:
	T.near(ScoringScript.ray_offset(Vector3(5, 0, -5), Vector3(0, 0.2, 0), Vector3(1, 0, -1)), 0.2, "diagonal, unnormalized")


func test_zero_dir_falls_back_to_point_distance() -> void:
	T.near(ScoringScript.ray_offset(Vector3.ZERO, Vector3(3, 4, 0), Vector3.ZERO), 5.0, "no direction given")
