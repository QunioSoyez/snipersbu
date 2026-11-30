## Accuracy scoring: how close a hit is to the creature's center decides the tier.
class_name Scoring
extends RefCounted

## [max offset as a fraction of the target radius, tier name, points]
## Checked in order; anything past the last threshold is an Edge hit.
const TIERS := [
	[0.10, "Perfect Toast", 100],
	[0.30, "Great", 50],
	[0.60, "Good", 25],
]
const EDGE := {"tier": "Edge", "points": 10}


## offset: distance from the hit point to the creature's center (meters)
## radius: the creature's target radius (meters)
static func score_hit(offset: float, radius: float) -> Dictionary:
	if radius <= 0.0:
		return EDGE.duplicate()
	var ratio := offset / radius
	for t in TIERS:
		if ratio <= t[0]:
			return {"tier": t[1], "points": t[2]}
	return EDGE.duplicate()


## How far the aim line passes from the creature's center (meters): the offset to score.
## A ray always hits the sphere hitbox on its surface, so the hit point itself is ~radius
## from the center; the line through it along the shot direction is what was aimed.
## ray_dir = Vector3.ZERO falls back to the plain hit-point distance.
static func ray_offset(center: Vector3, ray_point: Vector3, ray_dir: Vector3) -> float:
	if ray_dir.length_squared() < 0.000001:
		return ray_point.distance_to(center)
	var d := ray_dir.normalized()
	var to_center := center - ray_point
	return (to_center - d * to_center.dot(d)).length()
