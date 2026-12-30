class_name Ruins
extends RefCounted
## What the armada left along the road, and the wall of Cainta.

const SOOT: Color = Color(0.24, 0.19, 0.2)


## A house that burned down to its stilts.
static func burnt_house(parent: Node3D, at: Vector3, size: float) -> void:
	var root: Node3D = _root(parent, at, size)
	var posts: StandardMaterial3D = Scenery.surface("timber", SOOT)
	var walls: StandardMaterial3D = Scenery.surface("bamboo", SOOT)
	var heights: Array[float] = [2.9, 1.5, 2.3, 1.2, 3.1, 1.9]
	for index: int in heights.size():
		var foot: Vector3 = Vector3(-1.5 + 1.5 * (index % 3), 0.0, -1.1 if index < 3 else 1.1)
		var tilt: Vector3 = Vector3(0.05 * (index % 2), 0, 0.07 * (index - 2))
		var height: float = heights[index]
		Scenery.column(root, 0.11, height, foot + Vector3.UP * height / 2.0, posts, tilt)
	Scenery.block(root, Vector3(2.4, 0.12, 2.6), Vector3(-0.6, 1.05, 0), posts, Vector3(0, 0, 0.12))
	Scenery.block(root, Vector3(1.7, 1.1, 0.1), Vector3(-0.9, 1.7, -1.1), walls, Vector3(0, 0, 0.1))
	Scenery.block(
		root, Vector3(2.6, 0.1, 1.6), Vector3(1.0, 0.5, 0.4), walls, Vector3(0.1, 0.3, -0.5)
	)
	var smoke: Node3D = Effects.fire(0.5)
	smoke.position = Vector3(0.7, 0.4, 0.2)
	root.add_child(smoke)


## A bamboo fence along x.
static func fence(parent: Node3D, at: Vector3, length: float) -> void:
	var root: Node3D = _root(parent, at, 1.0)
	var bamboo: StandardMaterial3D = Scenery.surface("bamboo", Color(0.8, 0.72, 0.55))
	var count: int = int(length / 1.1)
	for index: int in count + 1:
		var x: float = index * length / count - length / 2.0
		var lean: Vector3 = Vector3(0, 0, 0.06 * sin(x * 5.0 + at.x))
		Scenery.column(root, 0.06, 0.95, Vector3(x, 0.45, 0), bamboo, lean)
	for height: float in [0.35, 0.7]:
		Scenery.block(root, Vector3(length, 0.06, 0.05), Vector3(0, height, 0.05), bamboo)


static func rock(parent: Node3D, at: Vector3, size: float) -> void:
	var stone: StandardMaterial3D = Scenery.surface("sand", Color(0.5, 0.5, 0.56))
	var root: Node3D = _root(parent, at, size)
	Scenery.block(root, Vector3(1.0, 0.8, 0.8), Vector3(0, 0.25, 0), stone, Vector3(0.3, 0.5, 0.2))
	Scenery.block(
		root, Vector3(0.6, 0.5, 0.6), Vector3(0.6, 0.12, 0.2), stone, Vector3(0.2, 1.1, 0.4)
	)


## An abandoned cart that lost a wheel.
static func cart(parent: Node3D, at: Vector3) -> void:
	var root: Node3D = _root(parent, at, 1.0)
	root.rotation = Vector3(0, 0.25, -0.16)
	var wood: StandardMaterial3D = Scenery.surface("timber")
	Scenery.block(root, Vector3(2.0, 0.1, 1.1), Vector3(0, 0.62, 0), wood)
	for z: float in [-0.52, 0.52]:
		Scenery.block(root, Vector3(2.0, 0.34, 0.07), Vector3(0, 0.82, z), wood)
		Scenery.block(
			root, Vector3(1.5, 0.08, 0.08), Vector3(-1.6, 0.5, z), wood, Vector3(0, 0, 0.16)
		)
	Scenery.column(root, 0.52, 0.1, Vector3(0.45, 0.5, 0.68), wood, Vector3(PI / 2, 0, 0))
	Scenery.block(root, Vector3(0.7, 0.45, 0.6), Vector3(0.4, 0.95, 0), Scenery.surface("nipa"))


## The stone wall of Cainta along x, with its gate in the middle.
static func town_wall(parent: Node3D, at: Vector3, length: float) -> void:
	var root: Node3D = _root(parent, at, 1.0)
	var stone: StandardMaterial3D = Scenery.surface("ashlar", Color(0.86, 0.8, 0.74))
	var wood: StandardMaterial3D = Scenery.surface("timber")
	var half: float = length / 2.0 - 2.2
	for side: float in [-1.0, 1.0]:
		var middle: float = side * (2.2 + half / 2.0)
		Scenery.block(root, Vector3(half, 2.6, 0.9), Vector3(middle, 1.3, 0), stone)
		var stakes: int = int(half / 0.42)
		for index: int in stakes:
			var x: float = side * (2.3 + index * 0.42)
			var height: float = 1.0 + 0.16 * (index % 3)
			Scenery.column(
				root, 0.17, height, Vector3(x, 2.5 + height / 2.0, 0), wood, Vector3.ZERO
			)
		Scenery.block(root, Vector3(1.3, 4.4, 1.5), Vector3(side * 2.1, 2.2, 0), stone)
		Scenery.roof(
			root, Vector3(2.2, 1.0, 2.4), Vector3(side * 2.1, 4.9, 0), Scenery.surface("nipa")
		)
		Scenery.block(root, Vector3(1.38, 3.0, 0.14), Vector3(side * 0.7, 1.5, 0.1), wood)
		Scenery.block(root, Vector3(1.3, 0.14, 0.2), Vector3(side * 0.7, 0.9, 0.16), stone)
		Scenery.block(root, Vector3(1.3, 0.14, 0.2), Vector3(side * 0.7, 2.2, 0.16), stone)
	Scenery.block(root, Vector3(3.2, 0.5, 1.0), Vector3(0, 3.3, 0), wood)


static func _root(parent: Node3D, at: Vector3, size: float) -> Node3D:
	var root: Node3D = Node3D.new()
	root.position = at
	root.scale = Vector3.ONE * size
	parent.add_child(root)
	return root


## The front of a burning house, standing on its lower edge so that it can fall over.
static func burning_wall() -> Node3D:
	var root: Node3D = Node3D.new()
	var wood: StandardMaterial3D = Scenery.surface("timber", SOOT * 1.6)
	var bamboo: StandardMaterial3D = Scenery.surface("bamboo", Color(0.5, 0.36, 0.28))
	Scenery.block(root, Vector3(1.9, 6.6, 0.16), Vector3(0, 3.3, 0), bamboo)
	for x: float in [-1.0, 0.0, 1.0]:
		Scenery.column(root, 0.13, 7.0, Vector3(x, 3.5, 0.1), wood, Vector3.ZERO)
	for y: float in [0.5, 2.6, 4.7, 6.4]:
		Scenery.block(root, Vector3(2.3, 0.2, 0.24), Vector3(0, y, 0.1), wood)
	for height: float in [1.2, 3.4, 5.6]:
		var fire: Node3D = Effects.fire(0.9, height == 3.4)
		fire.position = Vector3(0, height, 0.2)
		root.add_child(fire)
	return root
