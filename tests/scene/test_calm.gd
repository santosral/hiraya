extends GutTest
## Nobody attacks in Cainta: not in the streets, not at the gate, not indoors.

const SPEED: float = 10.0
## Several times the longest walk between two battles on the road.
const FAR: float = Encounters.FURTHEST * 4.0

var _main: Main
var _stages: Array[Main.Stage] = []


func before_each() -> void:
	_speed_up(SPEED)
	_stages.clear()
	_main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	_main.battle_seed = 3
	add_child_autofree(_main)
	_main._start_journey()
	_main.visit = Visit.new()
	_main._show_town()
	_main.stage_changed.connect(func(stage: Main.Stage) -> void: _stages.append(stage))


func after_each() -> void:
	_let_go()
	_speed_up(1.0)
	Audio.silence()


func test_no_battle_in_the_streets() -> void:
	await _pace(FAR)
	assert_eq(_stages, [] as Array[Main.Stage])


func test_no_battle_when_she_runs() -> void:
	Input.action_press(&"run")
	await _pace(FAR)
	assert_eq(_stages, [] as Array[Main.Stage])


func test_no_battle_at_the_gate() -> void:
	_put(Vector3(TownMap.WEST + 1.0, 0.0, 1.2))
	await _pace(FAR, 1.5)
	assert_eq(_stages, [] as Array[Main.Stage])


func test_no_battle_indoors_and_every_door_leads_back() -> void:
	for door: Door in TownMap.doors():
		_stages.clear()
		_put(door.at)
		await wait_process_frames(3)
		await _open(Main.Stage.ROOM)
		await _pace(FAR, 1.5)
		assert_eq(_stages, [Main.Stage.ROOM] as Array[Main.Stage], door.id)
		await wait_physics_frames(60)
		var kaito: Follower = _main.stroll.follower
		assert_true(kaito.is_visible_in_tree(), "Kaito in %s" % door.id)
		assert_lt(kaito.position.distance_to(_main.stroll.walker.position), 1.6, door.id)
		_put(_main.stroll.doors[0].at)
		await wait_process_frames(3)
		await _open(Main.Stage.TOWN)
		assert_almost_eq(_main.stroll.walker.position, door.at, Vector3.ONE * 0.5)


## Walks to and fro until she has covered the distance.
func _pace(distance: float, reach: float = 6.0) -> void:
	var walked: float = 0.0
	var way: StringName = &"walk_right"
	var turned_at: Vector3 = _main.stroll.walker.position
	var last: Vector3 = turned_at
	var tries: int = 0
	while walked < distance and tries < 2000 and _main.stroll != null:
		tries += 1
		Input.action_press(way)
		await wait_physics_frames(6)
		if _main.stroll == null:
			break
		var at: Vector3 = _main.stroll.walker.position
		walked += at.distance_to(last)
		if at.distance_to(turned_at) > reach or at.distance_to(last) < 0.02:
			Input.action_release(way)
			way = &"walk_left" if way == &"walk_right" else &"walk_right"
			turned_at = at
		last = at
	_let_go()
	assert_gt(walked, distance)


func _open(next: Main.Stage) -> void:
	await wait_until(_main.stroll.listens, 5.0)
	for is_down: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = &"ui_accept"
		event.pressed = is_down
		Input.parse_input_event(event)
	await wait_until(func() -> bool: return _main.stage == next, 10.0)
	assert_eq(_main.stage, next)


func _put(at: Vector3) -> void:
	_main.stroll.walker.position = at
	_main.stroll.follower.position = at
	_main.stroll.follower.follow_again()


func _let_go() -> void:
	for action: StringName in [&"walk_left", &"walk_right", &"run"]:
		Input.action_release(action)


func _speed_up(factor: float) -> void:
	Engine.time_scale = factor
	Engine.physics_ticks_per_second = int(60 * factor)
	Engine.max_physics_steps_per_frame = int(8 * factor)
