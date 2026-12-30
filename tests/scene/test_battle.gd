extends GutTest
## Plays the battle scene through its menus, at high speed.

const SPEED: float = 12.0

var _battle: Battle
var _camera: CameraRig
var _screen: ScreenFade
var _heard: Array[String] = []


func before_each() -> void:
	Engine.time_scale = SPEED
	_heard.clear()
	Audio.sfx_started.connect(_hear)
	_camera = CameraRig.new()
	_screen = ScreenFade.new()
	add_child_autofree(_camera)
	add_child_autofree(_screen)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	_battle = Battle.new(_camera, _screen, rng)
	add_child_autofree(_battle)


func after_each() -> void:
	if not _battle.is_over:
		BattleDriver.finish(_battle, true)
		await wait_until(func() -> bool: return _battle.is_over, 120.0)
	Engine.time_scale = 1.0
	Audio.sfx_started.disconnect(_hear)
	Audio.silence()


func test_amihan_goes_first_and_the_turn_bar_shows_it() -> void:
	await _menu_opened()
	var bar: TurnBar = _find("TurnBar")
	assert_eq(bar.shown.size(), Battle.TURNS_SHOWN)
	assert_eq(bar.shown[0], &"amihan")
	assert_eq(bar.shown[1], &"magellan")


func test_attack_hits_magellan() -> void:
	await _menu_opened()
	_press_button("Attack")
	await wait_until(func() -> bool: return _hp(1) < _max_hp(1), 20.0)
	assert_lt(_hp(1), _max_hp(1))


func test_summon_plays_a_scene_before_it_hits() -> void:
	await _menu_opened()
	_press_button("Summon")
	await wait_until(func() -> bool: return _find("SummonScene") != null, 20.0)
	assert_not_null(_find("SummonScene"))
	assert_eq(_hp(1), _max_hp(1))
	await wait_until(func() -> bool: return _hp(1) < _max_hp(1), 20.0)
	assert_lt(_hp(1), _max_hp(1))
	assert_eq(_battle.state.combatants[0].mp, 26)


func test_the_summon_scene_can_be_skipped_and_still_hits() -> void:
	await _menu_opened()
	Engine.time_scale = 1.0
	_press_button("Summon")
	await wait_until(func() -> bool: return _find("SummonScene") != null, 5.0)
	var scene: SummonScene = _find("SummonScene")
	await wait_until(func() -> bool: return scene.timeline.time > 1.0, 5.0)
	var skip: InputEventAction = InputEventAction.new()
	skip.action = "skip"
	skip.pressed = true
	Input.parse_input_event(skip)
	await wait_until(func() -> bool: return _hp(1) < _max_hp(1), 3.0)
	assert_lt(_hp(1), _max_hp(1))
	assert_true(not is_instance_valid(scene) or scene.timeline.time < 2.0)
	# The camera must be back already, or the damage number appears off screen.
	assert_almost_eq(_camera.position, BattleMoves.CAMERA_FROM, Vector3.ONE * 1.2)


func test_every_great_slash_has_a_full_swing() -> void:
	await _menu_opened()
	var magellan: SpriteActor = _battle.find_child("Magellan", true, false)
	var cuts: Array[int] = [0]
	magellan.frame_changed.connect(
		func() -> void: cuts[0] += int(magellan.animation == &"attack" and magellan.frame == 5)
	)
	var ultimate: BattleAction = load("res://data/actions/eclipse.tres")
	_battle.state.combatants[1].data = _battle.state.combatants[1].data.duplicate()
	var only: Array[BattleAction] = [ultimate]
	_battle.state.combatants[1].data.actions = only
	Engine.time_scale = 3.0
	_press_button("Attack")
	await wait_until(func() -> bool: return _hp(0) < _max_hp(0), 30.0)
	assert_eq(cuts[0], BattleMoves.GREAT_SLASHES.size())


func test_summon_is_disabled_without_enough_mp() -> void:
	_battle.state.combatants[0].mp = 0
	await _menu_opened()
	assert_true(_button("Summon").disabled)
	assert_true(_button("Attack").has_focus())


func test_defeating_magellan_wins() -> void:
	watch_signals(_battle)
	await _menu_opened()
	_battle.state.combatants[1].hp = 1
	_press_button("Summon")
	await wait_for_signal(_battle.finished, 60.0)
	assert_signal_emitted_with_parameters(_battle, "finished", [true])


func test_amihan_falling_loses() -> void:
	watch_signals(_battle)
	await _menu_opened()
	_battle.state.combatants[0].hp = 1
	_press_button("Summon")
	await wait_for_signal(_battle.finished, 60.0)
	assert_signal_emitted_with_parameters(_battle, "finished", [false])


func test_white_fire_sounds_every_ball_and_the_armor_it_hits() -> void:
	await _menu_opened()
	assert_eq(_heard.count("turn_ready"), 1)
	_press_button("Attack")
	await wait_until(func() -> bool: return _hp(1) < _max_hp(1), 20.0)
	assert_eq(_heard.count("white_ball"), BattleMoves.VOLLEY)
	assert_eq(_heard.count("white_hit"), BattleMoves.VOLLEY)
	assert_eq(_heard.count("armor_hit"), 1)
	assert_does_not_have(_heard, "cloth_hit")


func test_the_greatsword_steps_swings_and_lands() -> void:
	await _magellan_uses("slash")
	assert_eq(_heard.count("footstep"), 3)
	for sound: String in ["heavy_swing", "sword_hit", "cloth_hit"]:
		assert_eq(_heard.count(sound), 1, sound)


func test_every_pulse_and_slash_of_the_ultimate_sounds() -> void:
	await _magellan_uses("eclipse")
	assert_eq(_heard.count("dark_pulse"), 3)
	assert_eq(_heard.count("dark_slash"), BattleMoves.GREAT_SLASHES.size())
	assert_eq(_heard.count("dark_hit"), BattleMoves.GREAT_SLASHES.size())


func test_low_hp_warns_once() -> void:
	_battle.state.combatants[0].hp = 140
	await _magellan_uses("slash")
	await wait_until(func() -> bool: return "low_hp" in _heard, 5.0)
	var before: int = _hp(0)
	await _menu_opened()
	_press_button("Attack")
	await wait_until(func() -> bool: return _hp(0) < before, 30.0)
	await wait_seconds(1.0)
	assert_eq(_heard.count("low_hp"), 1)


func test_a_defeated_fighter_is_heard_falling() -> void:
	await _menu_opened()
	_battle.state.combatants[1].hp = 1
	_press_button("Attack")
	await wait_until(func() -> bool: return "body_fall" in _heard, 20.0)
	assert_has(_heard, "body_fall")


func test_music_turns_fierce_when_magellan_is_half_beaten() -> void:
	await _menu_opened()
	assert_eq(Audio.current_music, "battle")
	_battle.state.combatants[1].hp = _max_hp(1) / 2
	_press_button("Attack")
	await wait_until(func() -> bool: return Audio.current_music == "battle_fierce", 20.0)
	assert_eq(Audio.current_music, "battle_fierce")


func _hear(sound: String) -> void:
	_heard.append(sound)


## Lets Magellan answer an attack with one action, until it hits Amihan.
func _magellan_uses(action: String) -> void:
	var magellan: Combatant = _battle.state.combatants[1]
	magellan.data = magellan.data.duplicate()
	var only: Array[BattleAction] = [load("res://data/actions/%s.tres" % action)]
	magellan.data.actions = only
	await _menu_opened()
	Engine.time_scale = 4.0
	var before: int = _hp(0)
	_press_button("Attack")
	await wait_until(func() -> bool: return _hp(0) < before, 30.0)


func _menu_opened() -> void:
	await wait_until(func() -> bool: return _button("Attack") != null, 20.0)
	assert_not_null(_button("Attack"), "the command menu should open")


func _press_button(text: String) -> void:
	BattleDriver.press(_battle, text)


func _button(text: String) -> Button:
	return BattleDriver.button(_battle, text)


func _find(type: String) -> Node:
	for node: Node in _battle.find_children("*", "", true, false):
		var script: Script = node.get_script()
		if script != null and script.get_global_name() == type:
			return node
	return null


func _hp(index: int) -> int:
	return _battle.state.combatants[index].hp


func _max_hp(index: int) -> int:
	return _battle.state.combatants[index].data.max_hp
