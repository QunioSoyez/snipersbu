## Counts one run's shots, scoring hits, Perfect Toasts and points for the results screen.
## Freeze it at the finish so late shots / dying creatures can't change the result.
class_name RunTally
extends RefCounted

var points := 0
var shots := 0
var hits := 0
var perfects := 0
var frozen := false


func record_shot() -> void:
	if not frozen:
		shots += 1


## result: a Weapon hit_scored result, {"tier", "points"}
func record_hit(result: Dictionary) -> void:
	if frozen:
		return
	hits += 1
	points += int(result.get("points", 0))
	if result.get("tier", "") == "Perfect Toast":
		perfects += 1


func freeze() -> void:
	frozen = true


## {"points", "shots", "hits", "creatures", "accuracy" (whole %), "perfects"}
func summary(creatures: int) -> Dictionary:
	return {
		"points": points,
		"shots": shots,
		"hits": hits,
		"creatures": creatures,
		"accuracy": accuracy_pct(hits, shots),
		"perfects": perfects,
	}


## Hits / shots as a whole percent (rounded); 0 shots -> 0.
static func accuracy_pct(hit_count: int, shot_count: int) -> int:
	if shot_count <= 0:
		return 0
	return roundi(100.0 * hit_count / shot_count)
