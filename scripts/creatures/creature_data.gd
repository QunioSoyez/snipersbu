## Stats for one creature type. Make a new .tres per creature in assets/creatures/.
class_name CreatureData
extends Resource

@export var display_name: String = "Creature"
## Billboard sprite (flat cartoon, outlined, transparent background)
@export var texture: Texture2D
## Target radius in meters: sizes the hitbox and the accuracy scoring
@export var radius: float = 0.8
@export var max_hp: int = 1
