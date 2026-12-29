class_name TondoStage
extends Node3D
## The beach and village of Tondo. The sea is on the left and behind, the houses on the right.

const SEA_LEVEL: float = -0.35
## Where the houses stand, and how big they are.
const HOUSES: Array[Vector4] = [
	Vector4(9.5, 0.0, -4.5, 1.0),
	Vector4(15.5, 0.0, -3.0, 1.15),
	Vector4(5.6, 0.0, -9.2, 0.95),
	Vector4(12.0, 0.0, -10.0, 1.7),
	Vector4(19.5, 0.0, -9.5, 1.1),
	Vector4(9.0, 0.0, -16.5, 1.1),
	Vector4(17.0, 0.0, -17.0, 1.2),
]
const PALMS: Array[Vector3] = [
	Vector3(-6.6, 0, -4.6),
	Vector3(2.4, 0, -7.2),
	Vector3(7.4, 0, -6.6),
	Vector3(13.2, 0, -6.4),
	Vector3(3.6, 0, -11.5),
	Vector3(18.0, 0, -5.8),
	Vector3(8.0, 0, -12.8),
	Vector3(14.5, 0, -14.0),
	Vector3(12.4, 0, 4.4),
]
const BOATS: Array[Vector3] = [Vector3(-4.6, 0.25, -3.8), Vector3(0.8, 0.35, -6.4)]
const TORCHES: Array[Vector3] = [Vector3(6.6, 0, -3.4), Vector3(12.4, 0, -3.6)]

var _weather: Weather
var _burning: Array[int] = []


func _init(weather: Weather) -> void:
	_weather = weather


func _ready() -> void:
	_weather.apply(self, 26.0, 95.0)
	_add_ground()
	var sea: MeshInstance3D = _weather.sea(true)
	sea.position = Vector3(-20.0, SEA_LEVEL, -60.0)
	add_child(sea)
	for spot: Vector4 in HOUSES:
		House.build(self, Vector3(spot.x, spot.y, spot.z), spot.w)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	for spot: Vector3 in PALMS:
		var palm: SpriteActor = SpriteActor.create("palm", rng.randf_range(0.85, 1.15))
		palm.position = spot
		palm.flip_h = rng.randf() < 0.5
		palm.frame = rng.randi_range(0, 5)
		add_child(palm)
	for spot: Vector3 in TORCHES:
		_add_torch(spot)
	for spot: Vector3 in BOATS:
		var boat: SpriteActor = SpriteActor.create("bangka", 1.1)
		boat.position = spot
		boat.flip_h = spot.x > 0.0
		add_child(boat)


## Where the sand meets the sea. Matches coast.gdshaderinc.
static func coast(z: float) -> float:
	return -9.5 + maxf(-z - 2.0, 0.0) * 1.1 + sin(z * 0.5) * 0.5


## Sets a house on fire. Houses that already burn are left alone.
func ignite(index: int) -> void:
	if index in _burning:
		return
	_burning.append(index)
	var spot: Vector4 = HOUSES[index]
	var fire: Node3D = Effects.fire(1.5 * spot.w, _burning.size() <= 4)
	fire.position = Vector3(spot.x - 0.4, 2.9 * spot.w, spot.z + 1.1 * spot.w)
	add_child(fire)


func ignite_all() -> void:
	for index: int in HOUSES.size():
		ignite(index)
	var ash: GPUParticles3D = Effects.embers(Vector3(16, 5, 9), 220, Vector3(0.35, 0.3, 0.0))
	ash.position = Vector3(0, 4, -2)
	add_child(ash)


func _add_ground() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(110, 70)
	plane.subdivide_width = 220
	plane.subdivide_depth = 140
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://src/world/ground.gdshader")
	material.set_shader_parameter("sand", preload("res://assets/textures/sand.png"))
	material.set_shader_parameter("grass", preload("res://assets/textures/grass.png"))
	plane.material = material
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.mesh = plane
	ground.position = Vector3(20.0, 0.0, -15.0)
	add_child(ground)


func _add_torch(at: Vector3) -> void:
	var wood: StandardMaterial3D = Scenery.surface("timber")
	Scenery.column(self, 0.07, 1.8, at + Vector3(0, 0.9, 0), wood, Vector3.ZERO)
	var flame: Node3D = Effects.fire(0.35, true)
	flame.position = at + Vector3(0, 1.85, 0)
	add_child(flame)
