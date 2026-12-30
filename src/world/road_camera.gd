class_name RoadCamera
extends RefCounted
## How the camera looks at someone who walks along the road.

const BACK: float = 12.6
const HEIGHT: float = 5.4
const LOOK_UP: float = 1.25
const VIEW: float = 34.0


static func offset() -> Vector3:
	return Vector3(0.0, HEIGHT, BACK)
