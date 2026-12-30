extends GutTest
## Walks through the whole game with real input events.

const AMBUSH_AT: Vector3 = Vector3(43.0, 0.0, 1.0)

var _main: Main
var _stages: Array[Main.Stage] = []


func before_each() -> void:
	_stages.clear()
	Engine.time_scale = 10.0
	_main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	_main.battle_seed = 3
	add_child_autofree(_main)
	_main.stage_changed.connect(func(stage: Main.Stage) -> void: _stages.append(stage))


func after_each() -> void:
	Engine.time_scale = 1.0
	Audio.silence()


func test_title_to_cinematic_to_battle_by_skipping() -> void:
	assert_eq(_main.stage, Main.Stage.TITLE)
	_press("ui_accept")
	await _reach(Main.Stage.CINEMATIC)
	_press("skip")
	await _reach(Main.Stage.BATTLE)
	for combatant: Combatant in _main.battle.state.combatants:
		assert_eq(combatant.hp, combatant.data.max_hp)
	await _finish_battle(true)


func test_winning_leads_to_the_road_and_never_back_to_the_title() -> void:
	_main._start_battle()
	await _finish_battle(true)
	assert_eq(
		_stages.slice(-4),
		[Main.Stage.BATTLE, Main.Stage.ENDING, Main.Stage.RESCUE, Main.Stage.TRAIL]
	)


func test_the_rescue_and_the_camp_can_be_skipped() -> void:
	_main._start_rescue()
	await wait_process_frames(3)
	_press("skip")
	# The film needs over a minute by itself.
	await wait_until(func() -> bool: return _main.stage == Main.Stage.TRAIL, 8.0)
	assert_eq(_stages, [Main.Stage.RESCUE, Main.Stage.TRAIL])
	assert_false(Audio.is_speaking(), "no line of the film goes on over the road")


func test_the_gate_leads_into_cainta() -> void:
	_main._start_journey()
	_main.road.walker.position = RoadMap.GATE
	await wait_until(_main.stroll.listens, 5.0)
	_press("ui_accept")
	await _reach(Main.Stage.TOWN)
	assert_does_not_have(_stages, Main.Stage.RESULT)
	_main._show_title()


## Or an impatient second press would lead straight out of the house again.
func test_a_second_press_does_not_leave_the_house() -> void:
	_main._start_journey()
	_main.visit = Visit.new()
	Engine.time_scale = 1.0
	_main._show_room(&"guest_house")
	await wait_process_frames(3)
	assert_eq(_main.stroll.hud.prompt_text(), "", "no prompt while the button does nothing")
	# Stops early, because Godot delivers a press one frame later.
	while _main.stroll._is_new_for > 0.35:
		_press("ui_accept")
		await wait_process_frames(1)
	assert_true(_main.stroll is Room, "she went out while the room faded in")
	await wait_until(func() -> bool: return _main.stroll.listens(), 3.0)
	await wait_process_frames(2)
	assert_eq(_main.stroll.hud.prompt_text(), "Go outside")
	_press("ui_accept")
	await _reach(Main.Stage.TOWN)


func test_the_leader_ends_the_demo_and_the_walk_goes_on() -> void:
	_main._start_journey()
	_main.visit = Visit.new()
	_main.visit.at = Town.LEADER.at + Vector3(-1.1, 0.0, 0.6)
	_main.visit.kaito_at = _main.visit.at - RoadMap.APART
	_main._show_town()
	await wait_until(_main.stroll.listens, 5.0)
	_press("ui_accept")
	await _reach(Main.Stage.LEADER)
	await _reach(Main.Stage.RESULT)
	assert_eq(_shown_text().count(Main.THANKS), 1)
	_press("ui_accept")
	await _reach(Main.Stage.TOWN)
	assert_almost_eq(_main.stroll.walker.position, Town.LEADER.at, Vector3.ONE * 1.5)
	await wait_until(_main.stroll.listens, 5.0)
	_press("ui_accept")
	await wait_process_frames(3)
	assert_true(_main.stroll.is_talking(), "the second time is an ordinary talk")
	assert_eq(_stages.count(Main.Stage.LEADER), 1)


func test_a_battle_on_the_road_returns_to_the_same_spot_with_full_health() -> void:
	var before: Vector3 = await _get_ambushed()
	assert_almost_eq(before, AMBUSH_AT, Vector3.ONE, "the spot is where she really walked")
	for hero: Combatant in _main.battle.state.living(true):
		hero.hp = 50
		hero.mp = 0
	BattleDriver.finish(_main.battle, true)
	await _reach(Main.Stage.TRAIL)
	assert_almost_eq(_main.road.walker.position, before, Vector3.ONE * 0.01)
	await _get_ambushed()
	for combatant: Combatant in _main.battle.state.combatants:
		assert_eq(combatant.hp, combatant.data.max_hp)
		assert_eq(combatant.mp, combatant.data.max_mp)
	BattleDriver.finish(_main.battle, true)
	await _reach(Main.Stage.TRAIL)


func test_a_lost_battle_on_the_road_offers_the_same_battle_again() -> void:
	await _get_ambushed()
	var roster: Array = _main.battle.state.living(false).map(
		func(one: Combatant) -> StringName: return one.key
	)
	BattleDriver.finish(_main.battle, false)
	await _reach(Main.Stage.RESULT)
	_press("ui_accept")
	await _reach(Main.Stage.SKIRMISH)
	assert_eq(
		_main.battle.state.living(false).map(func(one: Combatant) -> StringName: return one.key),
		roster
	)
	BattleDriver.finish(_main.battle, true)
	await _reach(Main.Stage.TRAIL)


func test_no_battle_starts_during_a_talk() -> void:
	_main._start_journey()
	var talk: Talk = Road.TALKS[0]
	_main.road.walker.position = talk.at + Vector3(-1.2, 0, 0.6)
	await wait_until(_main.stroll.listens, 5.0)
	_press("ui_accept")
	await wait_process_frames(3)
	assert_true(_main.road.is_talking())
	_main.journey.encounters.walk(500.0, false)
	await wait_seconds(4.0)
	assert_eq(_main.stage, Main.Stage.TRAIL)


func test_the_road_can_be_paused_resumed_and_left() -> void:
	_main._start_journey()
	await wait_process_frames(2)
	_press("menu")
	await wait_process_frames(3)
	assert_true(get_tree().paused)
	_press("menu")
	await wait_process_frames(3)
	assert_false(get_tree().paused, "the menu button closes the menu")
	_press("menu")
	await wait_process_frames(3)
	_press("ui_accept")
	await wait_process_frames(3)
	assert_false(get_tree().paused, "Resume goes on")
	assert_eq(_main.stage, Main.Stage.TRAIL)
	_press("menu")
	await wait_process_frames(3)
	_press("ui_down")
	await wait_process_frames(3)
	_press("ui_accept")
	await _reach(Main.Stage.TITLE)
	assert_false(get_tree().paused)


func test_a_lost_battle_can_be_fought_again() -> void:
	_press("ui_accept")
	await _reach(Main.Stage.CINEMATIC)
	_press("skip")
	await _reach(Main.Stage.BATTLE)
	await _finish_battle(false)
	_press("ui_accept")
	await _reach(Main.Stage.BATTLE)
	assert_eq(_stages.count(Main.Stage.BATTLE), 2)
	await _finish_battle(true)


func test_subtitle_matches_the_spoken_line() -> void:
	var subtitles: Subtitles = _main.find_children("*", "Subtitles", true, false)[0]
	Audio.speak("amihan_home")
	assert_eq(subtitles.shown_text(), VoiceLines.text("amihan_home"))
	Audio.stop_voice()
	await wait_until(func() -> bool: return subtitles.shown_text().is_empty(), 20.0)
	assert_eq(subtitles.shown_text(), "")


func test_a_gamepad_begins_and_skips() -> void:
	for step: Array in [
		[JOY_BUTTON_A, Main.Stage.CINEMATIC], [JOY_BUTTON_START, Main.Stage.BATTLE]
	]:
		for is_down: bool in [true, false]:
			var event: InputEventJoypadButton = InputEventJoypadButton.new()
			event.button_index = step[0]
			event.pressed = is_down
			Input.parse_input_event(event)
		await _reach(step[1])
	await _finish_battle(true)


func test_a_mouse_click_attacks() -> void:
	_main._start_battle()
	await wait_until(
		func() -> bool: return BattleDriver.button(_main.battle, "Attack") != null, 60.0
	)
	var attack: Button = BattleDriver.button(_main.battle, "Attack")
	await wait_process_frames(2)
	for is_down: bool in [true, false]:
		var click: InputEventMouseButton = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = is_down
		click.position = attack.get_global_rect().get_center()
		click.global_position = click.position
		get_viewport().push_input(click, true)
	var magellan: Combatant = _main.battle.state.combatants[1]
	await wait_until(func() -> bool: return magellan.hp < magellan.data.max_hp, 30.0)
	assert_lt(magellan.hp, magellan.data.max_hp)
	await _finish_battle(true)


func test_skip_and_menu_work_with_a_gamepad() -> void:
	var start: InputEventJoypadButton = InputEventJoypadButton.new()
	start.button_index = JOY_BUTTON_START
	assert_true(InputMap.event_is_action(start, "skip"))
	var south: InputEventJoypadButton = InputEventJoypadButton.new()
	south.button_index = JOY_BUTTON_A
	assert_true(InputMap.event_is_action(south, "ui_accept"))
	var east: InputEventJoypadButton = InputEventJoypadButton.new()
	east.button_index = JOY_BUTTON_B
	assert_true(InputMap.event_is_action(east, "ui_cancel"))


func _shown_text() -> Array:
	return _main.find_children("*", "Label", true, false).map(
		func(label: Label) -> String: return label.text
	)


func _finish_battle(won: bool) -> void:
	BattleDriver.finish(_main.battle, won)
	if won:
		await _reach(Main.Stage.ENDING)
		_press("skip")
		await _reach(Main.Stage.RESCUE)
		_press("skip")
	await _reach(Main.Stage.TRAIL if won else Main.Stage.RESULT)


## Walks until knights attack. Returns where that happened.
func _get_ambushed() -> Vector3:
	if _main.stage != Main.Stage.TRAIL:
		_main._start_journey()
	_main.road.walker.position = AMBUSH_AT
	_main.journey.encounters.walk(500.0, false)
	Input.action_press(&"walk_right")
	await _reach(Main.Stage.SKIRMISH)
	Input.action_release(&"walk_right")
	return _main.journey.at


func _press(action: StringName) -> void:
	for is_down: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = is_down
		Input.parse_input_event(event)


func _reach(stage: Main.Stage) -> void:
	await wait_until(func() -> bool: return _main.stage == stage, 60.0)
	assert_eq(_main.stage, stage)
