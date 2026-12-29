class_name TurnOrder
extends RefCounted
## Decides who acts next. Faster fighters wait less between turns.

var _combatants: Array[Combatant] = []


func _init(combatants: Array[Combatant]) -> void:
	_combatants = combatants


## Moves time forward to the next turn and returns whose turn it is.
func advance() -> Combatant:
	var next: Combatant = _soonest(_living(), _current_delays())
	if next == null:
		return null
	var elapsed: float = next.delay
	for combatant: Combatant in _living():
		combatant.delay -= elapsed
	next.delay = next.turn_length()
	return next


## The next turns in order, without changing anything.
func preview(count: int) -> Array[Combatant]:
	var result: Array[Combatant] = []
	var living: Array[Combatant] = _living()
	var delays: Dictionary[Combatant, float] = _current_delays()
	if living.is_empty():
		return result
	while result.size() < count:
		var next: Combatant = _soonest(living, delays)
		result.append(next)
		delays[next] += next.turn_length()
	return result


func _living() -> Array[Combatant]:
	return _combatants.filter(func(combatant: Combatant) -> bool: return combatant.is_alive())


func _current_delays() -> Dictionary[Combatant, float]:
	var delays: Dictionary[Combatant, float] = {}
	for combatant: Combatant in _combatants:
		delays[combatant] = combatant.delay
	return delays


## On a tie, the fighter listed first goes first.
func _soonest(living: Array[Combatant], delays: Dictionary[Combatant, float]) -> Combatant:
	var best: Combatant = null
	for combatant: Combatant in living:
		if best == null or delays[combatant] < delays[best] - 0.0001:
			best = combatant
	return best
