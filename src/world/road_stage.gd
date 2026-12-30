class_name RoadStage
extends Node3D
## The road from the river camp to the gate of Cainta, on the morning after Tondo fell.

enum Home { WHOLE, BURNING, BURNT }

const WATER: float = -0.42
## Battles need this much room around the middle of the scene. Goes on toward the camera.
const CLEARING: Rect2 = Rect2(-8.0, -2.1, 16.0, 20.0)
const CAMP_FIRE: Vector3 = Vector3(0.0, 0.0, 0.2)
## Houses along the road: x, z, size and state.
const HOUSES: Array[Vector4] = [
	Vector4(12.0, -4.3, 0.95, Home.BURNT),
	Vector4(25.0, -4.4, 1.0, Home.BURNING),
	Vector4(31.5, -4.6, 0.85, Home.BURNT),
	Vector4(47.0, -4.4, 1.05, Home.BURNT),
	Vector4(62.0, -4.3, 0.95, Home.BURNING),
	Vector4(73.0, -4.5, 1.0, Home.WHOLE),
]
const PALMS: Array[Vector3] = [
	Vector3(-3.4, 0, -4.4),
	Vector3(5.4, 0, -5.2),
	Vector3(17.6, 0, -5.4),
	Vector3(37.6, 0, -4.6),
	Vector3(41.0, 0, -5.4),
	Vector3(53.6, 0, -5.2),
	Vector3(67.8, 0, -5.0),
	Vector3(79.6, 0, -4.8),
	Vector3(84.8, 0, -5.4),
]
const ROCKS: Array[Vector3] = [
	Vector3(8.4, 0, 4.2),
	Vector3(21.4, 0, -4.9),
	Vector3(39.4, 0, 4.0),
	Vector3(58.0, 0, -4.4),
	Vector3(69.6, 0, 4.4),
	Vector3(88.0, 0, -4.8),
]
## Fences along the fields: x, z and length.
const FENCES: Array[Vector3] = [
	Vector3(14.5, 4.4, 6.0),
	Vector3(30.0, 4.6, 8.0),
	Vector3(48.5, 4.5, 7.0),
	Vector3(64.0, 4.6, 6.0),
	Vector3(80.0, 4.5, 8.0),
]
const CARTS: Array[Vector3] = [Vector3(35.0, 0, -2.6), Vector3(76.5, 0, 3.6)]
## How much ground these take, from side to side and from front to back.
const PALM: Vector2 = Vector2(0.4, 0.4)
const ROCK: Vector2 = Vector2(1.6, 1.2)
const CART: Vector2 = Vector2(4.0, 1.7)
const FIRE: Vector2 = Vector2(0.9, 0.8)
const TORCHES: Array[Vector3] = [Vector3(91.2, 0, -5.4), Vector3(96.8, 0, -5.4)]

## How far along the road the middle of the scene is.
var middle: float
var _has_clearing: bool


## `along` moves that part of the road to the origin, so a battle can take place there.
func _init(along: float = 0.0, has_clearing: bool = false) -> void:
	middle = along
	_has_clearing = has_clearing


func _ready() -> void:
	Weather.ashen().apply(self, 24.0, 80.0)
	_add_ground()
	var place: Node3D = Node3D.new()
	place.position.x = -middle
	add_child(place)
	var river: MeshInstance3D = Weather.ashen().sea(false, Vector2(0.5, 0.0))
	river.position = Vector3(48.0, WATER, -60.0)
	place.add_child(river)
	for house: Vector4 in HOUSES:
		if _is_clear(_house_block(house)):
			_add_house(place, Vector3(house.x, 0.0, house.y), house.z, int(house.w))
	for spot: Vector3 in PALMS + _far_bank():
		if _is_clear(_around(spot, PALM)):
			var palm: SpriteActor = SpriteActor.create("palm", 0.9 + 0.08 * (int(spot.x) % 4))
			palm.position = spot
			palm.flip_h = int(spot.x) % 2 == 0
			palm.frame = int(spot.x) % 6
			place.add_child(palm)
	for spot: Vector3 in ROCKS:
		if _is_clear(_around(spot, ROCK)):
			Ruins.rock(place, spot, 1.0)
	for fence: Vector3 in FENCES:
		if _is_clear(_fence_block(fence)):
			Ruins.fence(place, Vector3(fence.x, 0.0, fence.y), fence.z)
	for spot: Vector3 in CARTS:
		if _is_clear(_around(spot, CART)):
			Ruins.cart(place, spot)
	if _is_clear(_around(CAMP_FIRE, FIRE)):
		_add_camp_fire(place)
	_add_town(place)
	var ash: GPUParticles3D = Effects.embers(Vector3(18, 4, 8), 60, Vector3(0.2, 0.15, 0.0))
	ash.position = Vector3(0, 4, -2)
	add_child(ash)


## The ground that is taken by things nobody can walk through, seen from above.
static func blocks() -> Array[Rect2]:
	var taken: Array[Rect2] = [_around(CAMP_FIRE, FIRE)]
	taken.assign(taken + HOUSES.map(_house_block) + FENCES.map(_fence_block))
	taken.assign(taken + PALMS.map(_around.bind(PALM)) + ROCKS.map(_around.bind(ROCK)))
	taken.assign(taken + CARTS.map(_around.bind(CART)) + TORCHES.map(_around.bind(PALM)))
	return taken


## What is left of them when a battle takes place at `along`.
static func blocks_around(along: float) -> Array[Rect2]:
	return blocks().filter(func(block: Rect2) -> bool: return leaves_room(block, along))


static func leaves_room(block: Rect2, along: float) -> bool:
	return not Rect2(CLEARING.position + Vector2(along, 0.0), CLEARING.size).intersects(block)


func _is_clear(block: Rect2) -> bool:
	return not _has_clearing or leaves_room(block, middle)


static func _around(spot: Vector3, size: Vector2) -> Rect2:
	return Rect2(Vector2(spot.x, spot.z) - size / 2.0, size)


## Reaches back to the river, so that nobody gets lost behind the house.
static func _house_block(house: Vector4) -> Rect2:
	# Whole houses have steps in front.
	var depth: float = 1.5 if int(house.w) == Home.BURNT else 2.2
	var front: float = house.y + depth * house.z
	var half: float = 1.95 * house.z
	return Rect2(house.x - half, RoadMap.WALL_Z - 2.0, half * 2.0, front - RoadMap.WALL_Z + 2.0)


static func _fence_block(fence: Vector3) -> Rect2:
	return _around(Vector3(fence.x, 0.0, fence.y), Vector2(fence.z, 0.2))


func _add_camp_fire(place: Node3D) -> void:
	var wood: StandardMaterial3D = Scenery.surface("timber")
	for turn: float in [0.3, 1.4, 2.5]:
		var lying: Vector3 = Vector3(PI / 2.0, turn, 0.0)
		Scenery.column(place, 0.07, 0.9, CAMP_FIRE + Vector3.UP * 0.08, wood, lying)
	var fire: Node3D = Effects.fire(0.4, true)
	fire.position = CAMP_FIRE + Vector3.UP * 0.1
	place.add_child(fire)


func _add_house(place: Node3D, at: Vector3, size: float, home: Home) -> void:
	if home == Home.BURNT:
		Ruins.burnt_house(place, at, size)
		return
	House.build(place, at, size)
	if home == Home.BURNING:
		var fire: Node3D = Effects.fire(1.3 * size, true)
		fire.position = at + Vector3(-0.4, 2.9, 1.1) * size
		place.add_child(fire)


## Trees across the river, further apart than they look.
func _far_bank() -> Array[Vector3]:
	var trees: Array[Vector3] = []
	for index: int in 22:
		trees.append(Vector3(-14.0 + index * 4.4, 0.0, -23.5 - 5.0 * (index * 7 % 5) / 4.0))
	return trees


func _add_town(place: Node3D) -> void:
	Ruins.town_wall(place, Vector3(RoadMap.GATE.x, 0.0, RoadMap.WALL_Z), 40.0)
	for roof: Vector3 in [Vector3(84, 1.2, -13), Vector3(91, 1.5, -15), Vector3(99.5, 1.2, -13)]:
		House.build(place, Vector3(roof.x, 0.0, roof.z), roof.y)
	var wood: StandardMaterial3D = Scenery.surface("timber")
	for spot: Vector3 in TORCHES:
		Scenery.column(place, 0.07, 1.8, spot + Vector3(0, 0.9, 0), wood, Vector3.ZERO)
		var flame: Node3D = Effects.fire(0.35, true)
		flame.position = spot + Vector3(0, 1.85, 0)
		place.add_child(flame)


func _add_ground() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(170, 90)
	plane.subdivide_width = 340
	plane.subdivide_depth = 180
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://src/world/road.gdshader")
	material.set_shader_parameter("dirt", preload("res://assets/textures/sand.png"))
	material.set_shader_parameter("grass", preload("res://assets/textures/grass.png"))
	material.set_shader_parameter("shift", middle)
	plane.material = material
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.mesh = plane
	ground.position = Vector3(48.0 - middle, 0.0, -30.0)
	add_child(ground)
