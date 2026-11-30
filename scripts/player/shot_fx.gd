## Visible shot: a glowing tracer streak from the rifle muzzle to where the shot ended,
## plus a small dust puff where it struck something. Purely visual; scoring is in Weapon.
## Lives under ToastRig next to Weapon; the muzzle is Head/Camera/Muzzle.
class_name ShotFx
extends Node

const TracerMathScript = preload("res://scripts/player/tracer_math.gd")

@export_group("Tracer")
@export var tracer_color := Color(1.0, 0.62, 0.2)
@export var tracer_thickness := 0.035
## Seconds for the streak to fade out
@export var tracer_time := 0.12

@export_group("Impact puff")
@export var puff_color := Color(0.82, 0.72, 0.52)
@export var puff_amount := 14
@export var puff_lifetime := 0.45

var _tracer_mesh: BoxMesh
var _puff_process: ParticleProcessMaterial
var _puff_mesh: SphereMesh

@onready var _muzzle: Node3D = get_parent().get_node("Head/Camera/Muzzle")


func _ready() -> void:
	_build_resources()
	var weapon := get_parent().get_node_or_null("Weapon")
	if weapon:
		weapon.shot_fired.connect(_on_shot_fired)


func _on_shot_fired(end_point: Vector3, hit_something: bool) -> void:
	spawn_tracer(_muzzle.global_position, end_point)
	if hit_something:
		spawn_puff(end_point)


func spawn_tracer(start: Vector3, end: Vector3) -> void:
	var streak := MeshInstance3D.new()
	streak.mesh = _tracer_mesh
	streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	streak.top_level = true  # world space, doesn't ride along with the rig
	add_child(streak)
	streak.global_transform = TracerMathScript.place(start, end, tracer_thickness)
	var tween := streak.create_tween()
	tween.tween_property(streak, "transparency", 1.0, tracer_time)
	tween.tween_callback(streak.queue_free)


func spawn_puff(at: Vector3) -> void:
	var puff := GPUParticles3D.new()
	puff.one_shot = true
	puff.amount = puff_amount
	puff.lifetime = puff_lifetime
	puff.explosiveness = 1.0
	puff.process_material = _puff_process
	puff.draw_pass_1 = _puff_mesh
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	puff.top_level = true
	add_child(puff)
	puff.global_position = at
	puff.emitting = true
	get_tree().create_timer(puff_lifetime + 0.3).timeout.connect(puff.queue_free)


func _build_resources() -> void:
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = tracer_color
	_tracer_mesh = BoxMesh.new()
	_tracer_mesh.size = Vector3.ONE  # stretched by TracerMath.place
	_tracer_mesh.material = glow

	_puff_process = ParticleProcessMaterial.new()
	_puff_process.direction = Vector3.UP
	_puff_process.spread = 180.0
	_puff_process.initial_velocity_min = 1.0
	_puff_process.initial_velocity_max = 2.5
	_puff_process.gravity = Vector3(0, -4, 0)
	_puff_process.scale_min = 0.6
	_puff_process.scale_max = 1.2

	var dust := StandardMaterial3D.new()
	dust.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dust.albedo_color = puff_color
	_puff_mesh = SphereMesh.new()
	_puff_mesh.radius = 0.07
	_puff_mesh.height = 0.14
	_puff_mesh.radial_segments = 6
	_puff_mesh.rings = 3
	_puff_mesh.material = dust
