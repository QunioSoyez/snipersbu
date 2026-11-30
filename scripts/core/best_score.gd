## Best score per zone, saved in user://scores.cfg ([zone1] best=1410).
## Missing or damaged file / value -> 0 (no best yet).
class_name BestScore
extends RefCounted

const PATH := "user://scores.cfg"


static func load_best(path: String, zone: String) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK or not cfg.has_section_key(zone, "best"):
		return 0
	var v: Variant = cfg.get_value(zone, "best")
	if typeof(v) != TYPE_INT:
		return 0
	return maxi(v, 0)


## Writes one zone's best, keeping the other zones already in the file.
static func save_best(path: String, zone: String, value: int) -> Error:
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(path):
		cfg.load(path)  # damaged file: start fresh
	cfg.set_value(zone, "best", value)
	return cfg.save(path)


## A run is a new best when it scored something and beat the old best.
static func is_new_best(points: int, best: int) -> bool:
	return points > 0 and points > best
