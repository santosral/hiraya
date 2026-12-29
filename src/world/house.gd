class_name House
extends RefCounted
## Bahay kubo: a bamboo house on stilts under a steep roof of nipa palm.

const FLOOR: float = 1.15


static func build(parent: Node3D, at: Vector3, size: float) -> void:
	var root: Node3D = Node3D.new()
	root.position = at
	root.scale = Vector3.ONE * size
	parent.add_child(root)
	var posts: StandardMaterial3D = Scenery.surface("timber")
	var walls: StandardMaterial3D = Scenery.surface("bamboo", Color(0.86, 0.74, 0.6))
	var thatch: StandardMaterial3D = Scenery.surface("nipa")
	for x: float in [-1.5, 0.0, 1.5]:
		for z: float in [-1.1, 1.1]:
			Scenery.column(root, 0.11, 1.2, Vector3(x, 0.6, z), posts, Vector3.ZERO)
	Scenery.block(root, Vector3(3.9, 0.14, 3.0), Vector3(0, FLOOR, 0), posts)
	Scenery.block(root, Vector3(3.3, 1.5, 2.3), Vector3(0, FLOOR + 0.8, 0), walls)
	_opening(root, Vector3(-0.85, FLOOR + 0.78, 1.17), Vector3(0.75, 1.2, 0.06), posts)
	_opening(root, Vector3(0.75, FLOOR + 0.95, 1.17), Vector3(0.9, 0.6, 0.06), posts)
	# A propped shutter over the window.
	Scenery.block(
		root, Vector3(1.0, 0.05, 0.6), Vector3(0.75, 2.45, 1.4), thatch, Vector3(0.5, 0, 0)
	)
	_hip_roof(root, 2.75, 1.7, Vector3(0, FLOOR + 2.25, 0), thatch)
	_hip_roof(root, 1.0, 0.7, Vector3(0, FLOOR + 3.05, 0), thatch)
	# Crossed ridge ends.
	for tilt: float in [-0.7, 0.7]:
		Scenery.block(
			root, Vector3(0.08, 0.9, 0.08), Vector3(0, FLOOR + 3.5, 0.0), posts, Vector3(0, 0, tilt)
		)
	for step: int in 4:
		Scenery.block(
			root,
			Vector3(0.7, 0.07, 0.2),
			Vector3(-0.85, 0.25 + step * 0.27, 2.1 - step * 0.2),
			posts
		)


static func _opening(root: Node3D, at: Vector3, size: Vector3, frame: Material) -> void:
	Scenery.block(root, size + Vector3(0.16, 0.16, -0.02), at, frame)
	var dark: StandardMaterial3D = StandardMaterial3D.new()
	dark.albedo_color = Color(0.09, 0.05, 0.07)
	Scenery.block(root, size, at + Vector3(0, 0, 0.02), dark)


## Four sloping sides, like a cut pyramid that is wider than it is deep.
static func _hip_roof(
	root: Node3D, reach: float, height: float, at: Vector3, thatch: Material
) -> void:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.bottom_radius = reach
	mesh.top_radius = reach * 0.32
	mesh.height = height
	mesh.radial_segments = 4
	mesh.rings = 1
	mesh.material = thatch
	var holder: Node3D = Node3D.new()
	holder.position = at
	holder.scale = Vector3(1.15, 1.0, 0.9)
	root.add_child(holder)
	var roof: MeshInstance3D = MeshInstance3D.new()
	roof.mesh = mesh
	roof.rotation.y = PI / 4.0
	holder.add_child(roof)
