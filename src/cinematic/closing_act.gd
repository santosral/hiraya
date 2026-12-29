extends Act
## Tondo burns while the storyteller ends the tale. This view stays behind the closing words.


func schedule(start: float) -> float:
	return say(start + 1.2, "tale_end") + 1.2


func build() -> void:
	Audio.play_music("fall", 1.0)
	Audio.play_ambience("fire", -8.0)
	screen.reveal(1.4)
	camera.cut(Vector3(1.0, 6.0, 21.0), Vector3(5.0, 3.6, -8.0), 40.0)
	camera.glide(Vector3(-2.0, 8.0, 25.0), Vector3(3.0, 5.6, -8.0), 40.0, 11.0)
	add_child(BattleField.new())
