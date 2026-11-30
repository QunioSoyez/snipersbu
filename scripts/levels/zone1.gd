## Zone 1 (forest): one lap from just past the finish line back to it. Counts the run
## (RunTally) from the weapon; when the rider reaches the end of the route: freeze the
## score, stop shooting / pausing, hide the HUD, snap the ribbon, save a new best,
## show the results toast.
class_name Zone1
extends Node3D

const RunTallyScript = preload("res://scripts/combat/run_tally.gd")
const BestScoreScript = preload("res://scripts/core/best_score.gd")
const ZONE_KEY := "zone1"

var tally: RefCounted
## Where the best score is saved (tests point this at a temp file)
var best_path: String = BestScoreScript.PATH
var finished := false
var creature_count := 0

@onready var _rider: Node = $Route/Rider
@onready var _rig: Node = $Route/Rider/ToastRig
@onready var _weapon: Node = $Route/Rider/ToastRig/Weapon
@onready var _hud: CanvasLayer = $Route/Rider/ToastRig/Hud
@onready var _pause: Node = $PauseMenu
@onready var _finish_line: Node = $FinishLine
@onready var _results: Node = $ResultsScreen


func _ready() -> void:
	tally = RunTallyScript.new()
	creature_count = $Creatures.get_child_count()
	_weapon.shot_fired.connect(func(_end: Vector3, _hit: bool): tally.record_shot())
	_weapon.hit_scored.connect(func(result: Dictionary): tally.record_hit(result))
	_rider.reached_end.connect(finish)


## Ends the run (once): freeze, lock out shooting and pausing, ribbon, best score, results.
func finish() -> void:
	if finished:
		return
	finished = true
	tally.freeze()
	_weapon.enabled = false
	_rig.drop_scope()
	_hud.visible = false
	_pause.enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_finish_line.break_ribbon()

	var summary: Dictionary = tally.summary(creature_count)
	var points: int = summary["points"]
	var old_best := BestScoreScript.load_best(best_path, ZONE_KEY)
	var new_best := BestScoreScript.is_new_best(points, old_best)
	if new_best:
		BestScoreScript.save_best(best_path, ZONE_KEY, points)
	_results.show_results(summary, points if new_best else old_best, new_best)
