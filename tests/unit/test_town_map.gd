extends GutTest
## Cainta on paper: where one can walk, and where not.

const STEP: float = 0.25

var _reached: Dictionary[Vector2i, bool] = {}


func before_all() -> void:
	var open: Array[Vector2i] = [_cell(TownMap.ARRIVAL)]
	_reached[open[0]] = true
	while not open.is_empty():
		var here: Vector2i = open.pop_back()
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = here + way
			if next not in _reached and _is_free(_spot(next)):
				_reached[next] = true
				open.append(next)


func test_the_river_divides_the_town_and_the_bridge_joins_it() -> void:
	for x: float in [TownMap.WEST + 2.0, TownMap.EAST - 2.0]:
		assert_has(_reached, _cell(Vector3(x, 0.0, 1.2)), "cannot get to x = %s" % x)
	var wet: Array = _reached.keys().map(_spot).filter(TownMap.is_water)
	assert_eq(wet.size(), 0, "walks on water at %s" % [wet.slice(0, 3)])


func test_every_door_can_be_reached() -> void:
	for door: Door in TownMap.doors():
		assert_has(_reached, _cell(door.at), str(door.id))


func test_nobody_leaves_the_town() -> void:
	var town: Rect2 = Rect2(TownMap.WEST, TownMap.FAR, 0.0, 0.0).expand(
		Vector2(TownMap.EAST, TownMap.NEAR)
	)
	var lost: Array = _reached.keys().map(_spot).filter(
		func(spot: Vector2) -> bool: return not town.has_point(spot)
	)
	assert_eq(lost.size(), 0, "outside at %s" % [lost.slice(0, 3)])


func _is_free(spot: Vector2) -> bool:
	for block: Rect2 in TownMap.blocks():
		if block.grow(Walker.RADIUS).has_point(spot):
			return false
	return absf(spot.x) < 30.0 and absf(spot.y) < 9.0


func _cell(at: Vector3) -> Vector2i:
	return Vector2i(roundi(at.x / STEP), roundi(at.z / STEP))


func _spot(cell: Vector2i) -> Vector2:
	return Vector2(cell) * STEP
