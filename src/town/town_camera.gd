class_name TownCamera
extends RefCounted
## How the camera looks at someone who walks through Cainta. It stays inside the walls.

const BACK: float = 13.4
const HEIGHT: float = 7.0
const LOOK_UP: float = 1.2
const VIEW: float = 33.0
## How far the view reaches to each side.
const HALF_WIDTH: float = 6.8
## The camera follows only part of the way toward the houses.
const SIDEWAYS: float = 0.6


static func target_for(walker: Vector3) -> Vector3:
	var x: float = clampf(walker.x, TownMap.WEST + HALF_WIDTH, TownMap.EAST - HALF_WIDTH)
	return Vector3(x, LOOK_UP, walker.z * SIDEWAYS - 1.4)


static func position_for(walker: Vector3) -> Vector3:
	return target_for(walker) + Vector3(0.0, HEIGHT - LOOK_UP, BACK)
