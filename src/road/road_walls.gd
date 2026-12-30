class_name RoadWalls
extends Walls
## Keeps walkers on the road: the edges of the area, and everything that stands on it.

const SLICE: float = 2.0
const THICK: float = 4.0


func _ready() -> void:
	var length: float = RoadMap.EAST - RoadMap.WEST
	var x: float = RoadMap.WEST
	while x < RoadMap.EAST:
		add(Rect2(x, RoadMap.far_edge(x + SLICE / 2.0) - THICK, SLICE, THICK))
		x += SLICE
	add(Rect2(RoadMap.WEST - THICK, RoadMap.NEAR_EDGE, length + 2.0 * THICK, THICK))
	for side: float in [RoadMap.WEST - THICK, RoadMap.EAST]:
		add(Rect2(side, RoadMap.WALL_Z - THICK, THICK, 24.0))
	for block: Rect2 in RoadStage.blocks():
		add(block)
