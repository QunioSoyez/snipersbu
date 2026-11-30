## Pure math for free-look limits, kept separate so it can be tested headless.
class_name LookMath
extends RefCounted


## Clamps yaw/pitch (degrees, relative to the vehicle) to the look limits.
## Returns Vector2(yaw, pitch).
static func clamp_look(yaw_deg: float, pitch_deg: float, yaw_limit: float, pitch_min: float, pitch_max: float) -> Vector2:
	return Vector2(clampf(yaw_deg, -yaw_limit, yaw_limit), clampf(pitch_deg, pitch_min, pitch_max))
