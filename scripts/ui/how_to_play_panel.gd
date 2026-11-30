## "How to Play" panel: controls + scoring tiers. Shared by the title screen and pause menu.
class_name HowToPlayPanel
extends Control

signal back_pressed

const ScoringScript = preload("res://scripts/combat/scoring.gd")
const CONTROLS := [
	"Mouse — look around",
	"Hold right mouse — scope (keep holding to zoom in)",
	"Left mouse — fire",
	"Esc — pause",
]
const TIP := "Hit dead center for PERFECT TOAST!"

@onready var _back: Button = %BackButton


func _ready() -> void:
	%Controls.text = "\n".join(CONTROLS)
	%Tip.text = TIP
	%Tiers.text = "\n".join(tier_lines())
	_back.pressed.connect(func(): back_pressed.emit())


## Gives keyboard focus to the panel's default control.
func focus_default() -> void:
	_back.grab_focus()


## e.g. ["PERFECT TOAST · 100", ..., "EDGE · 10"], straight from the scoring table.
static func tier_lines() -> PackedStringArray:
	var out := PackedStringArray()
	for t in ScoringScript.TIERS:
		out.append("%s · %d" % [str(t[1]).to_upper(), int(t[2])])
	out.append("%s · %d" % [str(ScoringScript.EDGE["tier"]).to_upper(), int(ScoringScript.EDGE["points"])])
	return out
