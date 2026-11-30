## A billboard bread creature that can be shot. Scores the hit by accuracy,
## bursts into crumbs, then removes itself.
class_name Creature
extends StaticBody3D

signal died(creature: Creature, result: Dictionary)

const ScoringScript = preload("res://scripts/combat/scoring.gd")

@export var data: CreatureData

var _hp := 1
var _dead := false

@onready var _sprite: Sprite3D = $Sprite3D
@onready var _shape: CollisionShape3D = $CollisionShape3D
@onready var _center: Marker3D = $Center
@onready var _crumbs: GPUParticles3D = $Crumbs


func _ready() -> void:
	if data == null:
		push_warning("%s has no CreatureData assigned" % name)
		return
	_sprite.texture = data.texture
	var sphere := SphereShape3D.new()  # unique per instance
	sphere.radius = data.radius
	_shape.shape = sphere
	_hp = maxi(data.max_hp, 1)


## Returns {"tier", "points"} for a scoring hit, or {} if already dead.
## ray_dir: the shot's direction, so the score uses how close the aim line passes to
## the center (see Scoring.ray_offset). Leave it out to score the hit point's distance.
func take_hit(hit_point: Vector3, ray_dir := Vector3.ZERO) -> Dictionary:
	if _dead:
		return {}
	var radius := data.radius if data else 0.0
	var result := ScoringScript.score_hit(
			ScoringScript.ray_offset(_center.global_position, hit_point, ray_dir), radius)
	_hp -= 1
	if _hp <= 0:
		_die(result)
	return result


func _die(result: Dictionary) -> void:
	_dead = true
	_sprite.hide()
	_shape.set_deferred("disabled", true)
	_crumbs.restart()
	died.emit(self, result)
	get_tree().create_timer(_crumbs.lifetime + 0.3).timeout.connect(queue_free)
