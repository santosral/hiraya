class_name Journey
extends RefCounted
## What must outlast a battle: where the party stands on the road.

var at: Vector3 = RoadMap.CAMP


## Someone who walks past the edge of the camp fire has left it.
func has_left_camp() -> bool:
	return at.x > RoadMap.CAMP.x + 1.0
