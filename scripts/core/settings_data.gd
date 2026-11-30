## Player settings as plain data: defaults, limits, and reading/writing a ConfigFile.
## Pure logic (no nodes) so it can be tested headless. The live values are held by the
## Settings autoload (scripts/core/settings.gd).
class_name SettingsData
extends RefCounted

const SENS_MIN := 0.25
const SENS_MAX := 3.0
const DEFAULTS := {"sensitivity": 1.0, "invert_y": false, "fullscreen": false}
## setting key -> [config section, config key]
const KEYS := {
	"sensitivity": ["controls", "sensitivity"],
	"invert_y": ["controls", "invert_y"],
	"fullscreen": ["display", "fullscreen"],
}


static func clamp_sensitivity(v: float) -> float:
	return clampf(v, SENS_MIN, SENS_MAX)


## Reads the settings from a ConfigFile. Missing keys or values of the wrong type use
## the default; sensitivity is clamped.
static func from_config(cfg: ConfigFile) -> Dictionary:
	var out := DEFAULTS.duplicate()
	for key in KEYS:
		var section: String = KEYS[key][0]
		var cfg_key: String = KEYS[key][1]
		if not cfg.has_section_key(section, cfg_key):
			continue
		var v: Variant = cfg.get_value(section, cfg_key)
		var d: Variant = DEFAULTS[key]
		if typeof(d) == TYPE_FLOAT and typeof(v) in [TYPE_FLOAT, TYPE_INT]:
			out[key] = float(v)
		elif typeof(v) == typeof(d):
			out[key] = v
	out["sensitivity"] = clamp_sensitivity(out["sensitivity"])
	return out


static func to_config(values: Dictionary) -> ConfigFile:
	var cfg := ConfigFile.new()
	for key in KEYS:
		cfg.set_value(KEYS[key][0], KEYS[key][1], values.get(key, DEFAULTS[key]))
	return cfg


## Missing or damaged file -> defaults.
static func load_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return DEFAULTS.duplicate()
	return from_config(cfg)


static func save_file(values: Dictionary, path: String) -> Error:
	return to_config(values).save(path)
