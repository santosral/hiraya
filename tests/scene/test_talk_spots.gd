extends GutTest
## Whoever Amihan talks to, she finds a free spot beside them and looks at them.

const NEAR: float = 0.15


func after_each() -> void:
	Audio.silence()


func test_she_can_stand_where_she_talks() -> void:
	var camera: CameraRig = CameraRig.new()
	add_child_autofree(camera)
	var visit: Visit = Visit.new()
	visit.has_met_leader = true
	var journey: Journey = Journey.new(1)
	journey.encounters.walk(-100000.0, false)
	for place: Stroll in [
		Road.new(camera, journey),
		Town.new(camera, visit),
		Room.new(camera, &"guest_house"),
		Room.new(camera, &"smithy"),
	]:
		add_child(place)
		await _talk_to_everyone(place)
		place.free()


## Teleports beside each person, on both sides, and starts to talk.
func _talk_to_everyone(place: Stroll) -> void:
	assert_gt(place.talks.size(), 0, place.hud.name)
	for talk: Talk in place.talks:
		for side: float in [-1.0, 1.0]:
			place.walker.position = talk.at + Vector3(1.2 * side, 0.0, 1.0)
			place.walker.release()
			await wait_physics_frames(2)
			# Something else stands on this side, so nobody comes from there.
			if signf(place.walker.position.x - talk.at.x - Stroll.SIDE) != side and side > 0.0:
				continue
			place._begin_talk(talk)
			await wait_physics_frames(100)
			var goal: Vector3 = talk.at + Vector3(1.25 * side, 0.0, 0.5)
			var label: String = "%s from %s" % [talk.sprite, side]
			assert_lt(place.walker.position.distance_to(goal), NEAR, label)
			assert_eq(place.walker.actor.animation, &"idle", label)
			assert_eq(place.walker.actor.flip_h, side < 0.0, label)
			while place.is_talking():
				place._say_next()
