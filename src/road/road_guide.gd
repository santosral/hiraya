class_name RoadGuide
extends RefCounted
## Finds the way to the gate, for tests and the playtest bot.


## The input actions that bring someone at `at` closer to the gate.
static func steer(at: Vector3) -> Array[StringName]:
	var goal: Vector3 = RoadMap.GATE
	if at.x < RoadMap.GATE.x - 0.3:
		var ahead: float = minf(at.x + 1.2, RoadMap.GATE.x)
		goal = Vector3(ahead, 0.0, RoadMap.road_z(ahead))
	return toward(at, goal)


## The input actions that lead straight from one spot to another.
static func toward(at: Vector3, goal: Vector3) -> Array[StringName]:
	var actions: Array[StringName] = []
	if absf(goal.x - at.x) > 0.25:
		actions.append(&"walk_right" if goal.x > at.x else &"walk_left")
	if absf(goal.z - at.z) > 0.25:
		actions.append(&"walk_down" if goal.z > at.z else &"walk_up")
	return actions
