class_name FireLight
extends OmniLight3D
## A light that flickers like a fire.

@export var strength: float = 3.2

var _phase: float = 0.0


func _ready() -> void:
	light_color = Color(1.0, 0.5, 0.2)
	_phase = position.x * 3.7 + position.z


func _process(delta: float) -> void:
	_phase += delta
	light_energy = strength * (1.0 + 0.16 * sin(_phase * 11.0) + 0.12 * sin(_phase * 17.3))
