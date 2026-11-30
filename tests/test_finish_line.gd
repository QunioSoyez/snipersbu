extends RefCounted

const T = preload("res://tests/t.gd")
const FinishScene = preload("res://scenes/levels/finish_line.tscn")

var tree: SceneTree


func _finish() -> Node3D:
	var f: Node3D = FinishScene.instantiate()
	tree.root.add_child(f)
	return f


func _has_collision(node: Node) -> bool:
	for child in node.get_children():
		if child is CollisionShape3D or child is CollisionObject3D or _has_collision(child):
			return true
	return false


func test_ribbon_breaks_once() -> void:
	var f := _finish()
	var count := [0]
	f.ribbon_broken.connect(func(): count[0] += 1)
	T.ok(not f.is_broken, "whole at start")
	f.break_ribbon()
	f.break_ribbon()
	T.ok(f.is_broken, "broken")
	T.eq(count[0], 1, "ribbon_broken once")
	f.free()


func test_nothing_blocks_shots() -> void:
	var f := _finish()
	T.ok(not _has_collision(f), "no collision shapes or bodies")
	f.free()
