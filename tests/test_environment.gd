extends RefCounted

const T = preload("res://tests/t.gd")
const RockScene = preload("res://assets/environment/rock_placeholder.tscn")

var tree: SceneTree


# Zone rocks are squashed with uneven scale (e.g. 1.9 x 1.3 x 1.8). The rock's collision
# shape must accept that in Jolt (spheres don't: Jolt logs an error, which fails this test).
func test_rock_accepts_uneven_scale() -> void:
	var rock: Node3D = RockScene.instantiate()
	rock.scale = Vector3(1.9, 1.3, 1.8)
	tree.root.add_child(rock)
	T.ok(rock.is_inside_tree(), "rock added")
	rock.free()
