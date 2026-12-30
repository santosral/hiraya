class_name Road
extends Stroll
## The walk from the camp to Cainta. The only place where knights attack.

signal arrived
## Knights attack. Journey knows who and where.
signal ambushed

const TALKS: Array[Talk] = [
	preload("res://data/talks/farmer.tres"),
	preload("res://data/talks/weaver.tres"),
	preload("res://data/talks/warrior.tres"),
	preload("res://data/talks/girl.tres"),
]

var _journey: Journey


func _init(camera: CameraRig, journey: Journey) -> void:
	super(camera, "The road to Cainta")
	_journey = journey
	talks = TALKS
	doors = [Door.new(&"gate", RoadMap.GATE, "Enter Cainta")]


func _ready() -> void:
	add_child(RoadStage.new())
	_settle(RoadWalls.new(), _journey.at, _journey.kaito_at)
	if not _journey.has_left_camp():
		hud.introduce()
	else:
		hud.hide_introduction()
	door_used.connect(func(_gate: Door) -> void: arrived.emit())
	Audio.play_music("tondo", 1.0, true)
	Audio.play_ambience("river", -5.0)


func _physics_process(_delta: float) -> void:
	var walked: float = _journey.at.distance_to(walker.position)
	_journey.at = walker.position
	_journey.kaito_at = follower.position
	walker.ground = RoadMap.ground_at(Vector2(walker.position.x, walker.position.z))
	if _is_leaving or not walker.is_free:
		return
	# Not where somebody can be talked to, and not at the gate.
	if _journey.encounters.walk(walked, _prompt().is_empty()):
		_leave()
		ambushed.emit()


func _aim() -> void:
	_camera.cut(RoadCamera.position_for(_seen), RoadCamera.target_for(_seen), RoadCamera.VIEW)
