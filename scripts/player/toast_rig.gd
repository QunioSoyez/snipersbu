## The T.O.A.S.T. rig: placeholder vehicle + free-look camera + hold-to-zoom scope.
## Lives under the RailRider, so look angles are relative to the vehicle's heading.
class_name ToastRig
extends Node3D

## Emitted when RMB is pressed/released (scope overlay on/off). Zoom keeps easing after this.
signal scope_changed(scoped: bool)

const LookMathScript = preload("res://scripts/player/look_math.gd")
const ZoomMathScript = preload("res://scripts/player/zoom_math.gd")

@export_group("Look")
## Degrees per pixel of mouse movement (unzoomed). Scales down automatically as you zoom.
@export var mouse_sens := 0.15
@export var yaw_limit := 100.0
@export var pitch_min := -30.0
@export var pitch_max := 45.0

@export_group("Scope")
@export var base_fov := 75.0
## Full-zoom FOV (the limit while holding RMB)
@export var scoped_fov := 15.0
## Seconds of holding RMB to go from base FOV to full zoom
@export var zoom_in_time := 1.5
## Seconds to zoom back out from full zoom after releasing RMB
@export var zoom_out_time := 0.15

var is_scoped := false
var yaw := 0.0
var pitch := 0.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera


func _ready() -> void:
	camera.fov = base_fov
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	var span := absf(base_fov - scoped_fov)
	var target := scoped_fov if is_scoped else base_fov
	var time := zoom_in_time if is_scoped else zoom_out_time
	camera.fov = ZoomMathScript.step_fov(camera.fov, target, span / maxf(time, 0.001), delta)


func _unhandled_input(event: InputEvent) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

	# Click while the mouse is free: recapture and eat the click so it doesn't fire.
	if not captured:
		if event is InputEventMouseButton and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_set_scoped(false)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		var sens := mouse_sens * ZoomMathScript.sens_mult(camera.fov, base_fov) * float(_setting("sensitivity", 1.0))
		var d := LookMathScript.look_delta(motion.relative, sens, bool(_setting("invert_y", false)))
		var look := LookMathScript.clamp_look(yaw + d.x, pitch + d.y, yaw_limit, pitch_min, pitch_max)
		yaw = look.x
		pitch = look.y
		head.rotation_degrees.y = yaw
		camera.rotation_degrees.x = pitch
	elif event.is_action_pressed("scope"):
		_set_scoped(true)
	elif event.is_action_released("scope"):
		_set_scoped(false)


## A player setting from the Settings autoload, or `fallback` if it isn't loaded (headless tests).
func _setting(key: String, fallback: Variant) -> Variant:
	var settings = get_node_or_null("/root/Settings")  # untyped: the autoload has no class_name
	return settings.get_value(key) if settings else fallback


func _set_scoped(on: bool) -> void:
	if on == is_scoped:
		return
	is_scoped = on
	scope_changed.emit(on)
