extends GutTest
## Walks through the whole game with real input events.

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


func test_winning_leads_to_the_ending_then_thanks_and_the_title() -> void:
	_main._start_battle()
	await _finish_battle(true)
	assert_eq(_stages.slice(-3), [Main.Stage.BATTLE, Main.Stage.ENDING, Main.Stage.RESULT])
	_press("ui_accept")
	await _reach(Main.Stage.TITLE)


func test_skipping_the_ending_still_shows_tondo_burning() -> void:
	_main._start_battle()
	await _finish_battle(true)
	assert_eq(_main.cinematic.current.get_script(), Cinematic.ENDING[-1])
	assert_eq(_main.cinematic.find_children("Magellan", "", true, false).size(), 0)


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


func _finish_battle(won: bool) -> void:
	BattleDriver.finish(_main.battle, won)
	if won:
		await _reach(Main.Stage.ENDING)
		_press("skip")
	await _reach(Main.Stage.RESULT)


func _press(action: StringName) -> void:
	for is_down: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = is_down
		Input.parse_input_event(event)


func _reach(stage: Main.Stage) -> void:
	await wait_until(func() -> bool: return _main.stage == stage, 120.0)
	assert_eq(_main.stage, stage)
