## Finish line: two posts, a ribbon across the track and a FINISH sign. break_ribbon()
## snaps the ribbon (both halves swing down to the posts) with a confetti burst.
## Purely visual: no collision, so it never blocks a shot. The track crosses local Z;
## the ribbon spans local X.
class_name FinishLine
extends Node3D

signal ribbon_broken

## Seconds for the ribbon halves to swing down
const SNAP_TIME := 0.5

var is_broken := false

@onready var _left: Node3D = $RibbonLeft
@onready var _right: Node3D = $RibbonRight
@onready var _confetti: GPUParticles3D = $Confetti


func break_ribbon() -> void:
	if is_broken:
		return
	is_broken = true
	var tween := create_tween().set_parallel()
	tween.tween_property(_left, "rotation_degrees:z", -82.0, SNAP_TIME) \
			.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_right, "rotation_degrees:z", 82.0, SNAP_TIME) \
			.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_confetti.restart()
	ribbon_broken.emit()
