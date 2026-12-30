class_name RoadCamera
extends RefCounted
## How the camera looks at someone who walks along the road. It stays inside the area.

const BACK: float = 12.6
const HEIGHT: float = 5.4
const LOOK_UP: float = 1.25
const VIEW: float = 34.0
## How far the view reaches to each side.
const HALF_WIDTH: float = 6.6
## The camera follows only part of the way toward the river or the fields.
const SIDEWAYS: float = 0.6


static func target_for(walker: Vector3) -> Vector3:
	var x: float = clampf(walker.x, RoadMap.WEST + HALF_WIDTH, RoadMap.EAST - HALF_WIDTH)
	return Vector3(x, LOOK_UP, walker.z * SIDEWAYS - 0.6)


static func position_for(walker: Vector3) -> Vector3:
	var target: Vector3 = target_for(walker)
	return Vector3(target.x, HEIGHT, target.z + BACK)
