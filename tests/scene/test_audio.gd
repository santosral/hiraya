extends GutTest
## Hits and steps vary, steps fit the ground, and the music of the road goes on after a battle.

const REPEATED: Array[String] = [
	"slash",
	"heavy_swing",
	"sword_hit",
	"clash",
	"armor_hit",
	"footstep",
	"footstep_grass",
	"footstep_wood"
]

var _played: Array[String] = []


func before_each() -> void:
	_played.clear()
	Audio.sfx_started.connect(_note)


func after_each() -> void:
	Audio.sfx_started.disconnect(_note)
	Audio.silence()


func test_repeated_sounds_never_play_the_same_recording_twice_in_a_row() -> void:
	for sound: String in REPEATED:
		var last: AudioStream = null
		for turn: int in 12:
			var stream: AudioStream = Audio.pick(sound)
			assert_ne(stream, last, sound)
			last = stream


func test_steps_sound_like_the_ground() -> void:
	assert_eq(TownMap.ground_at(TownMap.BRIDGE.get_center()), &"wood")
	assert_eq(TownMap.ground_at(TownMap.LANDING.get_center()), &"wood")
	assert_eq(TownMap.ground_at(Vector2(-22.0, 1.1)), &"earth")
	assert_eq(TownMap.ground_at(Vector2(8.0, 4.6)), &"grass")
	assert_eq(TownMap.ground_at(Vector2(-14.5, -1.5)), &"earth", "the lane to the guest house")
	assert_eq(TownMap.ground_at(Vector2(-10.2, -1.5)), &"grass", "between two lanes")
	assert_eq(RoadMap.ground_at(Vector2(30.0, RoadMap.road_z(30.0))), &"earth")
	assert_eq(RoadMap.ground_at(Vector2(30.0, 5.0)), &"grass", "the fields beside the road")
	assert_eq(RoadMap.ground_at(Vector2(94.0, -4.0)), &"earth", "the way up to the gate")
	var walker: Walker = Walker.new()
	add_child_autofree(walker)
	walker.ground = &"wood"
	Input.action_press(&"walk_right")
	await wait_until(func() -> bool: return not _played.is_empty(), 3.0)
	Input.action_release(&"walk_right")
	assert_has(_played, "footstep_wood")


func test_a_turn_does_not_repeat_a_step_and_a_stop_is_silent() -> void:
	var walker: Walker = Walker.new()
	add_child_autofree(walker)
	walker.set_physics_process(false)
	walker.velocity = Vector3(Walker.SPEED, 0.0, 0.0)
	walker._gait.update(Vector2(Walker.SPEED, 0.0))
	walker.actor.frame = 2
	assert_eq(_played.size(), 1)
	walker._gait.update(Vector2(1, 1).normalized() * Walker.SPEED)
	assert_eq(walker.actor.animation, &"walk")
	assert_eq(_played.size(), 1, "the same foot")
	walker.actor.frame = 6
	assert_eq(_played.size(), 2, "the other foot")
	walker._gait.update(Vector2.ZERO)
	walker.actor.frame = 2
	assert_eq(_played.size(), 2, "standing")


## Or every battle on the road would start its song again.
func test_music_goes_on_where_a_battle_cut_it() -> void:
	Audio.play_music("tondo", 0.0)
	await wait_seconds(0.8)
	Audio.play_music("battle", 0.0)
	await wait_seconds(0.2)
	Audio.play_music("tondo", 0.0, true)
	await wait_seconds(0.1)
	assert_gt(Audio.music_position(), 0.7)


func _note(sound: String) -> void:
	_played.append(sound)
