class_name Journey
extends RefCounted
## What must outlast a battle: where the party stands, and when the next knights come.

var at: Vector3 = RoadMap.CAMP
var kaito_at: Vector3 = RoadMap.CAMP - RoadMap.APART
var encounters: Encounters


func _init(encounter_seed: int) -> void:
	encounters = Encounters.new(encounter_seed)


## Someone who walks past the edge of the camp fire has left it.
func has_left_camp() -> bool:
	return at.x > RoadMap.CAMP.x + 1.0
