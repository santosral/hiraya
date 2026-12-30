class_name BattleState
extends RefCounted
## The rules of a battle. Knows nothing about scenes, sounds or input.

enum Outcome { ONGOING, VICTORY, DEFEAT }

const BASE_DAMAGE: float = 40.0
## HP given back per point of magic.
const HEALING: float = 4.0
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
	## HP taken, or given back when it heals.
	var amount: int
	var is_healing: bool

	func _init(hit_target: Combatant, hit_amount: int, heals: bool = false) -> void:
		target = hit_target
		amount = hit_amount
		is_healing = heals

	## The blow that ends a fight is always heavy, however little HP was left to take.
	func is_heavy() -> bool:
		if is_healing:
			return false
		return not target.is_alive() or amount >= HEAVY_SHARE * target.data.max_hp


func _init(fighters: Array[CombatantData], rng: RandomNumberGenerator) -> void:
	_rng = rng
	for fighter: CombatantData in fighters:
		combatants.append(Combatant.new(fighter))
	_tell_apart()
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


## Everyone the user could aim an action at.
func targets_for(user: Combatant, action: BattleAction) -> Array[Combatant]:
	return living(user.data.is_hero == (action.kind == BattleAction.Kind.HEAL))


## Resolves an action. Returns no hits, and changes nothing, when it is not allowed.
func use(user: Combatant, action: BattleAction, target: Combatant) -> Array[Hit]:
	var hits: Array[Hit] = []
	var possible: Array[Combatant] = targets_for(user, action)
	if not user.is_alive() or not user.can_use(action):
		return hits
	if not action.hits_all and target not in possible:
		return hits
	user.pay_for(action)
	var chosen: Array[Combatant] = [target]
	for victim: Combatant in possible if action.hits_all else chosen:
		if action.kind == BattleAction.Kind.HEAL:
			hits.append(Hit.new(victim, victim.heal(_roll_healing(user, action)), true))
		else:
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
	var possible: Array[Combatant] = living(not user.data.is_hero)
	return possible[_rng.randi_range(0, possible.size() - 1)]


func _roll_damage(user: Combatant, action: BattleAction, target: Combatant) -> int:
	var is_magic: bool = action.kind == BattleAction.Kind.MAGIC
	var offense: float = user.data.magic if is_magic else user.data.attack
	var guard: float = target.data.spirit if is_magic else target.data.defense
	return maxi(1, roundi(BASE_DAMAGE * action.power * offense / guard * _roll()))


func _roll_healing(user: Combatant, action: BattleAction) -> int:
	return roundi(HEALING * action.power * user.data.magic * _roll())


func _roll() -> float:
	return _rng.randf_range(1.0 - DAMAGE_SPREAD, 1.0 + DAMAGE_SPREAD)


## Gives fighters of the same kind a letter each.
func _tell_apart() -> void:
	for data: CombatantData in combatants.map(
		func(one: Combatant) -> CombatantData: return one.data
	):
		var same: Array[Combatant] = combatants.filter(
			func(one: Combatant) -> bool: return one.data.display_name == data.display_name
		)
		if same.size() < 2:
			continue
		for index: int in same.size():
			var letter: String = char("A".unicode_at(0) + index)
			same[index].label = "%s %s" % [data.display_name, letter]
			same[index].key = StringName("%s_%s" % [same[index].data.id, letter.to_lower()])
