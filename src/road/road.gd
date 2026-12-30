class_name Road
extends Node3D
## The walk from the camp to Cainta: the party, the people on the way, and the gate.

signal arrived
## Knights attack. Journey knows who and where.
signal ambushed

const TALKS: Array[Talk] = [
	preload("res://data/talks/farmer.tres"),
	preload("res://data/talks/weaver.tres"),
	preload("res://data/talks/warrior.tres"),
	preload("res://data/talks/girl.tres"),
]
## How close she must be to talk or to knock.
const REACH: float = 1.7
## Further to the side than this, she does not hide the one she talks to.
const SIDE: float = 0.9
const CAMERA_SPEED: float = 5.0

var walker: Walker = Walker.new()
var follower: Follower
var hud: RoadHud = RoadHud.new("The road to Cainta")

var _camera: CameraRig
var _journey: Journey
var _seen: Vector3
var _talk: Talk
var _people: Dictionary[Talk, SpriteActor] = {}
var _next_line: int = 0
var _is_leaving: bool = false


func _init(camera: CameraRig, journey: Journey) -> void:
	_camera = camera
	_journey = journey


func _ready() -> void:
	add_child(RoadStage.new())
	var walls: RoadWalls = RoadWalls.new()
	add_child(walls)
	walker.position = _journey.at
	add_child(walker)
	follower = Follower.new(walker, RoadMap.APART.x, _journey.kaito_at)
	add_child(follower)
	for talk: Talk in TALKS:
		walls.add(Rect2(talk.at.x - 0.3, talk.at.z - 0.25, 0.6, 0.5))
		var person: SpriteActor = SpriteActor.create(talk.sprite)
		person.position = talk.at
		person.face(talk.faces)
		_people[talk] = person
		add_child(person)
	add_child(hud)
	if not _journey.has_left_camp():
		hud.introduce()
	else:
		hud.hide_introduction()
	_seen = walker.position
	_aim()
	Audio.play_music("tondo", 1.0)
	Audio.play_ambience("river", -5.0)


func _physics_process(_delta: float) -> void:
	var walked: float = _journey.at.distance_to(walker.position)
	_journey.at = walker.position
	_journey.kaito_at = follower.position
	if _is_leaving or not walker.is_free:
		return
	# Not where somebody can be talked to, and not at the gate.
	if _journey.encounters.walk(walked, _prompt().is_empty()):
		_leave()
		ambushed.emit()


func _process(delta: float) -> void:
	_seen = _seen.lerp(walker.position, 1.0 - exp(-CAMERA_SPEED * delta))
	_aim()
	hud.show_prompt("" if _talk != null else _prompt())
	hud.place_prompt(_camera.unproject_position(walker.position + Vector3.UP * 2.1))


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"ui_accept"):
		return
	if _talk == null:
		_talk = _nearest_talk()
		_next_line = 0
		if _talk != null:
			_step_aside()
	if _talk != null:
		get_viewport().set_input_as_handled()
		_say_next()
	elif _is_at_gate():
		get_viewport().set_input_as_handled()
		_leave()
		Audio.play_sfx("menu_confirm")
		arrived.emit()


## Whether the party can still act here, so the game can be paused.
func is_open() -> bool:
	return not _is_leaving


func is_talking() -> bool:
	return _talk != null


## Nobody stands between the camera and the one who talks.
func _step_aside() -> void:
	var side: float = 1.0 if walker.position.x - _talk.at.x > SIDE else -1.0
	walker.step_to(_talk.at + Vector3(1.25 * side, 0.0, 0.5), -side)
	follower.wait_at(_talk.at + Vector3(2.4 * side, 0.0, 0.8))
	_people[_talk].face(side)


## The road stays on screen for a moment, but nobody listens any more.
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
	return "Enter Cainta" if _is_at_gate() else ""


func _nearest_talk() -> Talk:
	for talk: Talk in TALKS:
		if walker.position.distance_to(talk.at) < REACH:
			return talk
	return null


func _is_at_gate() -> bool:
	return walker.position.distance_to(RoadMap.GATE) < REACH


func _aim() -> void:
	_camera.cut(RoadCamera.position_for(_seen), RoadCamera.target_for(_seen), RoadCamera.VIEW)
