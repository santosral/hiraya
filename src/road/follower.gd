class_name Follower
extends Node3D
## Kaito walks in Amihan's footsteps. He cannot get stuck, because she was there before.

const SPACING: float = 0.1
## How long the pose holds after the last step, so that he does not flicker.
const REST_AFTER: float = 0.12

var actor: SpriteActor = SpriteActor.create("kaito")

var _leader: Node3D
var _gap: float
var _trail: Array[Vector3] = []
## The spot he keeps while somebody talks.
var _spot: Vector3
var _has_spot: bool = false
var _still_for: float = 0.0
## Where she was one step ago.
var _led_from: Vector3
var _way: Vector2 = Vector2.ZERO
var _gait: Gait = Gait.new(actor, &"rest")


func _init(leader: Node3D, gap: float, start: Vector3) -> void:
	_leader = leader
	_gap = gap
	position = start


func _ready() -> void:
	add_child(actor)
	_led_from = _leader.position
	_gait.turn_to(Vector2(1.0, 1.0))
	for index: int in int(_gap / SPACING):
		_trail.append(position.lerp(_leader.position, index * SPACING / _gap))


func _physics_process(delta: float) -> void:
	if _has_spot:
		_trail.assign([_spot])
	elif _trail.is_empty() or _trail[-1].distance_to(_leader.position) >= SPACING:
		_trail.append(_leader.position)
	var before: Vector3 = position
	# He runs only when she does.
	var is_running: bool = _leader.position.distance_to(_led_from) > Walker.SPEED * 1.1 * delta
	_led_from = _leader.position
	var budget: float = (Walker.RUN_SPEED if is_running else Walker.SPEED) * 1.15 * delta
	if not _has_spot:
		budget = minf(budget, _distance_behind() - _gap)
	while budget > 0.0 and not _trail.is_empty():
		var step: float = position.distance_to(_trail[0])
		position = position.move_toward(_trail[0], budget)
		if step <= budget:
			_trail.pop_front()
		budget -= step
	var moved: Vector3 = position - before
	_still_for = 0.0 if moved.length() > 0.001 else _still_for + delta
	if moved.length() > 0.001:
		_way = Vector2(moved.x, moved.z) / delta
	elif _still_for > REST_AFTER:
		_way = Vector2.ZERO
	_gait.update(_way)


## Waits at a spot of his own until `follow_again`.
func wait_at(spot: Vector3) -> void:
	_spot = spot
	_has_spot = true


func follow_again() -> void:
	_has_spot = false
	_trail.clear()


## Measured along the footsteps, not in a straight line.
func _distance_behind() -> float:
	var length: float = 0.0
	var from: Vector3 = position
	for step: Vector3 in _trail:
		length += from.distance_to(step)
		from = step
	return length + from.distance_to(_leader.position)
