class_name Gait
extends RefCounted
## How a character on the map looks while moving: which side shows, how fast the legs go, and
## how the hair settles after the last step.

## What the sprite sheets call the views, clockwise from the right side of the screen.
## The ones to the right are mirrored.
const VIEWS: Array[String] = ["_side", "", "_front", "", "_side", "_back", "_away", "_back"]
## Ground that one cycle of two steps covers.
const WALK_CYCLE: float = 1.7
const RUN_CYCLE: float = 2.5
## A new view needs a clear turn, because a stick is never held perfectly still.
const CLEAR_TURN: float = PI / 8.0 + 0.12
const STILL: float = 0.05

var _actor: SpriteActor
var _rest: StringName
var _sector: int = 0
var _is_moving: bool = false


func _init(actor: SpriteActor, rest: StringName) -> void:
	_actor = actor
	_rest = rest
	_actor.animation_finished.connect(_settle)


## Call this every physics frame. `velocity` is seen from above: right, and toward the camera.
func update(velocity: Vector2) -> void:
	var speed: float = velocity.length()
	if speed < STILL:
		if _is_moving:
			_is_moving = false
			_actor.act(_named(&"stop"))
		return
	_turn(velocity)
	var is_running: bool = speed > (Walker.SPEED + Walker.RUN_SPEED) / 2.0
	var cycle: float = RUN_CYCLE if is_running else WALK_CYCLE
	var pose: StringName = _named(&"jog" if is_running else &"walk")
	if _actor.animation != pose:
		var step: int = _actor.frame if _is_moving else 0
		var progress: float = _actor.frame_progress if _is_moving else 0.0
		_actor.act(pose)
		_actor.set_frame_and_progress(step, progress)
	_is_moving = true
	var frames: float = _actor.sprite_frames.get_frame_count(pose)
	_actor.speed_scale = speed / cycle * frames / SpriteActor.FPS


func is_moving() -> bool:
	return _is_moving


## Looks somewhere without walking.
func turn_to(way: Vector2) -> void:
	_is_moving = false
	_turn(way)
	_actor.act(_named(_rest))


func _turn(way: Vector2) -> void:
	if absf(angle_difference(_sector * PI / 4.0, way.angle())) > CLEAR_TURN:
		_sector = posmod(roundi(way.angle() / (PI / 4.0)), 8)
	if absf(way.normalized().x) > 0.1 and VIEWS[_sector] not in ["_front", "_away"]:
		_actor.face(way.x)


func _named(pose: StringName) -> StringName:
	_actor.speed_scale = 1.0
	return StringName(pose + VIEWS[_sector])


func _settle() -> void:
	if not _is_moving:
		_actor.act(_named(_rest))
