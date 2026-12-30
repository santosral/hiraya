class_name Walls
extends StaticBody3D
## Pieces of ground that nobody can walk on.

const HEIGHT: float = 3.0


## Blocks a piece of ground, seen from above.
func add(area: Rect2) -> void:
	var wall: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(area.size.x, HEIGHT, area.size.y)
	wall.shape = box
	wall.position = Vector3(area.get_center().x, HEIGHT / 2.0, area.get_center().y)
	add_child(wall)
