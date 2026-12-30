class_name Combatant
extends RefCounted
## A fighter during a battle.

var data: CombatantData
var hp: int
var mp: int
## Time left until this fighter's next turn.
var delay: float


func _init(combatant_data: CombatantData) -> void:
	data = combatant_data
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
	return mp >= action.mp_cost


## Returns the damage really taken, which is never more than the HP left.
func take_damage(amount: int) -> int:
	var taken: int = clampi(amount, 0, hp)
	hp -= taken
	return taken


func pay_for(action: BattleAction) -> void:
	mp = clampi(mp - action.mp_cost + action.mp_gain, 0, data.max_mp)
