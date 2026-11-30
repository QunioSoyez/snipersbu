## Moves along the parent Path3D at a constant speed. Put the T.O.A.S.T. rig under this.
class_name RailRider
extends PathFollow3D

const RailMathScript = preload("res://scripts/player/rail_math.gd")

## Meters per second
@export var speed := 4.2
## Wrap back to the start at the end of the route (testing). Turn off for real zones.
@export var loop_route := true
@export var paused := false

var _path: Path3D


func _ready() -> void:
	_path = get_parent() as Path3D
	rotation_mode = PathFollow3D.ROTATION_Y  # keep the rig upright
	loop = loop_route


func _physics_process(delta: float) -> void:
	if paused or _path == null or _path.curve == null:
		return
	progress = RailMathScript.advance(progress, speed, delta, _path.curve.get_baked_length(), loop_route)
