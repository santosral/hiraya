class_name Combatant
extends RefCounted
## A fighter during a battle.

var data: CombatantData
## Tells fighters apart, also two of the same kind.
var key: StringName
var label: String
var hp: int
var mp: int
## Time left until this fighter's next turn.
var delay: float

var _used: Dictionary[BattleAction, int] = {}


func _init(combatant_data: CombatantData) -> void:
	data = combatant_data
	key = data.id
	label = data.display_name
	hp = data.max_hp
	mp = data.max_mp
	delay = turn_length()


func is_alive() -> bool:
	return hp > 0


func hp_share() -> float:
	return float(hp) / data.max_hp


func turn_length() -> float:
	return 100.0 / data.speed


func can_use(action: BattleAction) -> bool:
	var is_spent: bool = action.uses > 0 and _used.get(action, 0) >= action.uses
	return mp >= action.mp_cost and not is_spent


## Returns the damage really taken, which is never more than the HP left.
func take_damage(amount: int) -> int:
	var taken: int = clampi(amount, 0, hp)
	hp -= taken
	return taken


## Returns the HP really gained.
func heal(amount: int) -> int:
	var gained: int = clampi(amount, 0, data.max_hp - hp)
	hp += gained
	return gained


func pay_for(action: BattleAction) -> void:
	_used[action] = _used.get(action, 0) + 1
	mp = clampi(mp - action.mp_cost + action.mp_gain, 0, data.max_mp)
