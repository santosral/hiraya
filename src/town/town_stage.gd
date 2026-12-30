class_name TownStage
extends Node3D
## Cainta on a clear morning: what the player sees. TownMap says where everything is.

const WATER: float = -0.46
## The wall stands well behind the houses, and the bamboo behind the wall.
const WALL_Z: float = -14.0
const SIDE_X: float = 27.9
## Houses that only stand in the background: x, z and size.
const FAR_HOUSES: Array[Vector3] = [
	Vector3(-24.5, -10.6, 1.0),
	Vector3(-17.4, -11.0, 1.1),
	Vector3(-9.4, -10.4, 0.95),
	Vector3(8.6, -10.6, 1.05),
	Vector3(15.6, -11.0, 0.95),
	Vector3(25.6, -10.4, 1.0),
]
const BOATS: Array[Vector3] = [
	Vector3(1.2, WATER - 0.2, -4.6),
	Vector3(-0.6, WATER - 0.2, -8.6),
	Vector3(1.4, WATER - 0.2, 4.6)
]
const BANANAS: Array[Vector3] = [
	Vector3(-19.0, 0, -7.4),
	Vector3(-11.8, 0, -7.6),
	Vector3(-6.4, 0, -7.2),
	Vector3(6.4, 0, -7.4),
	Vector3(17.4, 0, -7.6),
	Vector3(24.6, 0, -7.2),
]
## Plants between the camera and the street, out of focus.
const NEAR_PLANTS: Array[Vector3] = [
	Vector3(-19.6, 0, 6.6), Vector3(-6.0, 0, 7.2), Vector3(6.1, 0, 7.4), Vector3(18.4, 0, 6.6)
]
const FERNS: Array[Vector3] = [
	Vector3(-23.4, 0, -4.6),
	Vector3(-17.0, 0, -4.6),
	Vector3(-10.9, 0, -3.4),
	Vector3(-5.6, 0, -2.2),
	Vector3(-5.5, 0, 3.6),
	Vector3(5.5, 0, -2.6),
	Vector3(5.4, 0, 3.4),
	Vector3(10.0, 0, -5.4),
	Vector3(16.7, 0, -4.8),
	Vector3(23.9, 0, -4.2),
]
const HENS: Array[Vector3] = [
	Vector3(9.0, 0, 3.3), Vector3(11.4, 0, 3.0), Vector3(8.3, 0, 2.5), Vector3(-19.2, 0, -2.4)
]
const SHAFTS: Array[Vector3] = [
	Vector3(-16.0, 3.2, -6.4),
	Vector3(-3.0, 3.2, -7.4),
	Vector3(9.8, 3.2, -6.6),
	Vector3(23, 3.2, -6.8)
]


func _ready() -> void:
	Weather.clear().apply(self, 24.0, 70.0)
	_add_ground()
	_add_river()
	TownProps.deck(self, TownMap.BRIDGE, true)
	TownProps.deck(self, TownMap.LANDING, false)
	_add_wall()
	_add_bamboo()
	for house: Vector3 in TownMap.HOUSES + FAR_HOUSES:
		House.build(self, Vector3(house.x, 0.0, house.y), house.z)
	Forge.shed(self, Vector3(TownMap.SMITHY.x, 0.0, TownMap.SMITHY.y))
	_add_props()
	_add_plants()
	_add_light()


func _add_ground() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(84, 64)
	plane.subdivide_width = 336
	plane.subdivide_depth = 128
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://src/town/town_ground.gdshader")
	material.set_shader_parameter("dirt", preload("res://assets/textures/sand.png"))
	material.set_shader_parameter("grass", preload("res://assets/textures/grass.png"))
	_add_plane(plane, material, Vector3(0, 0, -16))


func _add_river() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(TownMap.RIVER.size.x + 1.0, 64.0)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://src/town/town_water.gdshader")
	_add_plane(plane, material, Vector3(0, WATER, -16))


func _add_plane(plane: PrimitiveMesh, material: Material, at: Vector3) -> void:
	plane.material = material
	var mesh: MeshInstance3D = MeshInstance3D.new()
	mesh.mesh = plane
	mesh.position = at
	add_child(mesh)


## The river leaves through a gap in the wall.
func _add_wall() -> void:
	for side: float in [-1.0, 1.0]:
		var corner: Vector3 = Vector3(side * SIDE_X, 0, WALL_Z)
		Palisade.wall(self, Vector3(side * 5.4, 0, WALL_Z), corner)
		if side < 0.0:
			Palisade.wall(self, corner, Vector3(-SIDE_X, 0, TownMap.ARRIVAL.z - 2.9))
			Palisade.gate(self, Vector3(-SIDE_X, 0, TownMap.ARRIVAL.z), PI / 2.0)
			Palisade.wall(
				self, Vector3(-SIDE_X, 0, TownMap.ARRIVAL.z + 2.9), Vector3(-SIDE_X, 0, 12)
			)
		else:
			Palisade.wall(self, corner, Vector3(SIDE_X, 0, 12))


## Morning mist hides where the thicket ends.
func _add_bamboo() -> void:
	for index: int in 44:
		var x: float = -34.0 + index * 1.6
		for row: int in 2:
			var z: float = WALL_Z - 1.8 - row * 2.2 - 0.8 * sin(index * 2.0)
			if absf(x) > 6.0 or row == 1 and absf(x) > 4.6:
				_add_plant("bamboo", Vector3(x + row * 0.8, 0, z), 0.9 + 0.1 * (index % 3), index)
	for index: int in 9:
		for side: float in [-1.0, 1.0]:
			var at: Vector3 = Vector3(
				side * (SIDE_X + 1.6 + index % 2), 0, WALL_Z + 1.0 + index * 2.4
			)
			_add_plant("bamboo", at, 0.95, index)
	# Two clumps inside the wall, on the river banks.
	for at: Vector3 in [Vector3(-6.4, 0, -11.6), Vector3(6.2, 0, -11.8)]:
		_add_plant("bamboo", at, 0.85, 3)


func _add_props() -> void:
	for spot: Vector3 in TownMap.CANNONS:
		TownProps.cannon(self, spot, 0.35 if spot.x < 0.0 else PI - 0.35)
	TownProps.fish_rack(self, TownMap.RACKS)
	TownProps.loom(self, TownMap.LOOM)
	for bed: Rect2 in TownMap.GARDENS:
		TownProps.garden(self, bed)
	for spot: Vector3 in TownMap.JARS:
		TownProps.jars(self, spot)
	TownProps.gong(self, Vector3(TownMap.HALL.x + 2.4, 0, TownMap.HALL.y + 2.4))
	TownProps.line(self, Vector3(-23.0, 0, -8.0), 3.4)
	for boat: Vector3 in BOATS:
		var bangka: SpriteActor = SpriteActor.create("bangka", 0.72)
		bangka.position = boat
		bangka.flip_h = boat.x < 0.0
		add_child(bangka)


func _add_plants() -> void:
	for spot: Vector3 in TownMap.PALMS:
		_add_plant("palm", spot, 1.0, int(spot.x))
	for spot: Vector3 in BANANAS:
		_add_plant("banana", spot, 1.15, int(spot.x))
	for spot: Vector3 in NEAR_PLANTS:
		_add_plant("banana", spot, 1.5, int(spot.x))
	for spot: Vector3 in FERNS:
		_add_plant("fern", spot, 1.0, int(spot.x))
	for spot: Vector3 in HENS:
		_add_plant("hen", spot, 1.0, int(spot.x * 3.0))


func _add_plant(sprite: String, at: Vector3, size: float, index: int) -> void:
	var plant: SpriteActor = SpriteActor.create(sprite, size)
	plant.position = at
	plant.flip_h = index % 2 == 0
	plant.frame = absi(index) % 6
	add_child(plant)


func _add_light() -> void:
	for index: int in SHAFTS.size():
		var quad: QuadMesh = QuadMesh.new()
		quad.size = Vector2(5.0, 9.0)
		var material: ShaderMaterial = ShaderMaterial.new()
		material.shader = preload("res://src/town/shaft.gdshader")
		material.set_shader_parameter("seed", index * 1.7)
		quad.material = material
		var beam: MeshInstance3D = MeshInstance3D.new()
		beam.mesh = quad
		beam.position = SHAFTS[index]
		beam.rotation.z = -0.55
		add_child(beam)
	var motes: GPUParticles3D = Effects.motes(Vector3(28, 3, 7), 90)
	motes.position = Vector3(0, 2.4, 0)
	add_child(motes)
