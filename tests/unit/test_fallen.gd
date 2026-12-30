extends GutTest
## Whoever is knocked out lies flat on the chest.

const HUMANS: Array[String] = ["amihan", "kaito", "knight_sword", "knight_gun", "warrior", "archer"]


func test_the_fallen_lie_flat() -> void:
	for sprite: String in HUMANS:
		var actor: SpriteActor = SpriteActor.create(sprite)
		add_child_autofree(actor)
		actor.act(&"fall")
		actor.pause()
		actor.frame = actor.sprite_frames.get_frame_count(&"fall") - 1
		var size: Vector2 = SpriteRuler.size_of(actor)
		assert_lt(size.y, 0.75, "%s is too high off the ground" % sprite)
		assert_gt(size.x, 1.2, "%s is not stretched out" % sprite)


## The pictures cannot tell the chest from the back, so this reads how they were posed.
func test_the_fallen_end_on_the_chest() -> void:
	var poses: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://tools/sprites/sprites.json")
	)
	for sprite: String in HUMANS:
		var fall: Dictionary = poses[sprite]["animations"]["fall"]["params"]
		assert_true(fall.has("prone"), "%s does not fall forward" % sprite)
		if fall.has("prone"):
			assert_eq((fall["prone"] as Array)[-1], 1.0, sprite)
		assert_false(fall.has("fallen"), "%s falls on the back" % sprite)
