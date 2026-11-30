extends RefCounted

const T = preload("res://tests/t.gd")
const CreatureScene = preload("res://scenes/creatures/creature_base.tscn")
const BlobData = preload("res://assets/creatures/blob_placeholder.tres")

var tree: SceneTree


func _spawn() -> Node3D:
	var c: Node3D = CreatureScene.instantiate()
	c.data = BlobData
	tree.root.add_child(c)
	c.global_position = Vector3(3, 1, -10)
	return c


func test_hitbox_matches_data_radius() -> void:
	var big: Resource = BlobData.duplicate()
	big.radius = 1.1  # differs from the scene's default 0.6
	var c: Node3D = CreatureScene.instantiate()
	c.data = big
	tree.root.add_child(c)
	var shape: SphereShape3D = c.get_node("CollisionShape3D").shape
	T.near(shape.radius, 1.1, "hitbox radius")
	c.free()


func test_center_hit_is_perfect_toast_and_dies_once() -> void:
	var c := _spawn()
	var deaths := [0]
	c.died.connect(func(_who, _result): deaths[0] += 1)
	var center: Vector3 = c.get_node("Center").global_position
	T.eq(c.take_hit(center), {"tier": "Perfect Toast", "points": 100}, "center hit")
	T.eq(deaths[0], 1, "died signal after first hit")
	T.eq(c.take_hit(center), {}, "second hit on a dead creature")
	T.eq(deaths[0], 1, "died signal still once")
	c.free()


func test_hit_at_radius_is_edge() -> void:
	var c := _spawn()
	var center: Vector3 = c.get_node("Center").global_position
	var r: Dictionary = c.take_hit(center + Vector3(BlobData.radius, 0, 0))
	T.eq(r, {"tier": "Edge", "points": 10}, "hit at the hitbox edge")
	c.free()


# Real raycasts hit the front of the sphere hitbox, not the center.

func test_front_surface_hit_aimed_at_center_is_perfect_toast() -> void:
	var c := _spawn()
	var center: Vector3 = c.get_node("Center").global_position
	var surface := center + Vector3(0, 0, BlobData.radius)  # front of the sphere, shooter looking -Z
	T.eq(c.take_hit(surface, Vector3.FORWARD), {"tier": "Perfect Toast", "points": 100}, "aimed dead center")
	c.free()


func test_surface_hit_aimed_off_center_scores_by_aim_line() -> void:
	var c := _spawn()
	var center: Vector3 = c.get_node("Center").global_position
	var r: float = BlobData.radius
	var side := 0.25 * r  # aim line passes 25% of the radius from center -> Great
	var surface := center + Vector3(side, 0, sqrt(r * r - side * side))
	T.eq(c.take_hit(surface, Vector3.FORWARD), {"tier": "Great", "points": 50}, "aimed 25% off center")
	c.free()
