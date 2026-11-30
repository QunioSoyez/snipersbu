## Pure math for free-look limits, kept separate so it can be tested headless.
class_name LookMath
extends RefCounted


## Clamps yaw/pitch (degrees, relative to the vehicle) to the look limits.
## Returns Vector2(yaw, pitch).
static func clamp_look(yaw_deg: float, pitch_deg: float, yaw_limit: float, pitch_min: float, pitch_max: float) -> Vector2:
	return Vector2(clampf(yaw_deg, -yaw_limit, yaw_limit), clampf(pitch_deg, pitch_min, pitch_max))


## Mouse motion (pixels) -> Vector2(yaw change, pitch change) in degrees.
## Mouse right = turn right, mouse down = look down; invert_y flips the pitch only.
static func look_delta(motion: Vector2, sens: float, invert_y: bool) -> Vector2:
	var pitch_sign := 1.0 if invert_y else -1.0
	return Vector2(-motion.x * sens, pitch_sign * motion.y * sens)
