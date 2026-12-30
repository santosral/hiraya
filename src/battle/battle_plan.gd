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
var victory_line: String = "battle_victory"
var defeat_line: String = "battle_defeat"


func field() -> Node3D:
	return BattleField.new()


func moves(state: BattleState, hud: BattleHud, cast: BattleCast, camera: CameraRig) -> BattleMoves:
	return BattleMoves.new(state, hud, cast, camera)
