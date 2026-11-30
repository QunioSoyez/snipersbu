## Headless test runner. Finds res://tests/test_*.gd, runs every test_* method.
## Run from the project folder:
##   Godot_v4.6.2-stable_win64_console.exe --headless --path . -s res://tests/test_runner.gd
## Exit code 0 = all passed, 1 = something failed.
extends SceneTree

const T = preload("res://tests/t.gd")


## Records engine/script errors so a test that errors out partway counts as FAIL
## (Godot abandons the function on a script error; without this it looked like a pass).
class ErrorCatcher extends Logger:
	var errors: Array[String] = []
	var _lock := Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		_lock.lock()
		errors.append("%s (%s:%d)" % [rationale if rationale != "" else code, file, line])
		_lock.unlock()

	func take() -> Array[String]:
		_lock.lock()
		var out: Array[String] = errors.duplicate()
		errors.clear()
		_lock.unlock()
		return out


func _initialize() -> void:
	# Wait one frame so root is inside the tree (nodes added by tests get _ready()).
	process_frame.connect(_run_all, CONNECT_ONE_SHOT)


func _run_all() -> void:
	var passed := 0
	var failed := 0
	var catcher := ErrorCatcher.new()
	OS.add_logger(catcher)
	var files: Array[String] = []
	for f in DirAccess.get_files_at("res://tests"):
		if f.begins_with("test_") and f.ends_with(".gd") and f != "test_runner.gd":
			files.append(f)
	files.sort()

	for f in files:
		var script: GDScript = load("res://tests/" + f)
		if script == null or not script.can_instantiate():
			failed += 1
			print("  FAIL  %s (could not load - see errors above)" % f)
			continue
		var suite: Object = script.new()
		if "tree" in suite:
			suite.tree = self
		for m in script.get_script_method_list():
			var method_name: String = m["name"]
			if not method_name.begins_with("test_"):
				continue
			T.reset()
			catcher.take()
			suite.call(method_name)
			for err in catcher.take():
				if not T.is_allowed_error(err):
					T.failures.append("error: " + err)
			if T.failures.is_empty():
				passed += 1
				print("  PASS  %s::%s" % [f, method_name])
			else:
				failed += 1
				print("  FAIL  %s::%s" % [f, method_name])
				for msg in T.failures:
					print("        - " + msg)

	OS.remove_logger(catcher)
	print("\n%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
