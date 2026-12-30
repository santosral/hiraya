class_name SkirmishPlan
extends BattlePlan
## Knights stop Amihan and Kaito somewhere on the road.

const PARTY_SPOTS: Array[Vector3] = [Vector3(5.0, 0.0, 1.0), Vector3(3.2, 0.0, 2.7)]
const ONE_KNIGHT: Array[Vector3] = [Vector3(-2.6, 0.0, 1.9)]
const TWO_KNIGHTS: Array[Vector3] = [Vector3(-1.5, 0.0, 0.8), Vector3(-4.0, 0.0, 2.6)]

var _along: float


## `along` is the part of the road where it happens.
func _init(knights: Array[CombatantData], along: float) -> void:
	_along = along
	fighters = Encounters.PARTY.duplicate()
	fighters.append_array(knights)
	spots = PARTY_SPOTS.duplicate()
	spots.append_array(ONE_KNIGHT if knights.size() == 1 else TWO_KNIGHTS)
	music = "assault"
	fierce_music = ""
	ambience = "river"
	victory_line = "skirmish_victory"
	defeat_line = "skirmish_defeat"


func field() -> Node3D:
	return RoadStage.new(_along, true)


func moves(state: BattleState, hud: BattleHud, cast: BattleCast, camera: CameraRig) -> BattleMoves:
	return SkirmishMoves.new(state, hud, cast, camera)
