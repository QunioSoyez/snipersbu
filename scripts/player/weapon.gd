## The Crumb Reaper: fires a ray from the screen center on `fire`, scores creature hits,
## keeps the running points total. Lives under ToastRig (uses its camera + scope state).
class_name Weapon
extends Node

## A creature hit that scored: {"tier", "points"}
signal hit_scored(result: Dictionary)
signal points_changed(total: int)
## Every shot, hit or miss: where the visible shot ends, and whether it struck something
## (for the tracer streak + impact puff)
signal shot_fired(end_point: Vector3, hit_something: bool)

const CreatureScript = preload("res://scripts/creatures/creature.gd")
const TracerMathScript = preload("res://scripts/player/tracer_math.gd")

## Allow firing while not scoped
@export var allow_hipfire := true
@export var range_m := 400.0
## Layer 1 = world (trees, rocks, ground), layer 2 = creatures
@export_flags_3d_physics var hit_mask := 0b11

var total_points := 0
## Off = no shots at all (e.g. after the finish line)
var enabled := true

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
	var dir := camera.project_ray_normal(center)
	var query := PhysicsRayQueryParameters3D.create(from, from + dir * range_m, hit_mask)
	resolve_shot(camera.get_world_3d().direct_space_state.intersect_ray(query), from, dir)


## Handles a raycast result: always emits shot_fired (tracer), scores it if it hit a creature.
func resolve_shot(hit: Dictionary, ray_from: Vector3, ray_dir: Vector3) -> void:
	shot_fired.emit(TracerMathScript.shot_end(hit, ray_from, ray_dir, range_m), not hit.is_empty())
	if not hit.is_empty():
		handle_hit(hit["collider"], hit["position"], ray_dir)


## True if a shot is allowed right now.
func can_fire(scoped: bool) -> bool:
	return enabled and (scoped or allow_hipfire)


## Scores a hit on `collider` at `hit_point` (ray_dir = shot direction, for aim-line scoring).
## Returns {"tier", "points"} for a creature hit that counted, or {} for anything else
## (terrain, nothing, an already-dying creature).
func handle_hit(collider: Object, hit_point: Vector3, ray_dir := Vector3.ZERO) -> Dictionary:
	if not (collider is CreatureScript):
		return {}
	var result: Dictionary = collider.take_hit(hit_point, ray_dir)
	if result.is_empty():
		return {}
	total_points += int(result["points"])
	hit_scored.emit(result)
	points_changed.emit(total_points)
	return result


func _rig_scoped() -> bool:
	return bool(get_parent().get("is_scoped"))
