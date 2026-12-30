class_name Walker
extends CharacterBody3D
## Amihan on the road. The player moves her, and she slides along whatever is in the way.

const SPEED: float = 3.4
const RUN_SPEED: float = 5.6
const ACCELERATION: float = 22.0
const RADIUS: float = 0.28
const STEP_EVERY: float = 0.36
## How much of the movement must point away from the camera before she shows her back.
const BACK_TURNED: float = 0.35

var actor: SpriteActor = SpriteActor.create("amihan")
## While false she ignores the player.
var is_free: bool = true

var _goal: Vector3
var _look: float = 1.0
var _goal_time: float = 0.0
var _until_step: float = 0.0
var _faces_away: bool = false


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	add_child(actor)
	actor.face(1.0)
	var body: CollisionShape3D = CollisionShape3D.new()
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = RADIUS
	capsule.height = 1.4
	body.shape = capsule
	body.position.y = 0.8
	add_child(body)


func _physics_process(delta: float) -> void:
	var wish: Vector2 = Vector2.ZERO
	if is_free:
		wish = Input.get_vector(&"walk_left", &"walk_right", &"walk_up", &"walk_down")
	elif _goal_time > 0.0:
		_goal_time -= delta
		wish = Vector2(_goal.x - position.x, _goal.z - position.z).limit_length()
		if wish.length() < 0.1 or _goal_time <= 0.0:
			_goal_time = 0.0
			wish = Vector2.ZERO
			velocity = Vector3.ZERO
			actor.face(_look)
			_faces_away = false
	velocity = velocity.move_toward(Vector3(wish.x, 0.0, wish.y) * SPEED, ACCELERATION * delta)
	move_and_slide()
	position.y = 0.0
	_faces_away = show_walk(actor, wish, _faces_away, &"idle")
	_until_step -= delta * wish.length()
	if _until_step <= 0.0 and wish != Vector2.ZERO:
		_until_step = STEP_EVERY
		Audio.play_sfx("footstep", -13.0, randf_range(0.95, 1.1))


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


## Plays the walk that fits a direction. Returns whether the back is turned to the camera.
static func show_walk(who: SpriteActor, way: Vector2, faced_away: bool, still: StringName) -> bool:
	var away: bool = faced_away
	if way != Vector2.ZERO:
		away = way.normalized().y < -BACK_TURNED
		if absf(way.normalized().x) > 0.1:
			who.face(way.x)
	var pose: StringName = &"walk" if way != Vector2.ZERO else still
	pose = StringName("%s_back" % pose) if away else pose
	if who.animation != pose:
		who.act(pose)
	return away
