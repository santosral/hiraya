extends GutTest
## Two heroes against two knights, played through the menus at high speed.

const SPEED: float = 12.0
const SWORD: CombatantData = preload("res://data/combatants/knight_sword.tres")
const GUN: CombatantData = preload("res://data/combatants/knight_gun.tres")

var _battle: Battle


func before_each() -> void:
	Engine.time_scale = SPEED
	var camera: CameraRig = CameraRig.new()
	var screen: ScreenFade = ScreenFade.new()
	add_child_autofree(camera)
	add_child_autofree(screen)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	_battle = Battle.new(camera, screen, rng, SkirmishPlan.new([SWORD, GUN], 30.0))
	add_child_autofree(_battle)


func after_each() -> void:
	if not _battle.is_over:
		BattleDriver.finish(_battle, true)
		await wait_until(func() -> bool: return _battle.is_over, 120.0)
	Engine.time_scale = 1.0
	Audio.silence()


func test_both_heroes_get_a_turn_and_a_panel() -> void:
	await _turn_of(&"kaito")
	assert_not_null(_button("Quick Slash"))
	_press("Quick Slash")
	_press("Knight")
	await _turn_of(&"amihan")
	assert_not_null(_button("Langit's Breath"))
	var panels: int = 0
	for node: Node in _battle.hud.find_children("*", "", true, false):
		panels += int(node is PartyStatus)
	assert_eq(panels, 2)


func test_names_and_subtitles_do_not_cover_each_other() -> void:
	var subtitles: Subtitles = Subtitles.new()
	add_child_autofree(subtitles)
	subtitles.lift(BattleHud.PANEL_ROOM)
	await _turn_of(&"kaito")
	_press("Quick Slash")
	_press("Knight")
	Audio.stop_voice()
	Audio.speak("skirmish_victory")
	await wait_process_frames(3)
	var areas: Array[Rect2] = [subtitles.area()]
	for node: Node in _battle.hud.find_children("*", "", true, false):
		if node is EnemyBar or node is PartyStatus:
			areas.append((node as Control).get_global_rect())
	assert_eq(areas.size(), 5)
	for one: int in areas.size():
		for other: int in range(one + 1, areas.size()):
			assert_false(areas[one].intersects(areas[other]), "%s %s" % [areas[one], areas[other]])


func test_the_player_picks_who_is_hit() -> void:
	await _turn_of(&"kaito")
	_press("Quick Slash")
	assert_not_null(_button("Knight"))
	_press("Musketeer")
	var gun: Combatant = _fighter(&"knight_gun")
	await wait_until(func() -> bool: return gun.hp < gun.data.max_hp, 20.0)
	assert_lt(gun.hp, gun.data.max_hp)
	assert_eq(_fighter(&"knight_sword").hp, SWORD.max_hp)


func test_heal_reaches_kaito() -> void:
	await _turn_of(&"amihan")
	var kaito: Combatant = _fighter(&"kaito")
	kaito.hp = 50
	_press("Heal")
	_press("Kaito")
	await wait_until(func() -> bool: return kaito.hp > 50, 20.0)
	assert_gt(kaito.hp, 50)


func test_langits_breath_hits_both_and_then_is_spent() -> void:
	await _turn_of(&"amihan")
	var amihan: Combatant = _fighter(&"amihan")
	_press("Langit's Breath")
	await wait_until(func() -> bool: return _fighter(&"knight_gun").hp < GUN.max_hp, 20.0)
	assert_lt(_fighter(&"knight_sword").hp, SWORD.max_hp)
	assert_false(amihan.can_use(amihan.data.actions[2]))
	await _turn_of(&"amihan")
	assert_true(_button("Langit's Breath").disabled)


func test_the_battle_goes_on_when_one_hero_falls() -> void:
	await _turn_of(&"amihan")
	_fighter(&"kaito").hp = 0
	_press("Attack")
	_press("Knight")
	await _turn_of(&"amihan")
	assert_false(_battle.is_over)


func test_the_fallen_do_not_speak_after_a_victory() -> void:
	var spoken: Array[String] = []
	var listen: Callable = func(id: String) -> void: spoken.append(id)
	Audio.line_started.connect(listen)
	await _turn_of(&"amihan")
	_fighter(&"kaito").hp = 0
	BattleDriver.finish(_battle, true)
	await wait_until(func() -> bool: return _battle.is_over, 60.0)
	Audio.line_started.disconnect(listen)
	assert_eq(VoiceLines.speaker(spoken[-1]), "Amihan")


func test_every_move_plays_and_lands() -> void:
	var moves: BattleMoves = _battle.find_children("*", "BattleMoves", true, false)[0]
	await _turn_of(&"kaito")
	for user: Combatant in _battle.state.combatants:
		var foe: Combatant = _battle.state.living(not user.data.is_hero)[0]
		for action: BattleAction in user.data.actions:
			for each: Combatant in _battle.state.combatants:
				each.hp = each.data.max_hp / 2
				each.mp = each.data.max_mp
			var is_heal: bool = action.kind == BattleAction.Kind.HEAL
			var target: Combatant = user if is_heal else foe
			await moves.play(user, action, target)
			assert_ne(target.hp, target.data.max_hp / 2, "%s: %s" % [user.label, action.id])


## Lets everyone else act until it is this hero's turn.
func _turn_of(id: StringName) -> void:
	for attempt: int in 12:
		await wait_until(func() -> bool: return _button("") != null, 30.0)
		if _button("Attack" if id == &"amihan" else "Quick Slash") != null:
			return
		_press("Quick Slash" if id == &"amihan" else "Attack")
		if _button("Knight") != null:
			_press("Knight")
		await wait_process_frames(2)


func _button(text: String) -> Button:
	return BattleDriver.button(_battle, text)


func _press(text: String) -> void:
	BattleDriver.press(_battle, text)


func _fighter(key: StringName) -> Combatant:
	for combatant: Combatant in _battle.state.combatants:
		if combatant.key == key:
			return combatant
	return null
