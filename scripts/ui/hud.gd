## In-game HUD: points total, tier popup on a scoring hit, crosshair (unscoped)
## or scope overlay (scoped). Lives under ToastRig and hooks itself to the rig + Weapon.
class_name Hud
extends CanvasLayer

## Seconds the tier popup takes to fade out
@export var popup_fade_time := 0.8

var _popup_tween: Tween

@onready var _points: Label = $Points
@onready var _popup: Label = $TierPopup
@onready var _crosshair: TextureRect = $Crosshair
@onready var _scope: TextureRect = $ScopeOverlay


func _ready() -> void:
	set_points(0)
	set_scoped(false)
	_popup.hide()
	var rig := get_parent()
	if rig and rig.has_signal("scope_changed"):
		connect_to(rig, rig.get_node_or_null("Weapon"))


## Hooks the HUD to the rig's scope signal and the weapon's scoring signals.
func connect_to(rig: Object, weapon: Object) -> void:
	rig.connect("scope_changed", set_scoped)
	if weapon:
		weapon.connect("hit_scored", show_tier)
		weapon.connect("points_changed", set_points)


func set_points(total: int) -> void:
	_points.text = "%d PTS" % total


func set_scoped(on: bool) -> void:
	_scope.visible = on
	_crosshair.visible = not on


## Shows e.g. "PERFECT TOAST! +100", then fades it out.
func show_tier(result: Dictionary) -> void:
	_popup.text = popup_text(result)
	_popup.modulate.a = 1.0
	_popup.show()
	if _popup_tween:
		_popup_tween.kill()
	_popup_tween = create_tween()
	_popup_tween.tween_property(_popup, "modulate:a", 0.0, popup_fade_time).set_delay(0.3)
	_popup_tween.tween_callback(_popup.hide)


static func popup_text(result: Dictionary) -> String:
	return "%s! +%d" % [str(result["tier"]).to_upper(), int(result["points"])]
