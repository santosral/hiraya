class_name Encounters
extends RefCounted
## Decides when knights attack on the road, and how many. The distance walked counts, not time.

const PARTY: Array[CombatantData] = [
	preload("res://data/combatants/amihan_road.tres"),
	preload("res://data/combatants/kaito.tres"),
]
const KNIGHTS: Array[CombatantData] = [
	preload("res://data/combatants/knight_sword.tres"),
	preload("res://data/combatants/knight_gun.tres"),
]
## The next battle starts after a walk between these two.
const NEAREST: float = 20.0
const FURTHEST: float = 32.0
const PAIR_CHANCE: float = 0.6

## Who attacks in the current battle.
var roster: Array[CombatantData] = []

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _left: float
var _battles: int = 0


func _init(encounter_seed: int) -> void:
	_rng.seed = encounter_seed
	_left = _rng.randf_range(NEAREST, FURTHEST)


## Counts a walk. Returns whether a battle starts now, which waits until it is allowed.
func walk(distance: float, is_allowed: bool) -> bool:
	_left -= distance
	if _left > 0.0 or not is_allowed:
		return false
	_left = _rng.randf_range(NEAREST, FURTHEST)
	_battles += 1
	roster.clear()
	# The first battle teaches, so it has a single knight.
	var count: int = 2 if _battles > 1 and _rng.randf() < PAIR_CHANCE else 1
	for index: int in count:
		roster.append(KNIGHTS[_rng.randi_range(0, KNIGHTS.size() - 1)])
	return true
