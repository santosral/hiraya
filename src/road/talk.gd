class_name Talk
extends Resource
## Someone to talk to, and what is said. Each line reads "Speaker: text".

@export var sprite: String
@export var at: Vector3
@export var faces: float = 1.0
## No default value, or the lines are lost when the game is exported.
@export var lines: PackedStringArray


static func speaker_of(line: String) -> String:
	return line.get_slice(": ", 0)


static func text_of(line: String) -> String:
	return line.substr(line.find(": ") + 2)
