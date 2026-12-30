class_name Door
extends RefCounted
## A spot that leads somewhere else, and what the prompt there says.

var id: StringName
var at: Vector3
var prompt: String


func _init(door_id: StringName, spot: Vector3, words: String) -> void:
	id = door_id
	at = spot
	prompt = words
