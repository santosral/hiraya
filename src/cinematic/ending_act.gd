extends Act
## Magellan stops holding back. His great slashes defeat Amihan and Langit, and Tondo falls.

const HOVER: Vector3 = Vector3(7.0, 2.4, -2.4)
const MOUTH: Vector3 = Vector3(-1.73, 1.15, 0.3)
## Where each great slash starts beside Magellan, and its tilt.
const SLASHES: Array[Vector3] = [
	Vector3(0.6, 2.8, 0.3),
	Vector3(0.6, 1.0, -0.25),
	Vector3(0.4, 3.6, 0.1),
	Vector3(0.6, 1.8, 0.45),
	Vector3(0.6, 2.4, -0.4),
]

var cast: BattleCast

var _langit: SpriteActor
var _aura: GPUParticles3D
var _shade: DirectionalLight3D


func schedule(start: float) -> float:
	glide(start + 0.1, Vector3(-1.6, 1.3, 7.4), Vector3(-2.5, 1.3, 1.6), 30.0, 3.4)
	cue(start + 2.2, _rise)
	var next: float = say(start + 0.8, "ending_good")
	cut(next, Vector3(3.2, 1.6, 10.5), Vector3(4.8, 1.9, 0.0), 36.0)
	cue(next + 0.1, _call_langit)
	next = say(next + 0.2, "ending_together")
	cue(next - 0.5, _white_volley)

	# Light against dark: he cuts her beam in half and walks through it.
	glide(next - 0.6, Vector3(0.6, 3.2, 16.0), Vector3(1.4, 2.2, 0.0), 38.0, 0.8)
	cue(next + 1.4, _beam_at_magellan)
	cue(next + 1.55, _cut_beam)
	cue(next + 2.9, _strike_amihan)
	next += 4.2

	cut(next, Vector3(-3.4, 1.1, 8.0), Vector3(-2.6, 2.0, 1.6), 34.0)
	cue(next, _gather_darkness)
	next = say(next + 0.3, "ending_shadow")
	cut(next - 0.3, Vector3(0.8, 2.8, 17.0), Vector3(1.6, 2.5, 0.0), 38.0)
	for index: int in SLASHES.size():
		cue(next + index * 0.42, _great_slash.bind(index))
	cue(next + 1.3, _hurt_langit)
	cue(next + 2.3, _fell_both)
	next += 4.6

	cut(next, Vector3(4.6, 1.3, 9.4), Vector3(5.8, 1.3, 0.0), 36.0)
	glide(next + 0.05, Vector3(5.6, 1.7, 10.6), Vector3(6.4, 1.5, 0.0), 37.0, 5.0)
	next = say(next + 0.6, "ending_fall")
	cut(next + 0.5, Vector3(-0.8, 0.9, 8.2), Vector3(-0.9, 1.7, 1.6), 34.0)
	cue(next + 0.5, _walk_over)
	next = say(next + 0.9, "ending_claim")
	cue(next - 0.2, screen.cover.bind(Color.BLACK, 0.9))
	cue(next + 1.0, _last_view)
	next = say(next + 2.2, "tale_end")
	return next + 1.2


func build() -> void:
	screen.reveal(0.8)
	Audio.play_music("dark", 0.8)
	Audio.play_ambience("fire", -8.0)
	camera.cut(Vector3(-0.6, 1.9, 9.6), Vector3(-2.0, 1.1, 1.6), 32.0)
	add_child(BattleField.new())
	cast = BattleCast.new()
	add_child(cast)
	cast.magellan.act(&"kneel")


func _rise() -> void:
	cast.magellan.act(&"idle")
	Audio.play_sfx("rift", 0.0, 0.8)
	Effects.dark_burst(self, cast.body_of(&"magellan") + Vector3(0, 0, -1.0), 1.4)
	camera.shake(0.5)
	_aura = Effects.rift(1.0)
	_aura.position = cast.magellan.position + Vector3(0, 0.05, -1.2)
	add_child(_aura)


func _call_langit() -> void:
	Audio.play_music("sky_battle", 0.6)
	Audio.play_sfx("summon", 0.0)
	cast.amihan.act(&"cast")
	Magic.white_burst(self, HOVER + Vector3(0, 2, 0), 2.0)
	_langit = spawn("langit_hover", HOVER)
	var tween: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_langit, "scale", Vector3.ONE, 0.8).from(Vector3.ONE * 0.2)
	tween.tween_callback(Audio.play_sfx.bind("dragon_roar", -2.0))


func _white_volley() -> void:
	for index: int in 4:
		var ball: GPUParticles3D = Magic.white_ball(1.0)
		ball.position = cast.staff_tip()
		add_child(ball)
		var tween: Tween = create_tween()
		tween.tween_interval(index * 0.22)
		tween.tween_callback(Audio.play_sfx.bind("white_ball", -2.0, 1.0 + 0.1 * index))
		tween.tween_property(ball, "position", cast.body_of(&"magellan"), 0.4)
		tween.tween_callback(
			Magic.white_burst.bind(self, cast.body_of(&"magellan") + Vector3(0.5, 0.2, 0.2), 0.5)
		)
		tween.tween_callback(ball.queue_free)


func _beam_at_magellan() -> void:
	_langit.act(&"breathe")
	Audio.play_sfx("white_blast", 3.0)
	Magic.beam(self, HOVER + MOUTH, cast.body_of(&"magellan") + Vector3(0.9, 0.1, 0), 2.0, 0.7)
	camera.shake(0.6)


func _cut_beam() -> void:
	cast.magellan.act(&"attack")
	Audio.play_sfx("dark_slash", 2.0)
	Magic.white_burst(self, cast.body_of(&"magellan") + Vector3(1.0, 0.2, 0.2), 1.2)
	var from: Vector3 = cast.magellan.position + Vector3(1.0, 1.6, 0.4)
	Magic.slash(self, from, HOVER + Vector3(2.0, 3.0, 1.0), 2.0, 1.0)
	_langit.act(&"fly")


func _strike_amihan() -> void:
	Audio.play_sfx("slash", 2.0, 0.8)
	Effects.dark_burst(self, cast.body_of(&"amihan"), 1.0)
	cast.amihan.act_once(&"hurt")
	cast.amihan.flash(BattleMoves.HURT)
	_langit.act(&"hurt")
	_langit.flash(BattleMoves.HURT)
	camera.shake(0.7)


## The world goes dark around him.
func _gather_darkness() -> void:
	Audio.play_music("dark", 0.4)
	cast.magellan.act(&"cast")
	Audio.play_sfx("rift", 3.0, 0.6)
	_shade = DirectionalLight3D.new()
	_shade.light_color = Color(0.55, 0.25, 0.9)
	_shade.light_energy = 0.0
	add_child(_shade)
	create_tween().tween_property(_shade, "light_energy", 0.5, 1.5)
	for index: int in 6:
		var tween: Tween = create_tween()
		tween.tween_interval(0.2 + index * 0.5)
		tween.tween_callback(
			Effects.dark_burst.bind(
				self, cast.magellan.position + Vector3(0, 2.6, -0.8), 0.8 + 0.15 * index
			)
		)


func _great_slash(index: int) -> void:
	var shape: Vector3 = SLASHES[index]
	cast.magellan.act(&"attack")
	Audio.play_sfx("dark_slash", 3.0, 0.75 + 0.06 * index)
	var from: Vector3 = cast.magellan.position + Vector3(shape.x, shape.y, 0.5)
	Magic.slash(self, from, Vector3(13.0, shape.y + 0.8, 0.5), 2.7, 0.9, shape.z)
	camera.shake(0.9)


func _hurt_langit() -> void:
	_langit.act(&"hurt")
	_langit.flash(BattleMoves.HURT, 0.6)
	cast.amihan.act(&"hurt")
	for offset: float in [0.0, 1.4, 2.8]:
		Effects.dark_burst(self, HOVER + Vector3(-0.6, offset - 1.4, 0.8), 1.3)


func _fell_both() -> void:
	screen.flash(Color(0.55, 0.2, 0.8), 0.8)
	Audio.play_sfx("landing", 3.0, 0.8)
	Audio.play_music("fall", 1.2)
	camera.shake(1.6)
	_aura.emitting = false
	cast.amihan.act(&"fall")
	_langit.queue_free()
	_langit = spawn("langit", Vector3(8.0, 0.86, -1.0))
	_langit.act(&"down")
	Effects.dust_ring(self, Vector3(7.4, 0.2, 0.0), 1.8)
	create_tween().tween_property(_shade, "light_energy", 0.0, 2.0)


func _walk_over() -> void:
	cast.magellan.travel(Vector3(-0.6, 0.0, 2.0), 3.4, &"walk")


## Tondo burns while the storyteller ends the tale. This view stays behind the closing words.
func _last_view() -> void:
	cast.hide()
	_langit.hide()
	screen.reveal(1.4)
	camera.cut(Vector3(1.0, 6.0, 21.0), Vector3(5.0, 3.6, -8.0), 40.0)
	camera.glide(Vector3(-2.0, 8.0, 25.0), Vector3(3.0, 5.6, -8.0), 40.0, 11.0)
