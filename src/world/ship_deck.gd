class_name ShipDeck
extends RefCounted
## A stretch of an iron ship's deck, seen from the side, for scenes on board.


## `at` is the middle of the deck, where feet stand.
static func build(parent: Node3D, at: Vector3, length: float) -> void:
	var root: Node3D = Node3D.new()
	root.position = at
	parent.add_child(root)
	var planks: StandardMaterial3D = Scenery.surface("timber", Color(1.0, 0.88, 0.8))
	var iron: StandardMaterial3D = Scenery.surface("ashlar", Color(0.42, 0.45, 0.6))
	var brass: StandardMaterial3D = Scenery.surface("ashlar", Color(1.0, 0.72, 0.36))
	Scenery.block(root, Vector3(length, 0.3, 6.0), Vector3(0, -0.15, -0.6), planks)
	Scenery.block(root, Vector3(length, 4.0, 5.6), Vector3(0, -2.3, -0.7), iron)
	Scenery.block(root, Vector3(length, 0.16, 0.12), Vector3(0, -0.36, 2.44), brass)
	Scenery.block(root, Vector3(length, 0.12, 0.16), Vector3(0, 0.95, -3.3), brass)
	var posts: int = int(length / 1.5)
	for index: int in posts + 1:
		var x: float = (float(index) / posts - 0.5) * (length - 0.3)
		Scenery.column(root, 0.07, 0.95, Vector3(x, 0.47, -3.3), iron, Vector3.ZERO)
		if index % 4 == 2:
			_add_cannon(root, Vector3(x, 0.0, -2.7), iron, brass)
	for side: float in [-0.42, 0.42]:
		var lamp: Node3D = Effects.fire(0.3, true)
		lamp.position = Vector3(side * length, 1.5, -3.0)
		root.add_child(lamp)
		Scenery.column(root, 0.05, 1.5, Vector3(side * length, 0.75, -3.0), brass, Vector3.ZERO)


static func _add_cannon(root: Node3D, at: Vector3, iron: Material, brass: Material) -> void:
	Scenery.block(root, Vector3(0.8, 0.4, 0.6), at + Vector3(0, 0.2, 0), iron)
	Scenery.column(root, 0.2, 1.3, at + Vector3(0.2, 0.58, 0), iron, Vector3(0, 0, -1.35))
	Scenery.column(root, 0.24, 0.16, at + Vector3(0.82, 0.72, 0), brass, Vector3(0, 0, -1.35))
