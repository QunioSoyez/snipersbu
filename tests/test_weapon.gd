extends RefCounted

const T = preload("res://tests/t.gd")
const WeaponScript = preload("res://scripts/player/weapon.gd")
const CreatureScene = preload("res://scenes/creatures/creature_base.tscn")
const BlobData = preload("res://assets/creatures/blob_placeholder.tres")

var tree: SceneTree


func _spawn_creature(pos: Vector3) -> Node3D:
	var c: Node3D = CreatureScene.instantiate()
	c.data = BlobData
	tree.root.add_child(c)
	c.global_position = pos
	return c


func _center(c: Node3D) -> Vector3:
	return c.get_node("Center").global_position


func test_hit_on_nothing_scores_nothing() -> void:
	var w: Node = WeaponScript.new()
	var hits := [0]
	w.hit_scored.connect(func(_r): hits[0] += 1)
	T.eq(w.handle_hit(null, Vector3.ZERO), {}, "no collider")
	T.eq(w.total_points, 0, "total stays 0")
	T.eq(hits[0], 0, "no hit_scored signal")
	w.free()


func test_hit_on_terrain_scores_nothing() -> void:
	var w: Node = WeaponScript.new()
	var tree_body := StaticBody3D.new()  # stands in for a tree/rock/ground
	var hits := [0]
	w.hit_scored.connect(func(_r): hits[0] += 1)
	T.eq(w.handle_hit(tree_body, Vector3(1, 2, 3)), {}, "non-creature collider")
	T.eq(w.total_points, 0, "total stays 0")
	T.eq(hits[0], 0, "no hit_scored signal")
	tree_body.free()
	w.free()


func test_center_hit_scores_and_signals() -> void:
	var w: Node = WeaponScript.new()
	var c := _spawn_creature(Vector3(0, 1, -10))
	var scored: Array = []
	var totals: Array = []
	w.hit_scored.connect(func(r): scored.append(r))
	w.points_changed.connect(func(t): totals.append(t))
	var r: Dictionary = w.handle_hit(c, _center(c))
	T.eq(r, {"tier": "Perfect Toast", "points": 100}, "result")
	T.eq(w.total_points, 100, "total")
	T.eq(scored.size(), 1, "hit_scored once")
	T.eq(totals, [100], "points_changed(100)")
	c.free()
	w.free()


func test_double_hit_same_creature_scores_once() -> void:
	var w: Node = WeaponScript.new()
	var c := _spawn_creature(Vector3(0, 1, -10))
	var hits := [0]
	w.hit_scored.connect(func(_r): hits[0] += 1)
	w.handle_hit(c, _center(c))
	T.eq(w.handle_hit(c, _center(c)), {}, "second hit on dying creature")
	T.eq(w.total_points, 100, "points awarded once")
	T.eq(hits[0], 1, "hit_scored once")
	c.free()
	w.free()


func test_totals_add_across_creatures() -> void:
	var w: Node = WeaponScript.new()
	var a := _spawn_creature(Vector3(0, 1, -10))
	var b := _spawn_creature(Vector3(5, 1, -10))
	w.handle_hit(a, _center(a))  # Perfect Toast 100
	w.handle_hit(b, _center(b) + Vector3(BlobData.radius, 0, 0))  # Edge 10
	T.eq(w.total_points, 110, "100 + 10")
	a.free()
	b.free()
	w.free()


func test_can_fire_respects_hipfire_toggle() -> void:
	var w: Node = WeaponScript.new()
	T.ok(w.can_fire(false), "hipfire allowed by default")
	T.ok(w.can_fire(true), "scoped allowed")
	w.allow_hipfire = false
	T.ok(not w.can_fire(false), "hipfire blocked when toggle off")
	T.ok(w.can_fire(true), "scoped still allowed")
	w.free()


# resolve_shot: takes the raycast result, always emits shot_fired (for the tracer), scores creatures.

func test_miss_fires_tracer_to_max_range() -> void:
	var w: Node = WeaponScript.new()
	var shots: Array = []
	w.shot_fired.connect(func(end, hit_something): shots.append([end, hit_something]))
	w.resolve_shot({}, Vector3(0, 2, 0), Vector3.FORWARD)
	T.eq(shots.size(), 1, "shot_fired once")
	T.eq(shots[0], [Vector3(0, 2, -w.range_m), false], "ends at max range, no hit")
	T.eq(w.total_points, 0, "no points")
	w.free()


func test_terrain_hit_fires_tracer_to_hit_no_points() -> void:
	var w: Node = WeaponScript.new()
	var rock := StaticBody3D.new()
	var shots: Array = []
	w.shot_fired.connect(func(end, hit_something): shots.append([end, hit_something]))
	w.resolve_shot({"collider": rock, "position": Vector3(3, 0, -25)}, Vector3.ZERO, Vector3.FORWARD)
	T.eq(shots, [[Vector3(3, 0, -25), true]], "tracer to the rock, impact puff")
	T.eq(w.total_points, 0, "no points")
	rock.free()
	w.free()


func test_creature_hit_fires_tracer_and_scores() -> void:
	var w: Node = WeaponScript.new()
	var c := _spawn_creature(Vector3(0, 1, -10))
	var shots: Array = []
	w.shot_fired.connect(func(end, hit_something): shots.append([end, hit_something]))
	w.resolve_shot({"collider": c, "position": _center(c)}, Vector3.ZERO, Vector3.FORWARD)
	T.eq(shots, [[_center(c), true]], "tracer to the creature")
	T.eq(w.total_points, 100, "scored")
	c.free()
	w.free()


func test_real_surface_hit_aimed_at_center_scores_perfect() -> void:
	var w: Node = WeaponScript.new()
	var c := _spawn_creature(Vector3(0, 1, -10))
	var surface := _center(c) + Vector3(0, 0, BlobData.radius)  # where a real ray lands
	w.resolve_shot({"collider": c, "position": surface}, Vector3(0, 1.65, 0), Vector3.FORWARD)
	T.eq(w.total_points, 100, "Perfect Toast from a real surface hit")
	c.free()
	w.free()


func test_disabled_weapon_cannot_fire() -> void:
	var w: Node = WeaponScript.new()
	w.enabled = false
	T.ok(not w.can_fire(true), "scoped: no")
	T.ok(not w.can_fire(false), "hipfire: no")
	w.free()
