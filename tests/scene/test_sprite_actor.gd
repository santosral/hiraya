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
