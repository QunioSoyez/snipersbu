## Pure math for the hold-to-zoom scope, kept separate so it can be tested headless.
class_name ZoomMath
extends RefCounted


## Moves the FOV toward the target by rate (degrees/second) * delta, never overshooting.
static func step_fov(current: float, target: float, rate: float, delta: float) -> float:
	return move_toward(current, target, rate * delta)


## Mouse sensitivity multiplier for the current FOV, so aim moves the same
## distance on screen at any zoom. 1.0 at base FOV, smaller as you zoom in.
static func sens_mult(fov: float, base_fov: float) -> float:
	return tan(deg_to_rad(fov) * 0.5) / tan(deg_to_rad(base_fov) * 0.5)
