extends RefCounted

const T = preload("res://tests/t.gd")
const TallyScript = preload("res://scripts/combat/run_tally.gd")

const PERFECT := {"tier": "Perfect Toast", "points": 100}
const GREAT := {"tier": "Great", "points": 50}


func test_accuracy_pct() -> void:
	T.eq(TallyScript.accuracy_pct(3, 4), 75, "3/4")
	T.eq(TallyScript.accuracy_pct(2, 3), 67, "2/3 rounds up")
	T.eq(TallyScript.accuracy_pct(1, 3), 33, "1/3 rounds down")
	T.eq(TallyScript.accuracy_pct(0, 0), 0, "no shots -> 0")


func test_summary_counts_everything() -> void:
	var t: RefCounted = TallyScript.new()
	for i in 4:
		t.record_shot()
	t.record_hit(PERFECT)
	t.record_hit(GREAT)
	t.record_hit(PERFECT)
	T.eq(t.summary(12), {"points": 250, "shots": 4, "hits": 3, "creatures": 12, "accuracy": 75, "perfects": 2},
			"summary")


func test_frozen_tally_ignores_later_records() -> void:
	var t: RefCounted = TallyScript.new()
	t.record_shot()
	t.record_hit(PERFECT)
	t.freeze()
	t.record_shot()
	t.record_hit(PERFECT)
	T.eq(t.summary(12), {"points": 100, "shots": 1, "hits": 1, "creatures": 12, "accuracy": 100, "perfects": 1},
			"unchanged after freeze")


func test_empty_run() -> void:
	var t: RefCounted = TallyScript.new()
	T.eq(t.summary(12), {"points": 0, "shots": 0, "hits": 0, "creatures": 12, "accuracy": 0, "perfects": 0},
			"nothing happened")
