extends Act
## Tondo burns while the storyteller ends the tale, and a small boat slips away.


func schedule(start: float) -> float:
	var next: float = say(start + 1.2, "tale_end")
	cue(next - 0.4, screen.cover.bind(Color.BLACK, 1.0))
	return next + 0.8


func build() -> void:
	Audio.play_music("fall", 1.0)
	Audio.play_ambience("fire", -8.0)
	screen.reveal(1.4)
	camera.cut(Vector3(1.0, 6.0, 21.0), Vector3(5.0, 3.6, -8.0), 40.0)
	camera.glide(Vector3(-2.0, 8.0, 25.0), Vector3(3.0, 5.6, -8.0), 40.0, 11.0)
	add_child(BattleField.new())
	var boat: SpriteActor = spawn("bangka", Vector3(-6.8, 0.1, -6.0), 1.1)
	for rider: Array in [
		["kaito", &"kneel", Vector3(0.7, 0.45, -0.05)],
		["amihan", &"fall", Vector3(-0.8, 0.5, -0.05)]
	]:
		var actor: SpriteActor = SpriteActor.create(rider[0])
		actor.position = rider[2]
		boat.add_child(actor)
		actor.act(rider[1])
		actor.frame = 3
	create_tween().tween_property(boat, "position", Vector3(-11.5, 0.1, -3.5), 11.0)
