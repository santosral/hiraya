class_name Palisade
extends RefCounted
## The wall of Cainta: palm trunks with earth behind them, as Morga describes for Manila.

const LOG: float = 0.21
const HEIGHT: float = 3.1
const EARTH: Color = Color(0.62, 0.48, 0.36)


## A straight piece of wall between two points on the ground.
static func wall(parent: Node3D, from: Vector3, to: Vector3) -> void:
	var length: float = from.distance_to(to)
	var way: Vector3 = (to - from) / length
	var root: Node3D = Node3D.new()
	root.position = (from + to) / 2.0
	root.rotation.y = -atan2(way.z, way.x)
	parent.add_child(root)
	var earth: StandardMaterial3D = Scenery.surface("sand", EARTH)
	Scenery.block(root, Vector3(length, HEIGHT * 0.72, 0.9), Vector3(0, HEIGHT * 0.36, 0), earth)
	var spots: Array[Transform3D] = []
	for side: float in [-0.5, 0.5]:
		for index: int in int(length / (2.0 * LOG)):
			var tall: float = 0.94 + 0.05 * (index * 7 % 4)
			var at: Vector3 = Vector3(
				(index + 0.5) * 2.0 * LOG - length / 2.0, HEIGHT * tall / 2.0, side
			)
			spots.append(Transform3D(Basis.from_scale(Vector3(1.0, tall, 1.0)), at))
	_logs(root, spots)
	var rope: StandardMaterial3D = Scenery.surface("nipa", Color(0.8, 0.7, 0.55))
	for y: float in [0.8, 2.1]:
		Scenery.block(root, Vector3(length, 0.12, 1.5), Vector3(0, y, 0), rope)


## Two towers of trunks with a closed gate between them, facing +z.
static func gate(parent: Node3D, at: Vector3, turn: float = 0.0) -> void:
	var root: Node3D = Node3D.new()
	root.position = at
	root.rotation.y = turn
	parent.add_child(root)
	var wood: StandardMaterial3D = Scenery.surface("timber")
	var bamboo: StandardMaterial3D = Scenery.surface("bamboo", Color(0.8, 0.7, 0.55))
	for side: float in [-1.0, 1.0]:
		for corner: Vector2 in [Vector2(-0.6, 0.6), Vector2(0.6, 0.6), Vector2(0.6, -0.6)]:
			var foot: Vector3 = Vector3(side * 2.1 + corner.x, 2.3, corner.y)
			Scenery.column(root, 0.26, 4.6, foot, wood, Vector3.ZERO)
		Scenery.block(root, Vector3(1.3, 3.6, 1.1), Vector3(side * 2.1, 1.8, 0), bamboo)
		Scenery.block(root, Vector3(1.7, 0.14, 1.7), Vector3(side * 2.1, 3.7, 0), wood)
		House.hip_roof(root, 1.5, 1.1, Vector3(side * 2.1, 5.1, 0), Scenery.surface("nipa"))
		Scenery.block(root, Vector3(1.38, 3.0, 0.14), Vector3(side * 0.7, 1.5, 0.1), bamboo)
		for y: float in [0.5, 1.5, 2.5]:
			Scenery.block(root, Vector3(1.34, 0.16, 0.14), Vector3(side * 0.7, y, 0.2), wood)
	Scenery.block(root, Vector3(3.2, 0.4, 0.6), Vector3(0, 3.3, 0), wood)


static func _logs(root: Node3D, spots: Array[Transform3D]) -> void:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.bottom_radius = LOG
	mesh.top_radius = LOG * 0.82
	mesh.height = HEIGHT
	mesh.radial_segments = 8
	mesh.material = Scenery.surface("timber", Color(1.15, 1.05, 0.95))
	var many: MultiMesh = MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = spots.size()
	for index: int in spots.size():
		many.set_instance_transform(index, spots[index])
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = many
	root.add_child(instance)
