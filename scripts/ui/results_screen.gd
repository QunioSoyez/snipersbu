## End-of-zone results: confetti bursts from the bottom corners, then a big slice of toast
## pops up from the bottom with the score written on it (total, creatures hit, accuracy,
## Perfect Toasts, best / NEW BEST!), then PLAY AGAIN / TITLE. Any click or key skips
## the animation. Hidden until show_results().
class_name ResultsScreen
extends CanvasLayer

const ZONE_SCENE := "res://scenes/levels/zone1_forest.tscn"
const TITLE_SCENE := "res://scenes/ui/title_screen.tscn"

## Timing (seconds): ≈2 s total
const POP_DELAY := 0.4
const POP_TIME := 0.8
const TEXT_FADE := 0.3
const BUTTON_FADE := 0.2
## How far below its resting spot the toast starts (pixels, 1080p base)
const POP_FROM := 1100.0

var anim_done := false
## Changes scene: (path: String) -> void. Defaults to SceneTree.change_scene_to_file;
## tests swap in a recorder.
var change_scene: Callable

var _tween: Tween

## The toast + its text; slides relative to the centered ToastHolder (rest = y 0)
@onready var _holder: Control = %Pop
@onready var _content: Control = %Content
@onready var _buttons: Control = %Buttons
@onready var _play_again: Button = %PlayAgainButton
@onready var _confetti: Array[CPUParticles2D] = [$Root/CornerLeft/Confetti, $Root/CornerRight/Confetti]


func _ready() -> void:
	if not change_scene.is_valid():
		change_scene = get_tree().change_scene_to_file
	_play_again.pressed.connect(func(): change_scene.call(ZONE_SCENE))
	%TitleButton.pressed.connect(func(): change_scene.call(TITLE_SCENE))
	visible = false


## summary: RunTally.summary() dict. best: the best score to show; new_best: this run beat it.
func show_results(summary: Dictionary, best: int, new_best: bool) -> void:
	%Total.text = "%s PTS" % format_points(int(summary.get("points", 0)))
	%Creatures.text = "%d / %d" % [int(summary.get("hits", 0)), int(summary.get("creatures", 0))]
	%Accuracy.text = "%d%%" % int(summary.get("accuracy", 0))
	%Perfects.text = "%d" % int(summary.get("perfects", 0))
	%Best.text = "NEW BEST!" if new_best else "BEST: %s" % format_points(best)
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	anim_done = false
	_play_anim()


## Jumps to the end state: toast in place, text and buttons shown, PLAY AGAIN focused.
func skip_anim() -> void:
	if anim_done:
		return
	if _tween:
		_tween.kill()
	_holder.position.y = 0.0
	_holder.scale = Vector2.ONE
	_holder.rotation_degrees = 0.0
	_content.modulate.a = 1.0
	_buttons.modulate.a = 1.0
	_finish()


## 1245 -> "1,245"
static func format_points(n: int) -> String:
	var digits := str(absi(n))
	var out := ""
	while digits.length() > 3:
		out = "," + digits.right(3) + out
		digits = digits.left(digits.length() - 3)
	return ("-" if n < 0 else "") + digits + out


func _input(event: InputEvent) -> void:
	if not visible or anim_done:
		return
	if (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		skip_anim()
		get_viewport().set_input_as_handled()


func _play_anim() -> void:
	for c in _confetti:
		c.restart()
	_holder.position.y = POP_FROM
	_holder.scale = Vector2.ONE
	_holder.rotation_degrees = 0.0
	_content.modulate.a = 0.0
	_buttons.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_interval(POP_DELAY)
	# Pop: shoots up past its spot and settles (back easing), stretched tall on the way up,
	# then squashes back with a little wobble, like the title's toaster pop.
	_tween.tween_property(_holder, "position:y", 0.0, POP_TIME) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_holder, "scale", Vector2(0.92, 1.08), POP_TIME * 0.4)
	_tween.parallel().tween_property(_holder, "rotation_degrees", -3.0, POP_TIME * 0.4)
	_tween.tween_property(_holder, "scale", Vector2.ONE, 0.3) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_holder, "rotation_degrees", 0.0, 0.3) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_content, "modulate:a", 1.0, TEXT_FADE)
	_tween.tween_property(_buttons, "modulate:a", 1.0, BUTTON_FADE)
	_tween.tween_callback(_finish)


func _finish() -> void:
	anim_done = true
	_play_again.grab_focus()
