class_name BattleState
extends RefCounted
## The rules of a battle. Knows nothing about scenes, sounds or input.

enum Outcome { ONGOING, VICTORY, DEFEAT }

const BASE_DAMAGE: float = 40.0
const DAMAGE_SPREAD: float = 0.1
## A hit that takes this share of all HP is heavy.
const HEAVY_SHARE: float = 0.15

var combatants: Array[Combatant] = []
var turn_order: TurnOrder

var _rng: RandomNumberGenerator


## One target's share of an action.
class Hit:
	extends RefCounted
	var target: Combatant
	var damage: int

	func _init(hit_target: Combatant, hit_damage: int) -> void:
		target = hit_target
		damage = hit_damage

	## The blow that ends a fight is always heavy, however little HP was left to take.
	func is_heavy() -> bool:
		return not target.is_alive() or damage >= HEAVY_SHARE * target.data.max_hp


func _init(fighters: Array[CombatantData], rng: RandomNumberGenerator) -> void:
	_rng = rng
	for fighter: CombatantData in fighters:
		combatants.append(Combatant.new(fighter))
	turn_order = TurnOrder.new(combatants)


func outcome() -> Outcome:
	if living(true).is_empty():
		return Outcome.DEFEAT
	if living(false).is_empty():
		return Outcome.VICTORY
	return Outcome.ONGOING


func living(heroes: bool) -> Array[Combatant]:
	return combatants.filter(
		func(combatant: Combatant) -> bool:
			return combatant.is_alive() and combatant.data.is_hero == heroes
	)


## Everyone the user could aim at.
func targets_for(user: Combatant) -> Array[Combatant]:
	return living(not user.data.is_hero)


## Resolves an action. Returns no hits, and changes nothing, when it is not allowed.
func use(user: Combatant, action: BattleAction, target: Combatant) -> Array[Hit]:
	var hits: Array[Hit] = []
	var possible: Array[Combatant] = targets_for(user)
	if not user.is_alive() or not user.can_use(action):
		return hits
	if not action.hits_all and target not in possible:
		return hits
	user.pay_for(action)
	var chosen: Array[Combatant] = [target]
	for victim: Combatant in possible if action.hits_all else chosen:
		hits.append(Hit.new(victim, victim.take_damage(_roll_damage(user, action, victim))))
	return hits


func choose_enemy_action(user: Combatant) -> BattleAction:
	var usable: Array[BattleAction] = user.data.actions.filter(user.can_use)
	if usable.is_empty():
		return null
	var weights: PackedFloat32Array = []
	for action: BattleAction in usable:
		weights.append(action.weight)
	return usable[_rng.rand_weighted(weights)]


func choose_enemy_target(user: Combatant) -> Combatant:
	var possible: Array[Combatant] = targets_for(user)
	return possible[_rng.randi_range(0, possible.size() - 1)]


func _roll_damage(user: Combatant, action: BattleAction, target: Combatant) -> int:
	var is_magic: bool = action.kind == BattleAction.Kind.MAGIC
	var offense: float = user.data.magic if is_magic else user.data.attack
	var guard: float = target.data.spirit if is_magic else target.data.defense
	var roll: float = _rng.randf_range(1.0 - DAMAGE_SPREAD, 1.0 + DAMAGE_SPREAD)
	return maxi(1, roundi(BASE_DAMAGE * action.power * offense / guard * roll))
