class_name TownProps
extends RefCounted
## The small things that make Cainta a place where people live.

const BRONZE: Color = Color(0.60, 0.40, 0.19)
const CLAY: Color = Color(0.50, 0.29, 0.21)
const FISH: Color = Color(0.72, 0.72, 0.70)
const DYES: Array[Color] = [
	Color(0.95, 0.42, 0.36), Color(0.45, 0.55, 0.95), Color(1.0, 0.86, 0.6), Color(0.7, 0.45, 0.8)
]


## A small bronze swivel gun on a post, behind a few logs. `look` turns the barrel.
static func cannon(parent: Node3D, at: Vector3, look: float) -> void:
	var root: Node3D = _root(parent, at)
	root.rotation.y = look
	var wood: StandardMaterial3D = Scenery.surface("timber")
	var bronze: StandardMaterial3D = metal(BRONZE)
	Scenery.column(root, 0.17, 0.9, Vector3(0, 0.45, 0), wood, Vector3.ZERO)
	var lying: Vector3 = Vector3(0, 0, PI / 2.0 - 0.06)
	Scenery.column(root, 0.115, 1.5, Vector3(-0.1, 1.05, 0), bronze, lying)
	for x: float in [-0.84, -0.3, 0.3, 0.62]:
		Scenery.column(root, 0.15, 0.08, Vector3(x, 1.05 - x * 0.06, 0), bronze, lying)
	Scenery.column(root, 0.035, 0.6, Vector3(0.92, 1.0, 0), wood, lying)
	for z: float in [-0.13, 0.13]:
		Scenery.block(root, Vector3(0.1, 0.34, 0.05), Vector3(0, 0.98, z), bronze)
	for index: int in 3:
		var log_at: Vector3 = Vector3(-0.75, 0.16 + 0.28 * index, 0)
		Scenery.column(root, 0.15, 1.5, log_at, wood, Vector3(PI / 2.0, 0, 0))


## Fish split open and laid out in the sun.
static func fish_rack(parent: Node3D, area: Rect2) -> void:
	var root: Node3D = _root(parent, _middle(area))
	var bamboo: StandardMaterial3D = Scenery.surface("bamboo")
	var skin: StandardMaterial3D = plain(FISH)
	var half: Vector2 = area.size / 2.0 - Vector2(0.1, 0.1)
	for x: float in [-half.x, 0.0, half.x]:
		for z: float in [-half.y, half.y]:
			var tall: float = 1.5 if z < 0.0 else 0.8
			Scenery.column(root, 0.05, tall, Vector3(x, tall / 2.0, z), bamboo, Vector3.ZERO)
	var tilt: Vector3 = Vector3(atan2(0.7, area.size.y), 0, 0)
	Scenery.block(root, Vector3(area.size.x, 0.05, 1.3), Vector3(0, 1.12, 0), bamboo, tilt)
	for index: int in 21:
		var spot: Vector2 = Vector2(index % 7 - 3, index / 7 - 1)
		var at: Vector3 = Vector3(spot.x * 0.4, 1.19 - spot.y * 0.25, spot.y * 0.36)
		_fish(root, at, skin, tilt + Vector3(0, 0.25 * sin(index * 2.0), 0))


static func _fish(root: Node3D, at: Vector3, skin: Material, turn: Vector3) -> void:
	Scenery.block(root, Vector3(0.12, 0.04, 0.24), at, skin, turn)
	Scenery.block(root, Vector3(0.17, 0.03, 0.06), at + Vector3(0, 0.05, -0.15), skin, turn)


## A loom with a half-finished cloth, and dyed cloth on a line behind it.
static func loom(parent: Node3D, area: Rect2) -> void:
	var root: Node3D = _root(parent, _middle(area))
	var wood: StandardMaterial3D = Scenery.surface("timber")
	for x: float in [-0.75, 0.75]:
		Scenery.block(root, Vector3(0.1, 1.5, 0.1), Vector3(x, 0.75, 0.3), wood)
	for y: float in [0.45, 1.45]:
		Scenery.column(root, 0.05, 1.8, Vector3(0, y, 0.3), wood, Vector3(0, 0, PI / 2.0))
	cloth(root, Vector3(0, 0.8, 0.32), Vector2(1.1, 0.7), Color(1.0, 0.8, 0.7))
	Scenery.block(
		root, Vector3(1.1, 0.3, 0.02), Vector3(0, 1.3, 0.3), plain(Color(0.9, 0.85, 0.75))
	)
	line(root, Vector3(-1.5, 0, -0.5), 3.4)


## Cloth hung out along x.
static func line(parent: Node3D, from: Vector3, length: float) -> void:
	var bamboo: StandardMaterial3D = Scenery.surface("bamboo")
	for x: float in [0.0, length]:
		Scenery.column(parent, 0.05, 2.3, from + Vector3(x, 1.15, 0), bamboo, Vector3.ZERO)
	var middle: Vector3 = from + Vector3(length / 2.0, 2.2, 0)
	Scenery.column(parent, 0.035, length + 0.3, middle, bamboo, Vector3(0, 0, PI / 2.0))
	var count: int = int(length / 0.85)
	for index: int in count:
		var tall: float = 1.35 - 0.25 * (index % 2)
		var x: float = (index + 0.5) * length / count
		var at: Vector3 = from + Vector3(x, 2.2 - tall / 2.0, 0.04)
		cloth(parent, at, Vector2(0.7, tall), DYES[index % DYES.size()])


static func cloth(parent: Node3D, at: Vector3, size: Vector2, dye: Color) -> void:
	Scenery.block(parent, Vector3(size.x, size.y, 0.03), at, Scenery.surface("weave", dye))


## A raised bed with rows of plants and a low fence.
static func garden(parent: Node3D, area: Rect2) -> void:
	var root: Node3D = _root(parent, _middle(area))
	var soil: StandardMaterial3D = Scenery.surface("sand", Color(0.42, 0.30, 0.24))
	Scenery.block(root, Vector3(area.size.x, 0.22, area.size.y), Vector3(0, 0.06, 0), soil)
	for index: int in int(area.size.x / 0.62):
		for row: int in 2:
			var crop: SpriteActor = SpriteActor.create("fern", 0.62 if row == 0 else 0.5)
			var x: float = (index + 0.6 + 0.3 * row) * 0.62 - area.size.x / 2.0
			crop.position = Vector3(x, 0.14, -0.3 + 0.55 * row)
			crop.flip_h = index % 2 == 0
			crop.frame = (index * 2 + row) % 6
			root.add_child(crop)
	var bamboo: StandardMaterial3D = Scenery.surface("bamboo", Color(0.8, 0.72, 0.55))
	for index: int in int(area.size.x / 0.5) + 1:
		var post: Vector3 = Vector3(index * 0.5 - area.size.x / 2.0, 0.22, -area.size.y / 2.0)
		Scenery.column(root, 0.04, 0.5, post, bamboo, Vector3(0, 0, 0.1 * sin(index * 3.0)))


static func jars(parent: Node3D, at: Vector3) -> void:
	var root: Node3D = _root(parent, at)
	jar(root, Vector3(-0.28, 0, 0), 1.0)
	jar(root, Vector3(0.3, 0, 0.1), 0.72)


static func jar(parent: Node3D, at: Vector3, size: float) -> void:
	var clay: StandardMaterial3D = plain(CLAY)
	var belly: SphereMesh = SphereMesh.new()
	belly.radius = 0.32 * size
	belly.height = 0.72 * size
	belly.radial_segments = 12
	belly.rings = 6
	belly.material = clay
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = belly
	body.position = at + Vector3(0, 0.34 * size, 0)
	parent.add_child(body)
	var neck: Vector3 = at + Vector3(0, 0.72 * size, 0)
	Scenery.column(parent, 0.17 * size, 0.14 * size, neck, clay, Vector3.ZERO)


## A deck of split bamboo on posts in the water. A bridge also has rails.
static func deck(parent: Node3D, area: Rect2, has_rails: bool) -> void:
	var root: Node3D = _root(parent, _middle(area))
	var slats: StandardMaterial3D = Scenery.surface("bamboo", Color(0.92, 0.82, 0.66))
	var posts: StandardMaterial3D = Scenery.surface("bamboo", Color(0.72, 0.62, 0.46))
	var half: Vector2 = area.size / 2.0
	Scenery.block(root, Vector3(area.size.x, 0.1, area.size.y), Vector3(0, -0.04, 0), slats)
	for index: int in int(area.size.x / 0.45):
		var x: float = (index + 0.5) * 0.45 - half.x
		Scenery.block(root, Vector3(0.05, 0.035, area.size.y + 0.1), Vector3(x, 0.02, 0), posts)
	var steps: int = maxi(int(area.size.x / 1.5), 2)
	for index: int in steps + 1:
		for side: float in [-1.0, 1.0]:
			var top: float = 0.92 if has_rails else 0.1
			var foot: Vector3 = Vector3(index * area.size.x / steps - half.x, 0, side * half.y)
			foot.y = (top - 1.4) / 2.0
			Scenery.column(root, 0.07, top + 1.4, foot, posts, Vector3.ZERO)
	if has_rails:
		for side: float in [-1.0, 1.0]:
			for y: float in [0.45, 0.85]:
				var rail: Vector3 = Vector3(0, y, side * half.y)
				Scenery.column(root, 0.045, area.size.x + 0.2, rail, posts, Vector3(0, 0, PI / 2.0))


## A bronze gong with a deep rim, hung from a frame. Morga: they value these like jewels.
static func gong(parent: Node3D, at: Vector3) -> void:
	var root: Node3D = _root(parent, at)
	var wood: StandardMaterial3D = Scenery.surface("timber")
	for x: float in [-0.55, 0.55]:
		Scenery.column(root, 0.07, 1.6, Vector3(x, 0.8, 0), wood, Vector3.ZERO)
	Scenery.column(root, 0.06, 1.4, Vector3(0, 1.55, 0), wood, Vector3(0, 0, PI / 2.0))
	var facing: Vector3 = Vector3(PI / 2.0, 0, 0)
	Scenery.column(root, 0.38, 0.2, Vector3(0, 1.0, 0), metal(BRONZE), facing)
	Scenery.column(root, 0.12, 0.14, Vector3(0, 1.0, 0.14), metal(BRONZE * 1.25), facing)


static func plain(color: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material


static func metal(color: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = plain(color)
	material.metallic = 0.35
	material.roughness = 0.45
	return material


static func _middle(area: Rect2) -> Vector3:
	return Vector3(area.get_center().x, 0.0, area.get_center().y)


static func _root(parent: Node3D, at: Vector3) -> Node3D:
	var root: Node3D = Node3D.new()
	root.position = at
	parent.add_child(root)
	return root
