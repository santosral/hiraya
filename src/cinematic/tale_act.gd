extends Act
## The storyteller remembers Tondo in peace.


func schedule(start: float) -> float:
	glide(start + 0.1, Vector3(5.0, 4.2, 17.0), Vector3(7.5, 2.6, -3.0), 38.0, 10.5)
	var end: float = say(start + 1.4, "tale_tondo")
	cue(end - 0.1, screen.cover.bind(Color.BLACK, 0.7))
	return end + 0.7


func build() -> void:
	screen.reveal(1.6)
	Audio.play_music("tondo", 0.6)
	Audio.play_ambience("waves", -8.0)
	camera.cut(Vector3(-9.0, 6.5, 21.0), Vector3(-6.0, 3.0, -8.0), 42.0)
	add_child(TondoStage.new(Weather.morning()))
	spawn("raja", Vector3(9.8, 0, -1.0))
	spawn("amihan", Vector3(8.2, 0, -0.6)).face(1.0)
	spawn("villager_b", Vector3(4.0, 0, -4.4)).face(1.0)
	spawn("villager_c", Vector3(5.1, 0, -4.4))
	spawn("warrior", Vector3(-3.2, 0, -2.4))
	var walker: SpriteActor = spawn("villager_a", Vector3(15.0, 0, 0.6))
	walker.travel(Vector3(3.0, 0, 1.0), 11.0, &"walk")
	var fisher: SpriteActor = spawn("villager_c", Vector3(-1.0, 0, 0.4))
	fisher.travel(Vector3(5.0, 0, 0.8), 11.0, &"walk")
