extends GutTest
## Two heroes against the knights on the road.

const PARTY: Array[CombatantData] = Encounters.PARTY
const SWORD: CombatantData = preload("res://data/combatants/knight_sword.tres")
const GUN: CombatantData = preload("res://data/combatants/knight_gun.tres")

var _state: BattleState
var _amihan: Combatant
var _kaito: Combatant
var _knight: Combatant


func before_each() -> void:
	_state = _new_battle([SWORD, SWORD], 1)
	_amihan = _state.combatants[0]
	_kaito = _state.combatants[1]
	_knight = _state.combatants[2]


func test_two_of_a_kind_can_be_told_apart() -> void:
	var labels: Array = _state.combatants.map(func(one: Combatant) -> String: return one.label)
	assert_eq(labels, ["Amihan", "Kaito", "Knight A", "Knight B"])
	assert_ne(_state.combatants[2].key, _state.combatants[3].key)


func test_heal_helps_one_ally_and_stops_at_full_hp() -> void:
	var heal: BattleAction = _action(_amihan, &"heal")
	_kaito.hp = 100
	var hits: Array[BattleState.Hit] = _state.use(_amihan, heal, _kaito)
	assert_eq(_kaito.hp, 100 + hits[0].amount)
	assert_true(hits[0].is_healing)
	assert_false(hits[0].is_heavy())
	assert_eq(_amihan.mp, _amihan.data.max_mp - heal.mp_cost)
	_kaito.hp = _kaito.data.max_hp - 5
	assert_eq(_state.use(_amihan, heal, _kaito)[0].amount, 5)
	assert_eq(_kaito.hp, _kaito.data.max_hp)


func test_heal_cannot_reach_enemies_or_the_fallen() -> void:
	var heal: BattleAction = _action(_amihan, &"heal")
	assert_eq(_state.targets_for(_amihan, heal), [_amihan, _kaito])
	assert_eq(_state.use(_amihan, heal, _knight).size(), 0)
	_kaito.hp = 0
	assert_eq(_state.use(_amihan, heal, _kaito).size(), 0)
	assert_eq(_kaito.hp, 0)


func test_langits_breath_hits_everyone_but_only_once() -> void:
	var breath: BattleAction = _action(_amihan, &"breath")
	assert_eq(_state.use(_amihan, breath, null).size(), 2)
	assert_false(_amihan.can_use(breath))
	assert_eq(_state.use(_amihan, breath, null).size(), 0)


func test_quick_slash_gives_the_mp_that_heavy_slash_takes() -> void:
	var quick: BattleAction = _action(_kaito, &"quick_slash")
	var heavy: BattleAction = _action(_kaito, &"heavy_slash")
	var strong: int = _state.use(_kaito, heavy, _knight)[0].amount
	assert_eq(_kaito.mp, _kaito.data.max_mp - heavy.mp_cost)
	var weak: int = _state.use(_kaito, quick, _state.combatants[3])[0].amount
	assert_eq(_kaito.mp, _kaito.data.max_mp - heavy.mp_cost + quick.mp_gain)
	assert_gt(strong, weak * 2)


func test_one_hero_down_is_not_a_defeat() -> void:
	_kaito.hp = 0
	assert_eq(_state.outcome(), BattleState.Outcome.ONGOING)
	assert_does_not_have(_state.turn_order.preview(12), _kaito)
	_amihan.hp = 0
	assert_eq(_state.outcome(), BattleState.Outcome.DEFEAT)


func test_sensible_play_wins_and_careless_play_can_lose() -> void:
	for roster: Array in [[SWORD], [GUN], [SWORD, GUN], [SWORD, SWORD], [GUN, GUN]]:
		var wins: Array[int] = [0, 0]
		var turns: int = 0
		for battle_seed: int in 100:
			for style: int in 2:
				var state: BattleState = _new_battle(roster, battle_seed)
				var spent: int = _play(state, style == 0)
				turns += spent if style == 0 else 0
				wins[style] += int(state.outcome() == BattleState.Outcome.VICTORY)
		var names: String = ", ".join(
			roster.map(func(one: CombatantData) -> String: return str(one.id))
		)
		gut.p(
			(
				"%s: wins of 100: %d sensible in %d turns, %d careless"
				% [names, wins[0], turns / 100, wins[1]]
			)
		)
		assert_gt(wins[0], 95, names)
		assert_lt(turns / 100, 18, "%s takes too long" % names)
		if roster.size() == 2:
			assert_between(wins[1], 15, 85, names)


func _action(user: Combatant, id: StringName) -> BattleAction:
	for action: BattleAction in user.data.actions:
		if action.id == id:
			return action
	return null


func _new_battle(roster: Array, battle_seed: int) -> BattleState:
	var fighters: Array[CombatantData] = PARTY.duplicate()
	fighters.append_array(roster)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = battle_seed
	return BattleState.new(fighters, rng)


## Careless play only repeats the first action on whoever comes first. Returns the turns.
func _play(state: BattleState, sensible: bool) -> int:
	var turns: int = 0
	while state.outcome() == BattleState.Outcome.ONGOING and turns < 200:
		turns += 1
		var actor: Combatant = state.turn_order.advance()
		var action: BattleAction = actor.data.actions[0]
		var target: Combatant = null
		if not actor.data.is_hero:
			action = state.choose_enemy_action(actor)
			target = state.choose_enemy_target(actor)
		elif sensible:
			var plan: Array = SkirmishTactics.choose(state, actor)
			action = plan[0]
			target = plan[1]
		else:
			var foes: Array[Combatant] = state.living(false)
			target = foes[turns % foes.size()]
		state.use(actor, action, target)
	return turns
