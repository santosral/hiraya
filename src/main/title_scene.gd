class_name TitleScene
extends Node3D
## The backdrop of the title screen: Langit gliding over the sea at sunrise.

var _dragon: SpriteActor
var _time: float = 0.0


func _init(camera: CameraRig) -> void:
	camera.cut(Vector3(0.0, 4.2, 22.0), Vector3(0.0, 5.2, 0.0), 38.0)


func _ready() -> void:
	add_child(SeaStage.new(Weather.dawn(), -3.0))
	_dragon = SpriteActor.create("langit_ride")
	add_child(_dragon)


func _process(delta: float) -> void:
	_time += delta
	_dragon.position = Vector3(8.0 + sin(_time * 0.4), 3.0 + sin(_time * 1.3) * 0.35, 0.0)
