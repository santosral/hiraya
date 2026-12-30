class_name TownMap
extends RefCounted
## The plan of Cainta, seen from above. The street runs along x and the river cuts across it.
## Sources and guesses: docs/decisions/0009-cainta-of-1571.md

const WEST: float = -27.0
const EAST: float = 27.0
const FAR: float = -6.6
const NEAR: float = 5.2
## Just inside the gate.
const ARRIVAL: Vector3 = Vector3(-24.6, 0.0, 1.2)
## Goes on in front of the town and behind it.
const RIVER: Rect2 = Rect2(-4.6, -60.0, 9.2, 90.0)
const BRIDGE: Rect2 = Rect2(-5.4, 0.2, 10.8, 2.0)
## A bamboo landing that the boats are tied to.
const LANDING: Rect2 = Rect2(-5.4, -5.0, 3.6, 2.0)
## Houses on posts: x, z and size. Nobody can walk under them.
const GUEST_HOUSE: Vector3 = Vector3(-14.6, -4.9, 1.2)
const HALL: Vector3 = Vector3(20.6, -5.2, 1.45)
const HOUSES: Array[Vector3] = [Vector3(-20.6, -5.0, 0.95), GUEST_HOUSE, HALL]
## An open shed.
const SMITHY: Vector3 = Vector3(12.6, -4.9, 1.0)
## Everything else that stands in the way: x, z, width and depth.
const RACKS: Rect2 = Rect2(-10.6, -5.4, 3.0, 1.2)
const LOOM: Rect2 = Rect2(5.8, -5.0, 3.2, 1.5)
const GARDENS: Array[Rect2] = [Rect2(-19.6, 3.5, 5.0, 1.4), Rect2(13.4, 3.6, 4.6, 1.3)]
const CANNONS: Array[Vector3] = [Vector3(-25.2, 0.0, -3.6), Vector3(25.4, 0.0, -2.8)]
const PALMS: Array[Vector3] = [
	Vector3(-17.6, 0.0, -5.9),
	Vector3(-11.4, 0.0, -6.0),
	Vector3(9.8, 0.0, -5.9),
	Vector3(16.3, 0.0, -5.6),
]
const JARS: Array[Vector3] = [Vector3(-11.6, 0.0, -2.9), Vector3(16.6, 0.0, -2.7)]
const WALL_THICK: float = 4.0


static func doors() -> Array[Door]:
	return [
		Door.new(&"guest_house", _front_of(GUEST_HOUSE), "Enter the guest house"),
		Door.new(&"smithy", Vector3(SMITHY.x, 0.0, SMITHY.y + 2.6), "Enter the smithy"),
	]


## The foot of the steps, which stand left of the middle.
static func _front_of(house: Vector3) -> Vector3:
	return Vector3(house.x - 0.85 * house.z, 0.0, house.y + 2.9 * house.z)


static func is_water(spot: Vector2) -> bool:
	return RIVER.has_point(spot) and not BRIDGE.has_point(spot) and not LANDING.has_point(spot)


## What a step sounds like there. The paths are as wide as in town_ground.gdshader, on average.
static func ground_at(spot: Vector2) -> StringName:
	if BRIDGE.has_point(spot) or LANDING.has_point(spot):
		return &"wood"
	var street: float = absf(spot.y - 1.1 - 0.35 * sin(spot.x * 0.4)) - 1.55
	var lane: float = absf(fposmod(spot.x + 1.6, 8.6) - 4.3) - 0.75
	lane = maxf(lane, maxf(spot.y - 1.0, -4.6 - spot.y))
	return &"earth" if minf(street, lane) < 0.0 else &"grass"


## The ground nobody can walk on.
static func blocks() -> Array[Rect2]:
	var taken: Array[Rect2] = [RACKS, LOOM, _under(SMITHY, 2.0, 1.7)]
	taken.assign(taken + GARDENS + _edges() + _water())
	for house: Vector3 in HOUSES:
		# Reaches back to the wall, so that nobody gets lost behind it. The steps are in front.
		taken.append(_under(house, 1.95, 2.2))
	for spot: Vector3 in CANNONS:
		taken.append(_around(spot, Vector2(1.7, 1.2)))
	for spot: Vector3 in PALMS:
		taken.append(_around(spot, Vector2(0.4, 0.4)))
	for spot: Vector3 in JARS:
		taken.append(_around(spot, Vector2(1.1, 0.7)))
	return taken


static func _edges() -> Array[Rect2]:
	var side: float = NEAR - FAR + 2.0 * WALL_THICK
	return [
		Rect2(WEST, FAR - WALL_THICK, EAST - WEST, WALL_THICK),
		Rect2(WEST, NEAR, EAST - WEST, WALL_THICK),
		Rect2(WEST - WALL_THICK, FAR - WALL_THICK, WALL_THICK, side),
		Rect2(EAST, FAR - WALL_THICK, WALL_THICK, side),
	]


## The river, without the bridge and the landing.
static func _water() -> Array[Rect2]:
	var left: float = RIVER.position.x
	var wide: float = RIVER.size.x
	var out: float = LANDING.end.x
	return [
		Rect2(left, FAR, wide, LANDING.position.y - FAR),
		Rect2(out, LANDING.position.y, RIVER.end.x - out, LANDING.size.y),
		Rect2(left, LANDING.end.y, wide, BRIDGE.position.y - LANDING.end.y),
		Rect2(left, BRIDGE.end.y, wide, NEAR - BRIDGE.end.y),
	]


## What a building covers, from the wall behind it to its front.
static func _under(house: Vector3, half: float, front: float) -> Rect2:
	var width: float = 2.0 * half * house.z
	return Rect2(house.x - width / 2.0, FAR, width, house.y + front * house.z - FAR)


static func _around(spot: Vector3, size: Vector2) -> Rect2:
	return Rect2(Vector2(spot.x, spot.z) - size / 2.0, size)
