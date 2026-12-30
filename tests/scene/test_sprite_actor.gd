extends GutTest


func test_repeating_an_attack_swings_again() -> void:
	var magellan: SpriteActor = SpriteActor.create("magellan")
	add_child_autofree(magellan)
	magellan.act(&"attack")
	magellan.frame = 3
	magellan.act(&"attack")
	assert_eq(magellan.frame, 0)


func test_repeating_a_loop_does_not_make_it_stutter() -> void:
	var magellan: SpriteActor = SpriteActor.create("magellan")
	add_child_autofree(magellan)
	magellan.act(&"walk")
	magellan.frame = 3
	magellan.act(&"walk")
	assert_eq(magellan.frame, 3)


func test_travel_turns_the_way_it_goes() -> void:
	var villager: SpriteActor = SpriteActor.create("villager_a")
	add_child_autofree(villager)
	villager.travel(Vector3(5, 0, 0), 1.0)
	assert_true(villager.flip_h)
	villager.travel(Vector3(-5, 0, 0), 1.0)
	assert_false(villager.flip_h)


func test_acting_once_returns_to_idle_but_acting_does_not() -> void:
	var magellan: SpriteActor = SpriteActor.create("magellan")
	add_child_autofree(magellan)
	magellan.act_once(&"attack")
	await wait_for_signal(magellan.animation_finished, 5.0)
	assert_eq(magellan.animation, &"idle")
	magellan.act_once(&"attack")
	magellan.act(&"kneel")
	await wait_for_signal(magellan.animation_finished, 5.0)
	assert_eq(magellan.animation, &"kneel")


## So that a lamp lights the side it stands on, also when somebody is mirrored.
func test_every_person_has_a_side_to_light() -> void:
	var people: Array[String] = ["amihan", "kaito", "magellan", "knight_sword", "knight_gun"]
	people.append_array(["warrior", "archer", "villager_a", "villager_b", "villager_c", "raja"])
	people.append_array(["guard", "fisher", "gardener", "loom_woman", "child", "innkeeper"])
	for person: String in people + (["smith", "datu"] as Array[String]):
		var actor: SpriteActor = SpriteActor.create(person)
		add_child_autofree(actor)
		var material: ShaderMaterial = actor.material_override as ShaderMaterial
		assert_not_null(material, person)
		if material == null:
			continue
		for animation: StringName in actor.sprite_frames.get_animation_names():
			actor.act(animation)
			var frame: AtlasTexture = actor.sprite_frames.get_frame_texture(animation, 0)
			var normals: Texture2D = material.get_shader_parameter("normals")
			assert_eq(material.get_shader_parameter("sheet"), frame.atlas)
			assert_eq(normals.get_size(), frame.atlas.get_size(), "%s %s" % [person, animation])
		actor.face(-1.0)
		var left: float = material.get_shader_parameter("side")
		actor.face(1.0)
		assert_eq(material.get_shader_parameter("side"), -left)
