class_name BattlePlan
extends RefCounted
## What makes one battle different from another. This one is the duel with Magellan.

var fighters: Array[CombatantData] = BattleCast.DUELISTS
## Where they stand, in the same order.
var spots: Array[Vector3] = [BattleCast.AMIHAN_AT, BattleCast.MAGELLAN_AT]
var music: String = "battle"
## Plays when an enemy has little HP left. Empty for none.
var fierce_music: String = "battle_fierce"
var ambience: String = "shore_fire"


func field() -> Node3D:
	return BattleField.new()


## What is said at the end.
func last_line(won: bool, _survivors: Array[Combatant]) -> String:
	return "battle_victory" if won else "battle_defeat"


func moves(state: BattleState, hud: BattleHud, cast: BattleCast, camera: CameraRig) -> BattleMoves:
	return BattleMoves.new(state, hud, cast, camera)
