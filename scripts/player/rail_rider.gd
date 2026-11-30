## Moves along the parent Path3D at a constant speed. Put the T.O.A.S.T. rig under this.
class_name RailRider
extends PathFollow3D

const RailMathScript = preload("res://scripts/player/rail_math.gd")

## Meters per second
@export var speed := 4.2
## Wrap back to the start at the end of the route (testing). Turn off for real zones.
@export var loop_route := true
@export var paused := false
## Meters along the route where the ride starts (e.g. just past the finish line)
@export var start_progress := 0.0

## Emitted once when a non-looping ride reaches the end of the route.
signal reached_end

## True once the end of a non-looping route was reached (the rider then stays put).
var finished := false

var _path: Path3D


func _ready() -> void:
	_path = get_parent() as Path3D
	rotation_mode = PathFollow3D.ROTATION_Y  # keep the rig upright
	loop = loop_route
	progress = start_progress


func _physics_process(delta: float) -> void:
	if paused or finished or _path == null or _path.curve == null:
		return
	var length := _path.curve.get_baked_length()
	progress = RailMathScript.advance(progress, speed, delta, length, loop_route)
	if not loop_route and progress >= length - 0.001:
		finished = true
		reached_end.emit()
