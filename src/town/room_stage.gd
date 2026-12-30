class_name RoomStage
extends Node3D
## What the two rooms of Cainta look like. The front wall is left out, so that the player sees in.

const HEIGHT: float = 4.4
const WIDE: float = 4.7
const BACK: float = -2.3
const FRONT: float = 2.9
## The ground that things take up.
const FURNITURE: Dictionary[StringName, Array] = {
	&"guest_house":
	[Rect2(1.9, -2.0, 2.4, 2.9), Rect2(-1.6, -2.0, 1.7, 0.8), Rect2(-4.3, -2.0, 1.3, 0.9)],
	&"smithy":
	[Rect2(-1.6, -2.0, 2.0, 1.5), Rect2(0.0, -0.4, 0.9, 0.8), Rect2(2.6, -2.0, 1.7, 1.4)],
}

var _id: StringName


func _init(id: StringName) -> void:
	_id = id


func _ready() -> void:
	Weather.indoors().apply(self, 16.0, 40.0)
	_add_shell()
	_add_outside()
	if _id == &"smithy":
		_furnish_smithy()
	else:
		_furnish_guest_house()
	var motes: GPUParticles3D = Effects.motes(Vector3(4.0, 1.4, 1.8), 40)
	motes.position.y = 1.5
	add_child(motes)


## Floor, walls with an opening in the middle of the back, posts and beams.
func _add_shell() -> void:
	var wood: StandardMaterial3D = Scenery.surface("timber", Color(1.2, 1.05, 0.9))
	var wall: StandardMaterial3D = Scenery.surface("bamboo", Color(0.82, 0.68, 0.52))
	var middle: float = (BACK + FRONT) / 2.0
	var deep: float = FRONT - BACK
	var is_smithy: bool = _id == &"smithy"
	var floor_look: StandardMaterial3D = Scenery.surface("timber", Color(1.5, 1.3, 1.1))
	if is_smithy:
		floor_look = Scenery.surface("sand", Color(0.55, 0.43, 0.35))
	Scenery.block(self, Vector3(WIDE * 2.0, 0.2, deep), Vector3(0, -0.1, middle), floor_look)
	# The back wall around its opening.
	for side: float in [-1.0, 1.0]:
		Scenery.block(
			self, Vector3(WIDE - 1.1, HEIGHT, 0.12), _back(side * 2.9, HEIGHT / 2.0), wall
		)
		var post: Vector3 = _back(side * 1.1, HEIGHT / 2.0) + Vector3(0, 0, 0.06)
		Scenery.column(self, 0.11, HEIGHT, post, wood, Vector3.ZERO)
		for z: float in [BACK + 0.1, 0.4, FRONT - 0.1]:
			var corner: Vector3 = Vector3(side * (WIDE - 0.05), HEIGHT / 2.0, z)
			Scenery.column(self, 0.13, HEIGHT, corner, wood, Vector3.ZERO)
	Scenery.block(self, Vector3(2.2, 1.0, 0.12), _back(0, 0.5), wall)
	Scenery.block(self, Vector3(2.2, HEIGHT - 2.5, 0.12), _back(0, HEIGHT / 2.0 + 1.25), wall)
	Scenery.block(self, Vector3(2.5, 0.1, 0.34), _back(0, 1.02), wood)
	Scenery.block(self, Vector3(0.12, HEIGHT, deep), Vector3(WIDE, HEIGHT / 2.0, middle), wall)
	# The left wall leaves room for the door.
	Scenery.block(self, Vector3(0.12, HEIGHT, 2.3), Vector3(-WIDE, HEIGHT / 2.0, -1.15), wall)
	Scenery.block(self, Vector3(0.12, HEIGHT, 1.5), Vector3(-WIDE, HEIGHT / 2.0, 2.15), wall)
	Scenery.block(
		self, Vector3(0.12, HEIGHT - 2.3, 1.5), Vector3(-WIDE, HEIGHT / 2.0 + 1.15, 0.7), wall
	)
	# Only along the back wall, or a beam would cross the view.
	var beam: Vector3 = _back(0, 2.95) + Vector3(0, 0, 0.1)
	Scenery.column(self, 0.09, WIDE * 2.0, beam, wood, Vector3(0, 0, PI / 2.0))


func _back(x: float, y: float) -> Vector3:
	return Vector3(x, y, BACK)


## Green and sunlight behind the opening and the door.
func _add_outside() -> void:
	var grass: StandardMaterial3D = Scenery.surface("grass")
	Scenery.block(self, Vector3(50, 0.2, 40), Vector3(0, -1.1, -8.0), grass)
	for index: int in 9:
		var plant: SpriteActor = SpriteActor.create("bamboo" if index % 2 == 0 else "banana", 0.8)
		plant.position = Vector3(-7.0 + index * 1.7, -1.0, -5.6 - index % 3)
		plant.frame = index % 6
		add_child(plant)
	_add_beam(Vector3(0.3, 1.2, -1.2), Vector2(2.0, 3.6), 0.5)
	_add_beam(Vector3(-3.6, 1.2, 0.5), Vector2(1.6, 3.4), 0.9)
	for spot: Vector3 in [Vector3(0.0, 1.9, -1.5), Vector3(-3.9, 1.6, 0.9)]:
		var glow: OmniLight3D = OmniLight3D.new()
		glow.light_color = Color(1.0, 0.92, 0.75)
		glow.light_energy = 1.1
		glow.omni_range = 4.6
		glow.position = spot
		add_child(glow)


func _add_beam(at: Vector3, size: Vector2, lean: float) -> void:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = size
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://src/town/shaft.gdshader")
	material.set_shader_parameter("seed", lean * 5.0)
	material.set_shader_parameter("strength", 0.2)
	quad.material = material
	var beam: MeshInstance3D = MeshInstance3D.new()
	beam.mesh = quad
	beam.position = at
	beam.rotation.z = lean
	add_child(beam)


## Sleeping mats on a low platform, a table with bowls, jars, and cloth on the wall.
func _furnish_guest_house() -> void:
	var bamboo: StandardMaterial3D = Scenery.surface("bamboo", Color(0.95, 0.82, 0.62))
	var wood: StandardMaterial3D = Scenery.surface("timber")
	Scenery.block(self, Vector3(2.5, 0.3, 2.9), Vector3(3.15, 0.15, -0.55), bamboo)
	for index: int in 3:
		var z: float = -1.5 + index * 0.92
		var dye: Color = TownProps.DYES[index].lerp(Color(1.0, 0.92, 0.75), 0.45)
		Scenery.block(self, Vector3(2.0, 0.04, 0.76), Vector3(3.15, 0.33, z), _cloth(dye))
		var pillow: Vector3 = Vector3(3.95, 0.42, z)
		Scenery.block(
			self, Vector3(0.34, 0.16, 0.6), pillow, TownProps.plain(Color(0.85, 0.78, 0.66))
		)
	Scenery.block(self, Vector3(1.5, 0.08, 0.7), Vector3(-0.75, 0.42, -1.6), wood)
	for x: float in [-1.35, -0.15]:
		Scenery.block(self, Vector3(0.1, 0.4, 0.6), Vector3(x, 0.2, -1.6), wood)
	for index: int in 3:
		var bowl: Vector3 = Vector3(-1.2 + index * 0.45, 0.52, -1.55 + 0.1 * (index % 2))
		Scenery.column(self, 0.13, 0.12, bowl, TownProps.plain(TownProps.CLAY), Vector3.ZERO)
		var rice: StandardMaterial3D = TownProps.plain(Color(0.95, 0.93, 0.86))
		Scenery.column(self, 0.1, 0.05, bowl + Vector3(0, 0.07, 0), rice, Vector3.ZERO)
	TownProps.jar(self, Vector3(-4.0, 0, -1.6), 1.25)
	TownProps.jar(self, Vector3(-3.4, 0, -1.7), 0.8)
	for index: int in 2:
		var at: Vector3 = _back(-3.4 + index * 0.95, 1.95) + Vector3(0, 0, 0.09)
		TownProps.cloth(self, at, Vector2(0.75, 1.3), TownProps.DYES[index + 1])
	TownProps.cloth(
		self, _back(2.9, 2.0) + Vector3(0, 0, 0.09), Vector2(1.9, 0.9), TownProps.DYES[0]
	)
	_add_lamp(Vector3(1.6, 1.25, -2.0))


func _cloth(dye: Color) -> StandardMaterial3D:
	return Scenery.surface("weave", dye)


## A clay lamp on the ledge.
func _add_lamp(at: Vector3) -> void:
	Scenery.column(self, 0.12, 0.1, at, TownProps.plain(TownProps.CLAY), Vector3.ZERO)
	Scenery.block(
		self, Vector3(0.5, 0.06, 0.4), at - Vector3(0, 0.08, 0), Scenery.surface("timber")
	)
	var flame: Node3D = Effects.fire(0.07, true)
	flame.position = at + Vector3(0, 0.08, 0)
	add_child(flame)


## The hearth and its pumps, the anvil, water to cool the iron, and finished blades.
func _furnish_smithy() -> void:
	var wood: StandardMaterial3D = Scenery.surface("timber")
	Forge.hearth(self, Vector3(-0.6, 0, -1.2))
	Forge.anvil(self, Vector3(0.45, 0, 0.0))
	var sparks: GPUParticles3D = Effects.embers(Vector3(0.4, 0.1, 0.3), 16, Vector3(0.1, 0.6, 0.1))
	sparks.position = Vector3(-0.6, 0.6, -1.2)
	add_child(sparks)
	Scenery.block(self, Vector3(1.5, 0.45, 0.6), Vector3(3.4, 0.22, -1.1), wood)
	var water: StandardMaterial3D = TownProps.metal(Color(0.25, 0.48, 0.52))
	Scenery.block(self, Vector3(1.3, 0.02, 0.42), Vector3(3.4, 0.45, -1.1), water)
	Scenery.block(self, Vector3(2.4, 0.1, 0.1), _back(2.9, 2.35) + Vector3(0, 0, 0.12), wood)
	var steel: StandardMaterial3D = TownProps.metal(Color(0.62, 0.66, 0.72))
	for index: int in 5:
		var at: Vector3 = _back(2.0 + index * 0.45, 1.8) + Vector3(0, 0, 0.12)
		Scenery.block(self, Vector3(0.12 - 0.01 * index, 0.8, 0.03), at, steel)
		Scenery.block(self, Vector3(0.08, 0.26, 0.05), at + Vector3(0, 0.48, 0), wood)
	for index: int in 9:
		var coal: Vector3 = Vector3(-3.2 + 0.24 * (index % 4), 0.1 + 0.14 * (index / 4), -1.7)
		var black: StandardMaterial3D = TownProps.plain(Color(0.13, 0.12, 0.15))
		Scenery.block(self, Vector3.ONE * 0.22, coal, black, Vector3(index, index * 2.0, 0.4))
