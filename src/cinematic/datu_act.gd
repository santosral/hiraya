extends Act
## Datu Banaag welcomes the party in front of his house. The story of the demo ends here.

const AMIHAN_AT: Vector3 = Vector3(20.35, 0.0, -0.7)
const KAITO_AT: Vector3 = Vector3(19.2, 0.0, -0.35)

var _amihan: SpriteActor
var _glow: GPUParticles3D


func schedule(start: float) -> float:
	glide(start + 0.1, Vector3(20.4, 3.0, 10.4), Vector3(20.6, 1.7, -1.4), 33.0, 5.6)
	var next: float = say(start + 1.4, "cainta_welcome")
	push_in(next, Vector3(20.0, 1.5, 7.4), Vector3(19.9, 1.3, -0.7), 28.0, 5.4)
	next = say(next + 0.2, "cainta_warn")
	push_in(next, Vector3(21.3, 1.5, 6.6), Vector3(21.4, 1.35, -1.2), 26.0, 5.0)
	next = say(next + 0.3, "cainta_time")
	push_in(next, Vector3(19.6, 1.5, 6.8), Vector3(19.5, 1.3, -0.5), 27.0, 3.4)
	next = say(next + 0.2, "cainta_wall")
	push_in(next, Vector3(21.0, 1.7, 7.6), Vector3(21.2, 1.4, -1.2), 28.0, 5.0)
	next = say(next + 0.3, "cainta_storm")
	push_in(next, Vector3(20.2, 1.6, 6.4), Vector3(20.2, 1.4, -0.7), 26.0, 5.6)
	cue(next + 0.4, _shine)
	next = say(next + 0.4, "cainta_small")
	cue(next - 1.2, _dim)
	# The last words belong to the whole town, so the camera backs away and rises.
	cut(next, Vector3(20.4, 2.4, 9.4), Vector3(20.6, 1.5, -1.2), 33.0)
	glide(next + 0.1, Vector3(15.0, 9.0, 16.5), Vector3(13.6, 1.6, -4.0), 38.0, 9.0)
	next = say(next + 0.4, "cainta_rest")
	return next + 2.2


func build() -> void:
	screen.reveal(0.8)
	Audio.play_music("cainta", 1.5)
	Audio.play_ambience("river", -8.0)
	camera.cut(Vector3(20.2, 3.8, 12.6), Vector3(20.6, 2.0, -1.8), 35.0)
	add_child(TownStage.new())
	for talk: Talk in Town.TALKS + [Town.LEADER]:
		spawn(talk.sprite, talk.at).face(talk.faces)
	_amihan = spawn("amihan", AMIHAN_AT)
	_amihan.face(1.0)
	var kaito: SpriteActor = spawn("kaito", KAITO_AT)
	kaito.act(&"rest")
	kaito.face(1.0)


## Langit stirs in the moonstone.
func _shine() -> void:
	Audio.play_sfx("summon", -10.0, 1.6)
	_glow = Magic.rising_light(0.14)
	_glow.position = AMIHAN_AT + Vector3(0.68, 1.5, 0.2)
	add_child(_glow)
	Particles.light_flash(self, _glow.position, Magic.WHITE_LIGHT, 2.5, 4.0)


func _dim() -> void:
	_glow.emitting = false
