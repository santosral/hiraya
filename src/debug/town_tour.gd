class_name TownTour
extends RefCounted
## The bot's walk through Cainta: everyone once, both houses, the leader last, and then on.

const STREET: float = 1.15
## Where the walk ends after the demo message: across the bridge again.
const LAST: Vector3 = Vector3(-9.0, 0.0, STREET)

## Everyone who has been talked to.
var heard: Array[Talk] = []

var _stops: Array[Vector3] = []


func _init() -> void:
	for talk: Talk in Town.TALKS:
		_stops.append(_beside(talk))
	for door: Door in TownMap.doors():
		_stops.append(door.at)
	_stops.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	_stops.append(_beside(Town.LEADER))
	_stops.append(LAST)


func is_over() -> bool:
	return _stops.is_empty()


## The keys to hold. None when she stands where she should press the button.
func steer(place: Stroll) -> Array[StringName]:
	var at: Vector3 = place.walker.position
	if place is Room:
		return RoadGuide.toward(at, _indoor_goal(place))
	if is_over():
		return []
	var goal: Vector3 = _stops[0]
	if absf(goal.x - at.x) > 0.3:
		# Along the street first, because houses and water are beside it.
		var is_on_street: bool = absf(at.z - STREET) < 0.4
		goal = Vector3(goal.x if is_on_street else at.x, 0.0, STREET)
	return RoadGuide.toward(at, goal)


## Whether she stands where the button does something.
func is_there(place: Stroll) -> bool:
	if is_over():
		return false
	var goal: Vector3 = _indoor_goal(place) if place is Room else _stops[0]
	return place.walker.position.distance_to(goal) < 0.6


## Call this when something happened, not when the button was pressed: the game may ignore a press.
func hear(talk: Talk, place: Stroll) -> void:
	if talk in heard:
		return
	heard.append(talk)
	if place is Town:
		move_on()


func move_on() -> void:
	_stops.pop_front()


func is_at_the_end(place: Stroll) -> bool:
	return place is Town and _stops.size() == 1 and is_there(place)


func _indoor_goal(room: Stroll) -> Vector3:
	return room.doors[0].at if room.talks[0] in heard else _beside(room.talks[0])


static func _beside(talk: Talk) -> Vector3:
	return talk.at + Vector3(-1.1, 0.0, 0.7)
