class_name Walker
extends CharacterBody3D
## Amihan on the road. The player moves her, and she slides along whatever is in the way.

const SPEED: float = 3.4
const RUN_SPEED: float = 5.6
const ACCELERATION: float = 22.0
const RADIUS: float = 0.28

var actor: SpriteActor = SpriteActor.create("amihan")
## While false she ignores the player.
var is_free: bool = true
## What she walks on: earth, grass or wood.
var ground: StringName = &"earth"

var _goal: Vector3
var _look: float = 1.0
var _goal_time: float = 0.0
var _foot: int = -1
var _gait: Gait = Gait.new(actor, &"idle")


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	add_child(actor)
	_gait.turn_to(Vector2(1.0, 1.0))
	actor.frame_changed.connect(_step)
	var body: CollisionShape3D = CollisionShape3D.new()
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = RADIUS
	capsule.height = 1.4
	body.shape = capsule
	body.position.y = 0.8
	add_child(body)


func _physics_process(delta: float) -> void:
	var wish: Vector2 = Vector2.ZERO
	var top: float = RUN_SPEED if is_free and Input.is_action_pressed(&"run") else SPEED
	if is_free:
		wish = Input.get_vector(&"walk_left", &"walk_right", &"walk_up", &"walk_down")
	elif _goal_time > 0.0:
		_goal_time -= delta
		wish = Vector2(_goal.x - position.x, _goal.z - position.z).limit_length()
		if wish.length() < 0.1 or _goal_time <= 0.0:
			_goal_time = 0.0
			wish = Vector2.ZERO
			velocity = Vector3.ZERO
			_gait.turn_to(Vector2(_look, 1.0))
	velocity = velocity.move_toward(Vector3(wish.x, 0.0, wish.y) * top, ACCELERATION * delta)
	move_and_slide()
	position.y = 0.0
	_gait.update(Vector2(velocity.x, velocity.z) if wish != Vector2.ZERO else Vector2.ZERO)


## The foot meets the ground when the legs are furthest apart. The same foot never lands
## twice in a row: a turn only shows its frame again.
func _step() -> void:
	if not _gait.is_moving():
		_foot = -1
	elif actor.frame in [2, 6] and actor.frame != _foot:
		_foot = actor.frame
		var sound: String = "footstep" if ground == &"earth" else "footstep_" + ground
		Audio.play_sfx(sound, -13.0, randf_range(0.95, 1.05))


## Hands her back to the player.
func release() -> void:
	is_free = true
	_goal_time = 0.0
	velocity = Vector3.ZERO


## Goes there without the player, then looks left (below zero) or right (above zero).
func step_to(goal: Vector3, look: float) -> void:
	is_free = false
	_goal = goal
	_look = look
	# Gives up when something is in the way.
	_goal_time = 1.5
