## Tiny assertion helpers for the headless test runner.
## Usage in a test file:  const T = preload("res://tests/t.gd")
extends RefCounted

static var failures: Array[String] = []


static func reset() -> void:
	failures.clear()


static func ok(cond: bool, msg: String) -> void:
	if not cond:
		failures.append(msg)


static func eq(actual: Variant, expected: Variant, msg: String) -> void:
	var a_num := typeof(actual) in [TYPE_INT, TYPE_FLOAT]
	var e_num := typeof(expected) in [TYPE_INT, TYPE_FLOAT]
	var same_kind := typeof(actual) == typeof(expected) or (a_num and e_num)
	if not same_kind or actual != expected:
		failures.append("%s: expected %s, got %s" % [msg, str(expected), str(actual)])


static func near(actual: float, expected: float, msg: String, eps: float = 0.0001) -> void:
	if absf(actual - expected) > eps:
		failures.append("%s: expected ~%s, got %s" % [msg, str(expected), str(actual)])
