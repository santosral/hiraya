class_name Battle
extends Node3D
## Runs a battle: takes turns, asks for commands and announces the result.
## The rules live in BattleState and the animations in BattleMoves.

signal finished(won: bool)

const TURNS_SHOWN: int = 8
## The music turns fierce when an enemy has this share of HP left.
const FIERCE_SHARE: float = 0.5

var state: BattleState
var hud: BattleHud
var is_over: bool = false

var _plan: BattlePlan
var _cast: BattleCast
var _camera: CameraRig
var _screen: ScreenFade
var _moves: BattleMoves


func _init(
	camera: CameraRig,
	screen: ScreenFade,
	rng: RandomNumberGenerator,
	plan: BattlePlan = BattlePlan.new()
) -> void:
	_plan = plan
	_camera = camera
	_screen = screen
	state = BattleState.new(plan.fighters, rng)
	_cast = BattleCast.new(state.combatants, plan.spots)


func _ready() -> void:
	add_child(_plan.field())
	add_child(_cast)
	hud = BattleHud.new(state, _cast, _camera)
	add_child(hud)
	_moves = _plan.moves(state, hud, _cast, _camera)
	add_child(_moves)
	Audio.play_music(_plan.music, 0.6)
	Audio.play_ambience(_plan.ambience, -5.0)
	_screen.show_bars(false)
	_camera.cut(Vector3(5.0, 2.4, 9.0), Vector3(1.5, 2.0, 0.0), 40.0)
	_moves.home_camera(1.4)
	_run()


func _run() -> void:
	await _wait(1.6)
	while state.outcome() == BattleState.Outcome.ONGOING:
		var actor: Combatant = state.turn_order.advance()
		var turns: Array[Combatant] = [actor]
		turns.append_array(state.turn_order.preview(TURNS_SHOWN - 1))
		hud.show_turns(turns)
		if actor.data.is_hero:
			hud.ask(actor)
			Audio.play_sfx("turn_ready", -5.0)
			var choice: Array = await hud.chosen
			await _moves.play(actor, choice[0], choice[1])
		else:
			await _wait(0.5)
			var action: BattleAction = state.choose_enemy_action(actor)
			await _moves.play(actor, action, state.choose_enemy_target(actor))
		_choose_music()
		await _wait(0.35)
	await _end()


func _choose_music() -> void:
	if _plan.fierce_music.is_empty():
		return
	for enemy: Combatant in state.living(false):
		if enemy.hp_share() <= FIERCE_SHARE:
			Audio.play_music(_plan.fierce_music, 0.8)


func _end() -> void:
	var won: bool = state.outcome() == BattleState.Outcome.VICTORY
	hud.close()
	Audio.play_music("victory" if won else "fall", 1.0)
	await _wait(1.2)
	Audio.speak(_plan.victory_line if won else _plan.defeat_line)
	var loser: Vector3 = _cast.body_of(_last_to_fall(not won).key)
	_camera.glide(loser + Vector3(1.0, 0.8, 8.0), loser + Vector3(0.6, 0.2, 0.0), 32.0, 2.4)
	await _wait(3.0)
	is_over = true
	finished.emit(won)


func _last_to_fall(heroes: bool) -> Combatant:
	for index: int in range(state.combatants.size() - 1, -1, -1):
		if state.combatants[index].data.is_hero == heroes:
			return state.combatants[index]
	return null


## Uses a tween, not a timer, so nothing resumes after the battle is freed.
func _wait(time: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_interval(time)
	await tween.finished
