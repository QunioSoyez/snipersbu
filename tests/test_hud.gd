extends RefCounted

const T = preload("res://tests/t.gd")
const HudScript = preload("res://scripts/ui/hud.gd")
const HudScene = preload("res://scenes/ui/hud.tscn")
const WeaponScript = preload("res://scripts/player/weapon.gd")

var tree: SceneTree


func _spawn_hud() -> Node:
	var hud: Node = HudScene.instantiate()
	tree.root.add_child(hud)
	return hud


func test_popup_text_perfect() -> void:
	T.eq(HudScript.popup_text({"tier": "Perfect Toast", "points": 100}), "PERFECT TOAST! +100", "perfect")


func test_popup_text_edge() -> void:
	T.eq(HudScript.popup_text({"tier": "Edge", "points": 10}), "EDGE! +10", "edge")


func test_starts_unscoped_with_zero_points() -> void:
	var hud := _spawn_hud()
	T.eq(hud.get_node("Points").text, "0 PTS", "points label")
	T.ok(hud.get_node("Crosshair").visible, "crosshair shown")
	T.ok(not hud.get_node("ScopeOverlay").visible, "scope overlay hidden")
	T.ok(not hud.get_node("TierPopup").visible, "popup hidden")
	hud.free()


func test_scope_swaps_crosshair_and_overlay() -> void:
	var hud := _spawn_hud()
	hud.set_scoped(true)
	T.ok(hud.get_node("ScopeOverlay").visible, "overlay on when scoped")
	T.ok(not hud.get_node("Crosshair").visible, "crosshair off when scoped")
	hud.set_scoped(false)
	T.ok(not hud.get_node("ScopeOverlay").visible, "overlay off when unscoped")
	T.ok(hud.get_node("Crosshair").visible, "crosshair back")
	hud.free()


func test_connect_to_follows_weapon_and_rig_signals() -> void:
	var hud := _spawn_hud()
	var rig := Node.new()  # stand-in for ToastRig
	rig.add_user_signal("scope_changed", [{"name": "scoped", "type": TYPE_BOOL}])
	var weapon: Node = WeaponScript.new()
	hud.connect_to(rig, weapon)

	weapon.hit_scored.emit({"tier": "Great", "points": 50})
	weapon.points_changed.emit(150)
	T.ok(hud.get_node("TierPopup").visible, "popup shown on hit")
	T.eq(hud.get_node("TierPopup").text, "GREAT! +50", "popup text")
	T.eq(hud.get_node("Points").text, "150 PTS", "points updated")

	rig.emit_signal("scope_changed", true)
	T.ok(hud.get_node("ScopeOverlay").visible, "overlay follows rig signal")

	hud.free()
	weapon.free()
	rig.free()
