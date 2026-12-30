extends GutTest
## The ground must never hide a part of the dragon.

const GROUND: float = 0.0
const KNIGHT: CombatantData = preload("res://data/combatants/knight_sword.tres")

var _camera: CameraRig
var _screen: ScreenFade
var _ruler: SpriteRuler


func before_each() -> void:
	_camera = CameraRig.new()
	_screen = ScreenFade.new()
	_ruler = SpriteRuler.new("Langit")
	for node: Node in [_camera, _screen, _ruler]:
		add_child_autofree(node)


func after_each() -> void:
	Engine.time_scale = 1.0
	Audio.silence()


func test_she_stays_above_the_ground_in_the_opening() -> void:
	await _play(Cinematic.OPENING)
	_check(3)


func test_she_stays_above_the_ground_in_the_ending() -> void:
	await _play(Cinematic.ENDING)
	_check(4)


func test_she_stays_above_the_ground_in_the_rescue() -> void:
	await _play(Cinematic.RESCUE)
	_check(1)


func test_she_stays_above_the_ground_when_summoned() -> void:
	var cast: BattleCast = BattleCast.new()
	add_child_autofree(cast)
	var summon: SummonScene = SummonScene.new(cast, _camera)
	add_child_autofree(summon)
	watch_signals(summon)
	await wait_for_signal(summon.finished, 20.0)
	_check(2)


func test_she_stays_above_the_ground_when_she_breathes_on_the_road() -> void:
	Engine.time_scale = 6.0
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	var battle: Battle = Battle.new(_camera, _screen, rng, SkirmishPlan.new([KNIGHT], 30.0))
	add_child_autofree(battle)
	await wait_until(
		func() -> bool: return BattleDriver.button(battle, "Quick Slash") != null, 60.0
	)
	BattleDriver.press(battle, "Quick Slash")
	await wait_until(func() -> bool: return BattleDriver.button(battle, "Langit") != null, 60.0)
	BattleDriver.press(battle, "Langit")
	await wait_until(func() -> bool: return "LangitHover breathe" in _ruler.lowest, 30.0)
	await wait_until(func() -> bool: return BattleDriver.button(battle, "") != null, 60.0)
	BattleDriver.finish(battle, true)
	await wait_until(func() -> bool: return battle.is_over, 120.0)
	_check(2)


func _play(acts: Array[GDScript]) -> void:
	Engine.time_scale = 10.0
	var film: Cinematic = Cinematic.new(_camera, _screen, acts)
	add_child_autofree(film)
	watch_signals(film)
	await wait_for_signal(film.finished, 600.0)


func _check(least: int) -> void:
	assert_gte(_ruler.lowest.size(), least, "saw %s" % [_ruler.lowest.keys()])
	for key: String in _ruler.lowest:
		assert_gte(_ruler.lowest[key], GROUND, key)
