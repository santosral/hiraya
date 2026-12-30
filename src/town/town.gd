class_name Town
extends Stroll
## Cainta. Nobody attacks here, because only the road knows about encounters.

## Amihan speaks to the leader for the first time.
signal leader_met

const TALKS: Array[Talk] = [
	preload("res://data/talks/cainta_guard.tres"),
	preload("res://data/talks/cainta_gardener.tres"),
	preload("res://data/talks/cainta_fisher.tres"),
	preload("res://data/talks/cainta_weaver.tres"),
	preload("res://data/talks/cainta_child.tres"),
]

const LEAVES: Array[float] = [-23.6, -18.4, -12.6, -6.4, 6.2, 12.0, 18.2, 24.2]
## How far in front of the camera they stay, so that they never cover anybody.
const LEAF_GAP: float = 3.4

const LEADER: Talk = preload("res://data/talks/cainta_datu.tres")

## Out of focus, between the camera and the street.
var leaves: Array[SpriteActor] = []

var _visit: Visit


func _init(camera: CameraRig, visit: Visit) -> void:
	super(camera, "Cainta")
	_visit = visit


func _ready() -> void:
	add_child(TownStage.new())
	talks.assign(TALKS + [LEADER])
	doors = TownMap.doors()
	var walls: Walls = Walls.new()
	for block: Rect2 in TownMap.blocks():
		walls.add(block)
	for x: float in LEAVES:
		var leaf: SpriteActor = SpriteActor.create("banana", 1.5)
		leaf.position = Vector3(x, 0.0, 0.0)
		leaf.modulate = Color(0.42, 0.5, 0.48)
		leaves.append(leaf)
		add_child(leaf)
	_settle(walls, _visit.at, _visit.kaito_at)
	if _visit.is_new:
		hud.introduce()
	else:
		hud.hide_introduction()
	_visit.is_new = false
	Audio.play_music("cainta", 1.5)
	Audio.play_ambience("river", -4.0)


func _physics_process(_delta: float) -> void:
	_visit.at = walker.position
	walker.ground = TownMap.ground_at(Vector2(walker.position.x, walker.position.z))
	_visit.kaito_at = follower.position


func _begin_talk(talk: Talk) -> void:
	if talk != LEADER or _visit.has_met_leader:
		super(talk)
		return
	_visit.has_met_leader = true
	_leave()
	leader_met.emit()


func _aim() -> void:
	_camera.cut(TownCamera.position_for(_seen), TownCamera.target_for(_seen), TownCamera.VIEW)
	for leaf: SpriteActor in leaves:
		leaf.position.z = TownCamera.position_for(_seen).z - LEAF_GAP
		leaf.position.y = remap(_seen.z, TownMap.FAR, TownMap.NEAR, 0.95, 0.42)
