class_name SeaStage
extends Node3D
## The open sea. The water streams past, so ships seem to be under way.

const CLOUDS: int = 9

var _weather: Weather
var _speed: float
var _clouds: Array[SpriteActor] = []


## A speed above zero sails right, one below zero flies left.
func _init(weather: Weather, speed: float) -> void:
	_weather = weather
	_speed = speed


func _ready() -> void:
	_weather.apply(self, 40.0, 130.0)
	var sea: MeshInstance3D = _weather.sea(false, Vector2(_speed, 0.0))
	sea.position = Vector3(0, 0, -60)
	add_child(sea)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	for index: int in CLOUDS:
		var cloud: SpriteActor = SpriteActor.create("cloud_%d" % (index % 3), 7.0)
		cloud.shaded = false
		cloud.modulate = _weather.horizon.lerp(_weather.middle, rng.randf_range(0.3, 0.8))
		cloud.position = Vector3(-70.0 + index * 17.0, rng.randf_range(11.0, 26.0), -85.0)
		add_child(cloud)
		_clouds.append(cloud)


func _process(delta: float) -> void:
	for cloud: SpriteActor in _clouds:
		cloud.position.x = wrapf(cloud.position.x - _speed * 0.18 * delta, -78.0, 78.0)
