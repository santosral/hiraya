extends GutTest
## The road's shape is written twice, for scripts and for shaders, and both must agree.


func test_the_road_is_never_blocked() -> void:
	for x: int in range(int(RoadMap.CAMP.x), int(RoadMap.GATE.x)):
		var at: Vector2 = Vector2(x, RoadMap.road_z(x))
		assert_between(at.y, RoadMap.far_edge(x) + 1.0, RoadMap.NEAR_EDGE - 1.0)
		for block: Rect2 in RoadStage.blocks():
			assert_false(block.grow(0.5).has_point(at), "%s blocks the road at %s" % [block, at])


func test_the_shader_uses_the_same_numbers() -> void:
	var shader: String = FileAccess.get_file_as_string("res://src/world/road.gdshaderinc")
	var script: String = FileAccess.get_file_as_string("res://src/world/road_map.gd")
	for curve: String in ["road_z", "river_z"]:
		assert_eq(_formula(shader, curve), _formula(script, curve), curve)


func test_the_steps_of_a_house_are_solid() -> void:
	for house: Vector4 in RoadStage.HOUSES:
		if int(house.w) != RoadStage.Home.BURNT:
			var step: Vector2 = Vector2(house.x - 0.85 * house.z, house.y + 2.15 * house.z)
			assert_true(
				RoadStage.blocks().any(func(block: Rect2) -> bool: return block.has_point(step))
			)


func test_nothing_reaches_into_a_battle() -> void:
	for along: int in range(4, 92):
		var room: Rect2 = Rect2(along - 6.0, RoadStage.CLEARING.position.y, 12.0, 6.0)
		for block: Rect2 in RoadStage.blocks_around(along):
			assert_false(room.intersects(block), "%s stands in the battle at %d" % [block, along])


## The returned expression of a function, without spaces.
func _formula(code: String, function: String) -> String:
	var body: String = code.get_slice(" %s(" % function, 1)
	return body.get_slice("return ", 1).get_slice("\n", 0).trim_suffix(";").replace(" ", "")
