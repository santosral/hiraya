class_name Room
extends Stroll
## The inside of a house in Cainta: one person to talk to, and the way back out.

## The door is on the left, so that the wall with the light stays free.
const DOOR: Vector3 = Vector3(-3.9, 0.0, 0.7)
const AREA: Rect2 = Rect2(-4.3, -2.0, 8.6, 4.2)
const VIEW: float = 32.0
const TITLES: Dictionary[StringName, String] = {
	&"guest_house": "The guest house", &"smithy": "The smithy"
}
const TALKS: Dictionary[StringName, Talk] = {
	&"guest_house": preload("res://data/talks/cainta_innkeeper.tres"),
	&"smithy": preload("res://data/talks/cainta_smith.tres"),
}

var _id: StringName


func _init(camera: CameraRig, id: StringName) -> void:
	super(camera, TITLES[id])
	_id = id
	talks = [TALKS[id]]
	doors = [Door.new(&"outside", DOOR, "Go outside")]


func _ready() -> void:
	add_child(RoomStage.new(_id))
	var walls: Walls = Walls.new()
	for block: Rect2 in blocks(_id):
		walls.add(block)
	_settle(walls, DOOR + Vector3(0.9, 0.0, 0.0), DOOR)
	walker.ground = &"wood" if _id == &"guest_house" else &"earth"
	hud.introduce()
	Audio.play_music("cainta", 1.5)
	if _id == &"smithy":
		Audio.play_ambience("fire", -12.0)
	else:
		Audio.play_ambience("river", -14.0)


## Furniture and the four walls.
static func blocks(id: StringName) -> Array[Rect2]:
	var far: float = AREA.position.y
	var taken: Array[Rect2] = [
		Rect2(AREA.position.x - 2.0, far - 2.0, AREA.size.x + 4.0, 2.0),
		Rect2(AREA.position.x - 2.0, AREA.end.y, AREA.size.x + 4.0, 2.0),
		Rect2(AREA.position.x - 2.0, far, 2.0, AREA.size.y),
		Rect2(AREA.end.x, far, 2.0, AREA.size.y),
	]
	taken.append_array(RoomStage.FURNITURE[id])
	return taken


func _aim() -> void:
	var target: Vector3 = Vector3(_seen.x * 0.35, 1.25, -0.4 + _seen.z * 0.2)
	_camera.cut(target + Vector3(0.0, 3.6, 9.4), target, VIEW)
