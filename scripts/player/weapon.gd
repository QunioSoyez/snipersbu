## The Crumb Reaper: fires a ray from the screen center on `fire`, scores creature hits,
## keeps the running points total. Lives under ToastRig (uses its camera + scope state).
class_name Weapon
extends Node

## A creature hit that scored: {"tier", "points"}
signal hit_scored(result: Dictionary)
signal points_changed(total: int)

const CreatureScript = preload("res://scripts/creatures/creature.gd")

## Allow firing while not scoped
@export var allow_hipfire := true
@export var range_m := 400.0
## Layer 1 = world (trees, rocks, ground), layer 2 = creatures
@export_flags_3d_physics var hit_mask := 0b11

var total_points := 0

var _fire_pending := false


func _unhandled_input(event: InputEvent) -> void:
	# This node gets input before ToastRig (children first). While the mouse is free,
	# ignore clicks: ToastRig uses that click to recapture the mouse.
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event.is_action_pressed("fire") and can_fire(_rig_scoped()):
		_fire_pending = true
		get_viewport().set_input_as_handled()


func _physics_process(_delta: float) -> void:
	# Physics queries are only safe here, so the shot is taken on the next physics tick.
	if not _fire_pending:
		return
	_fire_pending = false
	var camera: Camera3D = get_parent().get("camera")
	if camera == null:
		return
	var center := get_viewport().get_visible_rect().size * 0.5
	var from := camera.project_ray_origin(center)
	var to := from + camera.project_ray_normal(center) * range_m
	var query := PhysicsRayQueryParameters3D.create(from, to, hit_mask)
	var hit := camera.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	handle_hit(hit["collider"], hit["position"])


## True if a shot is allowed right now.
func can_fire(scoped: bool) -> bool:
	return scoped or allow_hipfire


## Scores a hit on `collider` at `hit_point`. Returns {"tier", "points"} for a creature
## hit that counted, or {} for anything else (terrain, nothing, an already-dying creature).
func handle_hit(collider: Object, hit_point: Vector3) -> Dictionary:
	if not (collider is CreatureScript):
		return {}
	var result: Dictionary = collider.take_hit(hit_point)
	if result.is_empty():
		return {}
	total_points += int(result["points"])
	hit_scored.emit(result)
	points_changed.emit(total_points)
	return result


func _rig_scoped() -> bool:
	return bool(get_parent().get("is_scoped"))
