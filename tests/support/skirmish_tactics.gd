class_name SkirmishTactics
extends RefCounted
## How a sensible player fights the knights: heal in time, gang up, and use the strong moves.

const HURT: float = 0.4


## Returns an action and its target.
static func choose(state: BattleState, actor: Combatant) -> Array:
	var foes: Array[Combatant] = state.living(false)
	foes.sort_custom(func(a: Combatant, b: Combatant) -> bool: return a.hp < b.hp)
	for action: BattleAction in actor.data.actions:
		if action.kind == BattleAction.Kind.HEAL and actor.can_use(action):
			for ally: Combatant in state.living(true):
				if ally.hp_share() < HURT:
					return [action, ally]
	var best: BattleAction = actor.data.actions[0]
	for action: BattleAction in actor.data.actions:
		var is_attack: bool = action.kind != BattleAction.Kind.HEAL
		if is_attack and actor.can_use(action) and action.power > best.power:
			best = action
	return [best, null if best.hits_all else foes[0]]
