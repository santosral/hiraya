class_name Town
extends Stroll
## Cainta. Nobody attacks here, because only the road knows about encounters.

const TALKS: Array[Talk] = [
	preload("res://data/talks/cainta_guard.tres"),
	preload("res://data/talks/cainta_gardener.tres"),
	preload("res://data/talks/cainta_fisher.tres"),
	preload("res://data/talks/cainta_weaver.tres"),
	preload("res://data/talks/cainta_child.tres"),
]

var _visit: Visit


func _init(camera: CameraRig, visit: Visit) -> void:
	super(camera, "Cainta")
	_visit = visit


func _ready() -> void:
	add_child(TownStage.new())
	talks = TALKS
	doors = TownMap.doors()
	var walls: Walls = Walls.new()
	for block: Rect2 in TownMap.blocks():
		walls.add(block)
	_settle(walls, _visit.at, _visit.kaito_at)
	if _visit.is_new:
		hud.introduce()
	else:
		hud.hide_introduction()
	_visit.is_new = false


func _physics_process(_delta: float) -> void:
	_visit.at = walker.position
	_visit.kaito_at = follower.position


func _aim() -> void:
	_camera.cut(TownCamera.position_for(_seen), TownCamera.target_for(_seen), TownCamera.VIEW)
