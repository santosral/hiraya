extends GutTest
## Walks through Cainta with real input events, at high speed.

const SPEED: float = 10.0
const WAYS: Array[StringName] = [&"walk_left", &"walk_right", &"walk_up", &"walk_down"]

var _town: Town
var _visit: Visit


func before_each() -> void:
	_speed_up(SPEED)
	var camera: CameraRig = CameraRig.new()
	add_child_autofree(camera)
	_visit = Visit.new()
	# The first talk with the leader is a film, which belongs to Main.
	_visit.has_met_leader = true
	_town = Town.new(camera, _visit)
	add_child_autofree(_town)
	await wait_until(_town.listens, 5.0)


func after_each() -> void:
	_let_go()
	_speed_up(1.0)
	Audio.silence()


func test_the_bridge_leads_across_and_kaito_comes_along() -> void:
	_put(Vector3(TownMap.RIVER.position.x - 2.0, 0.0, 1.2))
	await _hold([&"walk_right"], 260)
	assert_gt(_town.walker.position.x, TownMap.RIVER.end.x + 1.0)
	await wait_physics_frames(60)
	assert_lt(_town.follower.position.distance_to(_town.walker.position), 1.6)


func test_nobody_walks_through_water_or_houses() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	var starts: Array[Vector2] = [Vector2(-22, 0), Vector2(-14, 0), Vector2(-6, -1)]
	starts.append_array([Vector2(-3, -4), Vector2(0, 1.2), Vector2(6, 0), Vector2(20, 0)])
	var wrong: Array[Vector2] = []
	for start: Vector2 in starts:
		_put(Vector3(start.x, 0.0, start.y))
		for turn: int in 8:
			await _hold([WAYS[rng.randi_range(0, 3)], WAYS[rng.randi_range(0, 3)]], 50)
			for who: Node3D in [_town.walker, _town.follower]:
				var at: Vector2 = Vector2(who.position.x, who.position.z)
				var is_inside: bool = TownMap.blocks().any(
					func(block: Rect2) -> bool: return block.has_point(at)
				)
				if is_inside or TownMap.is_water(at):
					wrong.append(at)
	assert_eq(wrong, [] as Array[Vector2])


func test_the_near_leaves_never_cover_her() -> void:
	assert_gt(_town.leaves.size(), 3)
	for leaf: SpriteActor in _town.leaves:
		for z: float in [TownMap.NEAR - 0.4, 1.1, -3.5]:
			_town.walker.position = Vector3(leaf.position.x, 0.0, z)
			_town._seen = _town.walker.position
			_town._aim()
			var top: float = leaf.get_aabb().end.y
			var tip: Vector2 = _town._camera.unproject_position(leaf.position + Vector3.UP * top)
			var feet: Vector2 = _town._camera.unproject_position(_town.walker.position)
			assert_gt(tip.y, feet.y, str(_town.walker.position))


func test_the_town_has_its_own_music() -> void:
	assert_eq(Audio.current_music, "cainta")
	var room: Room = Room.new(_town._camera, &"smithy")
	remove_child(_town)
	_town.free()
	Audio.play_music("tondo")
	add_child_autofree(room)
	assert_eq(Audio.current_music, "cainta", "indoors too")


func test_the_town_remembers_where_she_stands() -> void:
	await _hold([&"walk_right"], 60)
	assert_gt(_visit.at.x, TownMap.ARRIVAL.x + 1.0)
	assert_almost_eq(_visit.at, _town.walker.position, Vector3.ONE * 0.2)


func test_each_door_shows_its_prompt_and_opens() -> void:
	watch_signals(_town)
	var door: Door = TownMap.doors()[0]
	_town.walker.position = door.at
	await wait_process_frames(3)
	assert_eq(_town.hud.prompt_text(), door.prompt)
	await _accept()
	assert_signal_emitted(_town, "door_used")


## Moves both, or Kaito would cut straight across to catch up.
func _put(at: Vector3) -> void:
	_town.walker.position = at
	_town.follower.position = at
	_town.follower.follow_again()


func test_at_least_five_people_talk_and_say_all_their_lines() -> void:
	assert_gte(Town.TALKS.size() + Room.TALKS.size(), 5, "besides the leader")
	for talk: Talk in _town.talks:
		assert_gte(talk.lines.size(), 2, talk.sprite)
		_put(talk.at + Vector3(-1.1, 0.0, 0.7))
		await wait_process_frames(3)
		assert_eq(_town.hud.prompt_text(), "Talk", talk.sprite)
		for line: String in talk.lines:
			await _accept()
			assert_eq(_town.hud.dialogue_text(), Talk.text_of(line))
			assert_true(get_viewport().get_visible_rect().encloses(_town.hud.dialogue_area()), line)
		await _accept()
		assert_false(_town.is_talking())


## Whoever is told about a task or a way out will look for it.
func test_nobody_promises_what_the_town_does_not_have() -> void:
	var said: Array[String] = [Main.THANKS]
	for talk: Talk in _town.talks + Room.TALKS.values():
		said.append_array(talk.lines)
	for id: String in VoiceLines.ids():
		if id.begins_with("cainta_"):
			said.append(VoiceLines.text(id))
	assert_gt(said.size(), 25)
	for line: String in said:
		for word: String in ["quest", "reward", "find my", "bring me", "come back", "for sale"]:
			assert_false(line.to_lower().contains(word), line)


func test_only_the_two_houses_open() -> void:
	var houses: Array = TownMap.doors().map(func(door: Door) -> String: return door.prompt)
	assert_eq(houses, ["Enter the guest house", "Enter the smithy"])
	watch_signals(_town)
	for x: float in range(int(TownMap.WEST), int(TownMap.EAST) + 1):
		for z: float in [-4.0, -2.4, -0.8, 1.2, 3.0]:
			_town.walker.position = Vector3(x, 0.0, z)
			assert_has(houses + ["", "Talk"], _town._prompt(), str(_town.walker.position))
	for x: float in [TownMap.WEST + 0.5, TownMap.EAST - 0.5]:
		_put(Vector3(x, 0.0, 1.2))
		await wait_process_frames(3)
		assert_eq(_town.hud.prompt_text(), "", "at the end of the street")
		await _accept()
		assert_signal_not_emitted(_town, "door_used")


func _hold(actions: Array, frames: int) -> void:
	for action: StringName in actions:
		Input.action_press(action)
	await wait_physics_frames(frames)
	_let_go()


func _let_go() -> void:
	for action: StringName in WAYS:
		Input.action_release(action)


func _accept() -> void:
	for is_down: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = &"ui_accept"
		event.pressed = is_down
		Input.parse_input_event(event)
	await wait_process_frames(3)


## More steps a second, so that each one is as small as in the real game.
func _speed_up(factor: float) -> void:
	Engine.time_scale = factor
	Engine.physics_ticks_per_second = int(60 * factor)
	Engine.max_physics_steps_per_frame = int(8 * factor)
