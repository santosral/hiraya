extends GutTest
## Walks the road with real input events, at high speed.

const SPEED: float = 10.0
const DIRECTIONS: Dictionary[StringName, Vector3] = {
	&"walk_left": Vector3.LEFT,
	&"walk_right": Vector3.RIGHT,
	&"walk_up": Vector3.FORWARD,
	&"walk_down": Vector3.BACK,
}

var _road: Road
var _camera: CameraRig


func before_each() -> void:
	_speed_up(SPEED)
	_camera = CameraRig.new()
	add_child_autofree(_camera)
	_road = Road.new(_camera, _quiet_journey())
	add_child_autofree(_road)
	await wait_until(_road.listens, 5.0)


func after_each() -> void:
	for action: StringName in DIRECTIONS:
		Input.action_release(action)
	_speed_up(1.0)
	Audio.silence()


func test_amihan_walks_in_every_direction() -> void:
	_road.walker.position = Vector3(6.0, 0.0, 1.0)
	for action: StringName in DIRECTIONS:
		var before: Vector3 = _road.walker.position
		await _hold([action], 40)
		var moved: Vector3 = _road.walker.position - before
		assert_gt(moved.dot(DIRECTIONS[action]), 0.8, action)


func test_the_stick_and_the_pad_walk_too() -> void:
	var before: float = _road.walker.position.x
	var stick: InputEventJoypadMotion = InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = 1.0
	Input.parse_input_event(stick)
	await wait_process_frames(2)
	await wait_physics_frames(40)
	stick = stick.duplicate()
	stick.axis_value = 0.0
	Input.parse_input_event(stick)
	assert_gt(_road.walker.position.x, before + 0.8)
	var pad: InputEventJoypadButton = InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_DPAD_LEFT
	assert_true(InputMap.event_is_action(pad, &"walk_left"))


func test_she_turns_her_back_when_she_walks_away_from_the_camera() -> void:
	await _hold([&"walk_up"], 10, false)
	assert_eq(_road.walker.actor.animation, &"walk_away")
	Input.action_release(&"walk_up")
	await wait_until(func() -> bool: return _road.walker.actor.animation == &"idle_away", 2.0)
	assert_eq(_road.walker.actor.animation, &"idle_away")
	await _hold([&"walk_down"], 10, false)
	assert_eq(_road.walker.actor.animation, &"walk_front")


func test_she_runs_with_the_keyboard_and_the_pad_and_kaito_keeps_up() -> void:
	var pad: InputEventJoypadButton = InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_B
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_SHIFT
	for event: InputEvent in [key, pad]:
		event.pressed = true
		Input.parse_input_event(event)
		await wait_process_frames(2)
		await _hold([&"walk_right"], 60, false)
		assert_almost_eq(_road.walker.velocity.length(), Walker.RUN_SPEED, 0.1, event.as_text())
		assert_string_starts_with(_road.walker.actor.animation, "jog")
		var gap: float = _road.follower.position.distance_to(_road.walker.position)
		assert_between(gap, 0.6, 1.8, event.as_text())
		Input.action_release(&"walk_right")
		event = event.duplicate()
		event.pressed = false
		Input.parse_input_event(event)
		await wait_process_frames(2)
		await wait_physics_frames(30)


func test_kaito_follows_and_never_gets_stuck() -> void:
	var paths: Array[Array] = [
		[&"walk_right"], [&"walk_up"], [&"walk_left"], [&"walk_down"], [&"walk_right", &"walk_up"]
	]
	for path: Array in paths:
		await _hold(path, 90)
		await wait_physics_frames(60)
		var gap: float = _road.follower.position.distance_to(_road.walker.position)
		assert_between(gap, 0.6, 1.6, str(path))


func test_kaito_strolls_to_his_place_when_somebody_talks() -> void:
	_road.follower.wait_at(_road.follower.position + Vector3(-6.0, 0.0, 0.0))
	for frame: int in 30:
		await wait_physics_frames(1)
		assert_eq(_road.follower.actor.animation, &"walk_side")


func test_both_turn_the_way_they_walk() -> void:
	for way: StringName in [&"walk_right", &"walk_left", &"walk_right"]:
		await _hold([way], 110, false)
		for who: SpriteActor in [_road.walker.actor, _road.follower.actor]:
			# Both are drawn facing left.
			assert_eq(who.flip_h, way == &"walk_right", "%s %s" % [who.name, way])
		Input.action_release(way)


func test_nobody_leaves_the_area_or_walks_through_things() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	for start: float in [0.0, 12.0, 25.0, 35.0, 47.0, 62.0, 73.0, 88.0, 98.0]:
		_road.walker.position = Vector3(start, 0.0, RoadMap.road_z(start))
		for turn: int in 7:
			var path: Array = [DIRECTIONS.keys()[rng.randi_range(0, 3)]]
			path.append(DIRECTIONS.keys()[rng.randi_range(0, 3)])
			await _hold(path, 50)
			var at: Vector3 = _road.walker.position
			assert_between(at.x, RoadMap.WEST, RoadMap.EAST)
			assert_between(at.z, RoadMap.far_edge(at.x), RoadMap.NEAR_EDGE)
			assert_false(_is_in_a_house(at), "inside a house at %s" % at)


func test_the_road_leads_to_the_gate() -> void:
	watch_signals(_road)
	await _walk_to_gate()
	assert_eq(_road.hud.prompt_text(), "Enter Cainta")
	assert_signal_not_emitted(_road, "arrived")
	await _accept()
	assert_signal_emitted(_road, "arrived")


func test_talking_shows_each_line_and_keeps_her_still() -> void:
	var talk: Talk = Road.TALKS[0]
	_road.walker.position = talk.at + Vector3(0, 0, 1.0)
	await wait_process_frames(3)
	assert_eq(_road.hud.prompt_text(), "Talk")
	for index: int in talk.lines.size():
		await _accept()
		assert_eq(_road.hud.dialogue_text(), Talk.text_of(talk.lines[index]))
		await wait_physics_frames(60)
		var before: Vector3 = _road.walker.position
		await _hold([&"walk_right"], 10)
		assert_almost_eq(_road.walker.position, before, Vector3.ONE * 0.01)
	await _accept()
	assert_eq(_road.hud.dialogue_text(), "")
	var spot: Vector3 = _road.walker.position
	await _hold([&"walk_down"], 10)
	assert_gt(_road.walker.position.z, spot.z)


func test_nobody_hides_the_one_who_talks_and_the_box_fits_the_screen() -> void:
	for talk: Talk in Road.TALKS:
		_road.walker.position = talk.at + Vector3(-2.5, 0, 1.2)
		await wait_physics_frames(60)
		Input.action_press(&"walk_right")
		await wait_until(func() -> bool: return _road.walker.position.x > talk.at.x + 0.1, 10.0)
		Input.action_release(&"walk_right")
		await wait_physics_frames(20)
		await wait_process_frames(2)
		await _accept()
		await wait_physics_frames(90)
		for who: Node3D in [_road.walker, _road.follower]:
			assert_gt(absf(who.position.x - talk.at.x), 0.9, "%s hides %s" % [who, talk.sprite])
		var box: Rect2 = _road.hud.dialogue_area()
		assert_true(get_viewport().get_visible_rect().encloses(box), str(box))
		for line: String in talk.lines:
			await _accept()


func test_a_talk_that_ends_early_does_not_move_her_later() -> void:
	var talk: Talk = Road.TALKS[0]
	_road.walker.position = talk.at + Vector3(0, 0, 1.0)
	await wait_process_frames(3)
	for line: String in talk.lines:
		if _road.is_talking():
			_road._say_next()
		else:
			await _accept()
	_road._say_next()
	assert_false(_road.is_talking())
	_road.walker.position = Vector3(30.0, 0.0, 1.0)
	await wait_physics_frames(5)
	_road._leave()
	await wait_physics_frames(60)
	assert_almost_eq(_road.walker.position.x, 30.0, 0.05)


func test_the_camera_follows_but_stays_inside() -> void:
	_road.walker.position = Vector3(RoadMap.WEST + 0.5, 0.0, 0.0)
	await wait_seconds(8.0)
	assert_almost_eq(_camera.position.x, RoadMap.WEST + RoadCamera.HALF_WIDTH, 0.1)
	_road.walker.position = Vector3(50.0, 0.0, 0.0)
	await wait_seconds(8.0)
	assert_almost_eq(_camera.position.x, 50.0, 0.1)


## A journey without knights.
func _quiet_journey() -> Journey:
	var journey: Journey = Journey.new(1)
	journey.encounters.walk(-100000.0, false)
	return journey


## More steps a second, so that each one is as small as in the real game.
func _speed_up(factor: float) -> void:
	Engine.time_scale = factor
	Engine.physics_ticks_per_second = int(60 * factor)
	Engine.max_physics_steps_per_frame = int(8 * factor)


func _walk_to_gate() -> void:
	for step: int in 3000:
		if _road.hud.prompt_text().begins_with("Enter"):
			# She may still slide out of reach.
			if _road.walker.velocity == Vector3.ZERO:
				return
			await wait_process_frames(1)
		else:
			for action: StringName in RoadGuide.steer(_road.walker.position):
				Input.action_press(action)
			await wait_process_frames(1)
			for action: StringName in DIRECTIONS:
				Input.action_release(action)


func _is_in_a_house(at: Vector3) -> bool:
	for house: Vector4 in RoadStage.HOUSES:
		if absf(at.x - house.x) < 1.6 * house.z and at.z < house.y + 1.2 * house.z:
			return true
	return false


func _hold(actions: Array, frames: int, release: bool = true) -> void:
	for action: StringName in actions:
		Input.action_press(action)
	await wait_physics_frames(frames)
	if release:
		for action: StringName in actions:
			Input.action_release(action)
		await wait_physics_frames(2)


func _accept() -> void:
	for is_down: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = &"ui_accept"
		event.pressed = is_down
		Input.parse_input_event(event)
	await wait_process_frames(3)
