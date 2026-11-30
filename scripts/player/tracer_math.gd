## Pure math for the visible shot (tracer streak), kept separate so it can be tested headless.
class_name TracerMath
extends RefCounted


## Where the visible shot ends: the ray hit point, or max range along the aim on a miss.
static func shot_end(hit: Dictionary, ray_from: Vector3, ray_dir: Vector3, range_m: float) -> Vector3:
	if hit.has("position"):
		return hit["position"]
	return ray_from + ray_dir.normalized() * range_m


## Transform that stretches a 1x1x1 box from start to end: centered between them,
## local Z = the streak (length = distance), X/Y = thickness.
static func place(start: Vector3, end: Vector3, thickness: float) -> Transform3D:
	var dir := end - start
	var length := dir.length()
	if length < 0.001:
		return Transform3D(Basis.from_scale(Vector3(thickness, thickness, 0.001)), start)
	var z := dir / length
	var up := Vector3.RIGHT if absf(z.dot(Vector3.UP)) > 0.99 else Vector3.UP
	var x := up.cross(z).normalized()
	var y := z.cross(x)
	return Transform3D(Basis(x * thickness, y * thickness, z * length), (start + end) * 0.5)
