extends RefCounted

const T = preload("res://tests/t.gd")
const RiderScript = preload("res://scripts/player/rail_rider.gd")

var tree: SceneTree


## A straight 10 m path with a rider on it (not yet in the tree, so settings can be set first).
func _setup(loop: bool, start: float) -> Array:
	var path := Path3D.new()
	path.curve = Curve3D.new()
	path.curve.add_point(Vector3.ZERO)
	path.curve.add_point(Vector3(0, 0, -10))
	var rider: PathFollow3D = RiderScript.new()
	rider.speed = 4.0
	rider.loop_route = loop
	rider.start_progress = start
	path.add_child(rider)
	tree.root.add_child(path)
	return [path, rider]


func test_start_progress_applied() -> void:
	var r := _setup(false, 2.0)
	T.near(r[1].progress, 2.0, "starts 2 m in")
	r[0].free()


func test_reached_end_fires_once_and_stays() -> void:
	var r := _setup(false, 2.0)
	var rider: PathFollow3D = r[1]
	var count := [0]
	rider.reached_end.connect(func(): count[0] += 1)
	rider._physics_process(1.0)  # 6 m
	T.eq(count[0], 0, "not yet")
	rider._physics_process(1.0)  # 10 m: the end
	rider._physics_process(1.0)  # stays
	T.eq(count[0], 1, "reached_end once")
	T.ok(rider.finished, "finished flag")
	T.near(rider.progress, 10.0, "stopped at the end", 0.01)
	r[0].free()


func test_looping_never_reaches_end() -> void:
	var r := _setup(true, 0.0)
	var rider: PathFollow3D = r[1]
	var count := [0]
	rider.reached_end.connect(func(): count[0] += 1)
	for i in 5:
		rider._physics_process(1.0)
	T.eq(count[0], 0, "looping: no end")
	r[0].free()
