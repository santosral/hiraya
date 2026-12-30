class_name RoadMap
extends RefCounted
## The shape of the road from the camp to Cainta. The road runs along x, with the river
## behind it. Matches road.gdshaderinc.

## Where the player starts, next to the camp fire.
const CAMP: Vector3 = Vector3(2.4, 0.0, 1.2)
## How far behind Amihan Kaito walks.
const APART: Vector3 = Vector3(1.3, 0.0, 0.0)
## Where the road ends, in front of the gate.
const GATE: Vector3 = Vector3(94.0, 0.0, -5.6)
const WEST: float = -4.0
const EAST: float = 101.0
const NEAR_EDGE: float = 5.4
const WALL_Z: float = -7.0


## The middle of the road.
static func road_z(x: float) -> float:
	return (1.5 * sin(x * 0.10) + 0.8 * sin(x * 0.23 + 1.0)) * smoothstep(0.0, 8.0, x)


## What a step sounds like there. The road is as wide as in road.gdshader, on average.
static func ground_at(spot: Vector2) -> StringName:
	var side: float = absf(spot.y - road_z(spot.x))
	var lane: float = maxf(absf(spot.x - GATE.x), spot.y - road_z(GATE.x))
	return &"earth" if minf(side, lane) < 1.2 else &"grass"


## Where the river bank begins. The river turns away before the town.
static func river_z(x: float) -> float:
	return -7.6 + 0.6 * sin(x * 0.17) - 34.0 * smoothstep(76.0, 90.0, x)


## The furthest anyone can walk toward the river, or toward the town wall.
static func far_edge(x: float) -> float:
	return maxf(river_z(x) + 1.1, WALL_Z + 0.9)
