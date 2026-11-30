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
