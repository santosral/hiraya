extends GutTest

const AMIHAN: CombatantData = preload("res://data/combatants/amihan.tres")
const MAGELLAN: CombatantData = preload("res://data/combatants/magellan.tres")

var _state: BattleState
var _amihan: Combatant
var _magellan: Combatant
var _attack: BattleAction = AMIHAN.actions[0]
var _summon: BattleAction = AMIHAN.actions[1]
var _slash: BattleAction = MAGELLAN.actions[0]
var _ultimate: BattleAction = MAGELLAN.actions[1]


func before_each() -> void:
	_state = _new_battle(1)
	_amihan = _state.combatants[0]
	_magellan = _state.combatants[1]


func test_attack_damages_only_its_target() -> void:
	var state: BattleState = BattleState.new(
		[AMIHAN, MAGELLAN, MAGELLAN], RandomNumberGenerator.new()
	)
	var hits: Array[BattleState.Hit] = state.use(state.combatants[0], _attack, state.combatants[1])
	assert_eq(hits.size(), 1)
	assert_gt(hits[0].damage, 0)
	assert_eq(state.combatants[1].hp, MAGELLAN.max_hp - hits[0].damage)
	assert_eq(state.combatants[2].hp, MAGELLAN.max_hp)


func test_an_action_that_hits_all_damages_every_enemy() -> void:
	var state: BattleState = BattleState.new(
		[AMIHAN, MAGELLAN, MAGELLAN], RandomNumberGenerator.new()
	)
	var storm: BattleAction = _attack.duplicate() as BattleAction
	storm.hits_all = true
	assert_eq(state.use(state.combatants[0], storm, null).size(), 2)
	state.combatants[1].hp = 0
	assert_eq(state.use(state.combatants[0], storm, null).size(), 1)


func test_summon_costs_mp_and_hits_far_harder_than_attack() -> void:
	var blast: int = _state.use(_amihan, _summon, _magellan)[0].damage
	assert_eq(_amihan.mp, AMIHAN.max_mp - _summon.mp_cost)
	var fire: int = _state.use(_amihan, _attack, _magellan)[0].damage
	assert_gt(blast, fire * 2)


func test_the_ultimate_is_stronger_and_rarer_than_the_sword() -> void:
	assert_gt(_ultimate.power, _slash.power)
	var ultimates: int = 0
	for turn: int in 400:
		ultimates += int(_state.choose_enemy_action(_magellan) == _ultimate)
	assert_between(ultimates, 60, 140)


func test_summon_without_mp_does_nothing() -> void:
	_amihan.mp = _summon.mp_cost - 1
	assert_eq(_state.use(_amihan, _summon, _magellan).size(), 0)
	assert_eq(_amihan.mp, _summon.mp_cost - 1)
	assert_eq(_magellan.hp, MAGELLAN.max_hp)


func test_attack_restores_mp_up_to_the_maximum() -> void:
	_amihan.mp = 0
	_state.use(_amihan, _attack, _magellan)
	assert_eq(_amihan.mp, _attack.mp_gain)
	_amihan.mp = AMIHAN.max_mp - 1
	_state.use(_amihan, _attack, _magellan)
	assert_eq(_amihan.mp, AMIHAN.max_mp)


func test_physical_and_magic_use_different_stats() -> void:
	var tough: CombatantData = AMIHAN.duplicate() as CombatantData
	tough.defense = 1000
	var state: BattleState = BattleState.new([tough, MAGELLAN], RandomNumberGenerator.new())
	var physical: int = state.use(state.combatants[1], _slash, state.combatants[0])[0].damage
	var magic: int = state.use(state.combatants[1], _ultimate, state.combatants[0])[0].damage
	assert_lt(physical, 5)
	assert_gt(magic, 50)


func test_damage_never_goes_below_zero_hp() -> void:
	_magellan.hp = 3
	assert_eq(_state.use(_amihan, _attack, _magellan)[0].damage, 3)
	assert_eq(_magellan.hp, 0)
	assert_false(_magellan.is_alive())


func test_the_fallen_cannot_act_or_be_targeted() -> void:
	_magellan.hp = 0
	assert_eq(_state.use(_amihan, _attack, _magellan).size(), 0)
	assert_eq(_state.use(_magellan, _slash, _amihan).size(), 0)


func test_outcome() -> void:
	assert_eq(_state.outcome(), BattleState.Outcome.ONGOING)
	_magellan.hp = 0
	assert_eq(_state.outcome(), BattleState.Outcome.VICTORY)
	_amihan.hp = 0
	assert_eq(_state.outcome(), BattleState.Outcome.DEFEAT)


func test_same_seed_gives_the_same_battle() -> void:
	assert_eq(_play(7, true), _play(7, true))
	assert_ne(_play(7, true), _play(8, true))


func test_battle_is_winnable_but_not_by_attacking_only() -> void:
	var smart_wins: int = 0
	var careless_wins: int = 0
	var turns: int = 0
	for battle_seed: int in 100:
		var smart: Array[int] = _play(battle_seed, true)
		smart_wins += int(smart[0] == BattleState.Outcome.VICTORY)
		turns += smart[1]
		careless_wins += int(_play(battle_seed, false)[0] == BattleState.Outcome.VICTORY)
	gut.p(
		(
			"wins out of 100: %d using Summon in %d turns, %d without"
			% [smart_wins, turns / 100, careless_wins]
		)
	)
	assert_gt(smart_wins, 90)
	assert_lt(careless_wins, 40)


func _new_battle(battle_seed: int) -> BattleState:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = battle_seed
	return BattleState.new([AMIHAN, MAGELLAN], rng)


## Plays a whole battle. Returns the outcome, the turns taken and everyone's HP.
func _play(battle_seed: int, use_summon: bool) -> Array[int]:
	var state: BattleState = _new_battle(battle_seed)
	var turns: int = 0
	while state.outcome() == BattleState.Outcome.ONGOING and turns < 200:
		turns += 1
		var actor: Combatant = state.turn_order.advance()
		if not actor.data.is_hero:
			state.use(actor, state.choose_enemy_action(actor), state.choose_enemy_target(actor))
		elif use_summon and actor.can_use(_summon):
			state.use(actor, _summon, state.living(false)[0])
		else:
			state.use(actor, _attack, state.living(false)[0])
	var result: Array[int] = [state.outcome(), turns]
	for combatant: Combatant in state.combatants:
		result.append(combatant.hp)
	return result


func test_strong_hits_and_the_final_blow_are_heavy() -> void:
	assert_false(_state.use(_amihan, _attack, _magellan)[0].is_heavy())
	assert_true(_state.use(_amihan, _summon, _magellan)[0].is_heavy())
	_magellan.hp = 10
	var last: BattleState.Hit = _state.use(_amihan, _summon, _magellan)[0]
	assert_eq(last.damage, 10)
	assert_true(last.is_heavy(), "the final blow takes little HP but must sound heavy")
