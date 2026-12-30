extends GutTest
## Eight directions, feet that keep the pace, and hair that settles.

## Way on the ground (right, toward the camera), view, and whether the sprite is mirrored.
const WAYS: Array[Array] = [
	[Vector2(-1, 0), "_side", false],
	[Vector2(-1, 1), "", false],
	[Vector2(0, 1), "_front", null],
	[Vector2(1, 1), "", true],
	[Vector2(1, 0), "_side", true],
	[Vector2(1, -1), "_back", true],
	[Vector2(0, -1), "_away", null],
	[Vector2(-1, -1), "_back", false],
]

var _actor: SpriteActor
var _gait: Gait


func before_each() -> void:
	_use("amihan", &"idle")


func test_every_direction_has_its_own_view_and_standing_keeps_it() -> void:
	for sprite: Array in [["amihan", &"idle"], ["kaito", &"rest"]]:
		_use(sprite[0], sprite[1])
		for way: Array in WAYS:
			_gait.update((way[0] as Vector2).normalized() * Walker.SPEED)
			assert_eq(_actor.animation, StringName("walk" + way[1]), str(way))
			if way[2] != null:
				assert_eq(_actor.flip_h, way[2], str(way))
			_gait.update(Vector2.ZERO)
			assert_eq(_actor.animation, StringName("stop" + way[1]), str(way))
			_actor.animation_finished.emit()
			assert_eq(_actor.animation, StringName(sprite[1] + way[1]), str(way))


func test_one_step_covers_the_same_ground_at_every_speed() -> void:
	var covered: Array[float] = []
	for speed: float in [1.2, 2.0, Walker.SPEED]:
		_gait.update(Vector2(speed, 0.0))
		assert_string_starts_with(_actor.animation, "walk")
		var frames: SpriteFrames = _actor.sprite_frames
		var pace: float = frames.get_animation_speed(_actor.animation) * _actor.get_playing_speed()
		covered.append(speed * frames.get_frame_count(_actor.animation) / pace)
	for distance: float in covered:
		assert_almost_eq(distance, covered[0], covered[0] * 0.1)


func test_a_faster_walk_becomes_a_run() -> void:
	_gait.update(Vector2(Walker.RUN_SPEED, 0.0))
	assert_eq(_actor.animation, &"jog_side")


## Or the legs would stumble in every curve.
func test_a_turn_does_not_restart_the_step() -> void:
	_gait.update(Vector2(Walker.SPEED, 0.0))
	_actor.set_frame_and_progress(5, 0.5)
	_gait.update(Vector2(1, 1).normalized() * Walker.SPEED)
	assert_eq(_actor.animation, &"walk")
	assert_eq(_actor.frame, 5)


## A stick is never held perfectly still.
func test_a_shaky_stick_between_two_directions_does_not_flicker() -> void:
	_gait.update(Vector2.from_angle(deg_to_rad(20.0)) * 2.0)
	var first: StringName = _actor.animation
	for degrees: float in [24.0, 21.0, 25.0, 20.0]:
		_gait.update(Vector2.from_angle(deg_to_rad(degrees)) * 2.0)
		assert_eq(_actor.animation, first)


func _use(sprite: String, still: StringName) -> void:
	_actor = SpriteActor.create(sprite)
	add_child_autofree(_actor)
	_gait = Gait.new(_actor, still)
