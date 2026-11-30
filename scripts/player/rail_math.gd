## Pure math for moving along the rail, kept separate so it can be tested headless.
class_name RailMath
extends RefCounted


## Returns the new distance along a path of `length` meters.
## Looping paths wrap to the start; non-looping paths stop at the end.
static func advance(progress: float, speed: float, delta: float, length: float, loop: bool) -> float:
	if length <= 0.0:
		return 0.0
	var next := progress + speed * delta
	if loop:
		return fposmod(next, length)
	return clampf(next, 0.0, length)
