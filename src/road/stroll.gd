class_name Stroll
extends Node3D
## A place the party walks through: people to talk to, doors, and a camera that follows.

signal door_used(door: Door)

## How close she must be to talk or to knock.
const REACH: float = 1.7
## Further to the side than this, she does not hide the one she talks to.
const SIDE: float = 0.9
## A place takes this long to fade in. Until then a press was meant for the door before it.
const SETTLE_TIME: float = 0.8
const CAMERA_SPEED: float = 5.0

var talks: Array[Talk] = []
var doors: Array[Door] = []
var walker: Walker = Walker.new()
var follower: Follower
var hud: RoadHud

var _camera: CameraRig
var _seen: Vector3
var _talk: Talk
var _people: Dictionary[Talk, SpriteActor] = {}
var _next_line: int = 0
var _is_leaving: bool = false
var _is_new_for: float = SETTLE_TIME


func _init(camera: CameraRig, title: String) -> void:
	_camera = camera
	hud = RoadHud.new(title)


## Puts the party and everyone who can be talked to into the place.
func _settle(walls: Walls, at: Vector3, kaito_at: Vector3) -> void:
	add_child(walls)
	walker.position = at
	add_child(walker)
	follower = Follower.new(walker, RoadMap.APART.x, kaito_at)
	add_child(follower)
	for talk: Talk in talks:
		walls.add(Rect2(talk.at.x - 0.3, talk.at.z - 0.25, 0.6, 0.5))
		var person: SpriteActor = SpriteActor.create(talk.sprite)
		person.position = talk.at
		person.face(talk.faces)
		_people[talk] = person
		add_child(person)
	add_child(hud)
	_seen = walker.position
	_aim()


func _process(delta: float) -> void:
	# The first frame is slow, because the place is still loading.
	_is_new_for -= minf(delta, 0.15)
	_seen = _seen.lerp(walker.position, 1.0 - exp(-CAMERA_SPEED * delta))
	_aim()
	hud.show_prompt(_prompt() if _talk == null and listens() else "")
	hud.place_prompt(_camera.unproject_position(walker.position + Vector3.UP * 2.1))


func _unhandled_input(event: InputEvent) -> void:
	if not listens() or not event.is_action_pressed(&"ui_accept"):
		return
	if _talk != null:
		get_viewport().set_input_as_handled()
		_say_next()
	elif _nearest_talk() != null:
		get_viewport().set_input_as_handled()
		_begin_talk(_nearest_talk())
	elif _nearest_door() != null:
		get_viewport().set_input_as_handled()
		_use(_nearest_door())


## Whether the party can still act here, so the game can be paused.
func is_open() -> bool:
	return not _is_leaving


## The button works only once the place has appeared.
func listens() -> bool:
	return _is_new_for <= 0.0


func is_talking() -> bool:
	return _talk != null


func current_talk() -> Talk:
	return _talk


func _begin_talk(talk: Talk) -> void:
	_talk = talk
	_next_line = 0
	_step_aside()
	_say_next()


func _use(door: Door) -> void:
	_leave()
	Audio.play_sfx("menu_confirm")
	door_used.emit(door)


## Points the camera at `_seen`.
func _aim() -> void:
	pass


## Nobody stands between the camera and the one who talks.
func _step_aside() -> void:
	var side: float = 1.0 if walker.position.x - _talk.at.x > SIDE else -1.0
	walker.step_to(_talk.at + Vector3(1.25 * side, 0.0, 0.5), -side)
	follower.wait_at(_talk.at + Vector3(2.4 * side, 0.0, 0.8))
	_people[_talk].face(side)


## The place stays on screen for a moment, but nobody listens any more.
func _leave() -> void:
	_is_leaving = true
	walker.is_free = false
	set_process_unhandled_input(false)
	hud.hide()


func _say_next() -> void:
	if _next_line < _talk.lines.size():
		hud.show_line(_talk.lines[_next_line])
		Audio.play_sfx("menu_move")
		_next_line += 1
		return
	_talk = null
	walker.release()
	follower.follow_again()
	hud.close_dialogue()


func _prompt() -> String:
	if _nearest_talk() != null:
		return "Talk"
	var door: Door = _nearest_door()
	return door.prompt if door != null else ""


func _nearest_talk() -> Talk:
	for talk: Talk in talks:
		if walker.position.distance_to(talk.at) < REACH:
			return talk
	return null


func _nearest_door() -> Door:
	for door: Door in doors:
		if walker.position.distance_to(door.at) < REACH:
			return door
	return null
