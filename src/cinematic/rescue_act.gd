extends Act
## Kaito stops Magellan's sword and carries Amihan away. He does not win: his own blade cracks.

const LANGIT_AT: Vector3 = Vector3(8.0, 0.92, -1.0)
const MAGELLAN_AT: Vector3 = Vector3(1.3, 0.0, 2.0)
const KAITO_AT: Vector3 = Vector3(2.75, 0.0, 2.15)
## The frame in which the greatsword points at whoever it hits.
const BLOW: int = 3

var _magellan: SpriteActor
var _amihan: SpriteActor
var _kaito: SpriteActor
var _langit: SpriteActor
var _aura: GPUParticles3D


func schedule(start: float) -> float:
	cue(start + 0.2, _approach)
	glide(start + 0.1, Vector3(1.4, 1.5, 9.2), Vector3(2.2, 1.5, 1.6), 33.0, 4.6)
	var next: float = say(start + 1.4, "rescue_sleep")
	cut(next - 0.9, Vector3(3.9, 0.9, 7.6), Vector3(2.0, 1.75, 1.8), 34.0)
	cue(next - 0.9, _raise_sword)

	# The blow falls, and somebody else stands in its way.
	cue(next + 0.5, _rush_in)
	cue(next + 0.78, _swing)
	cue(next + 1.0, _block)
	cut(next + 1.0, Vector3(1.9, 1.3, 7.2), Vector3(2.0, 1.4, 2.0), 31.0)
	next = say(next + 2.3, "rescue_who")
	push_in(next, Vector3(3.7, 1.3, 6.8), Vector3(2.9, 1.3, 2.0), 29.0, 4.0)
	next = say(next + 0.1, "rescue_nobody")
	cut(next, Vector3(0.6, 1.0, 7.4), Vector3(1.6, 1.6, 2.0), 32.0)
	next = say(next + 0.1, "rescue_break")
	cue(next - 1.1, _press_down)
	cue(next + 0.1, _crack)

	# His darkness brings down the burning front of a house between them.
	cut(next + 0.9, Vector3(2.0, 3.0, 13.5), Vector3(2.0, 2.1, 0.0), 38.0)
	cue(next + 1.0, _drop_wall)
	cue(next + 2.0, _part_them)
	next += 2.9
	push_in(next, Vector3(5.8, 1.5, 9.0), Vector3(5.0, 1.4, 0.6), 34.0, 4.0)
	cue(next + 0.2, _gather_langit)
	cue(next + 1.8, _turn_to_her)
	next = say(next + 2.0, "rescue_leave")
	cue(next - 0.2, _carry_her)
	glide(next, Vector3(7.4, 1.7, 10.5), Vector3(8.0, 1.5, 0.6), 36.0, 2.4)
	next += 2.0
	push_in(next, Vector3(-0.6, 1.2, 8.4), Vector3(-0.2, 1.6, 1.8), 32.0, 5.0)
	cue(next, _look_after_them)
	next = say(next + 0.4, "rescue_run")
	cue(next - 0.3, screen.cover.bind(Color.BLACK, 0.8))
	return next + 0.6


func build() -> void:
	screen.reveal(0.6)
	Audio.play_music("magellan", 0.8)
	Audio.play_ambience("shore_fire", -5.0)
	camera.cut(Vector3(0.6, 1.2, 9.8), Vector3(1.4, 1.5, 1.6), 33.0)
	add_child(BattleField.new())
	_magellan = spawn("magellan", Vector3(-1.6, 0.0, 2.0), BattleCast.MAGELLAN_SIZE)
	_amihan = spawn("amihan", BattleCast.AMIHAN_AT)
	_langit = spawn("langit", LANGIT_AT)
	_kaito = spawn("kaito", Vector3(12.0, 0.0, 2.2))
	_kaito.hide()
	_amihan.act(&"fall")
	_amihan.frame = 3
	_langit.act(&"down")
	_langit.frame = 3


func _approach() -> void:
	_magellan.travel(MAGELLAN_AT, 2.6, &"walk")
	_footsteps(0.52, 1.0, 0.7)


func _raise_sword() -> void:
	_magellan.act(&"cast")
	Audio.play_sfx("rift", -3.0, 0.8)
	_aura = Effects.rift(1.0)
	_aura.position = _magellan.position + Vector3(0, 0.05, -1.2)
	add_child(_aura)


func _rush_in() -> void:
	_kaito.show()
	Audio.play_sfx("wing", 0.0, 1.7)
	_kaito.travel(KAITO_AT, 0.5, &"run", &"block")


func _swing() -> void:
	_magellan.act(&"attack", 1.8)
	Audio.play_sfx("heavy_swing", 2.0)


func _block() -> void:
	_kaito.act(&"block")
	_magellan.pause()
	_magellan.frame = BLOW
	_aura.emitting = false
	Audio.play_music("standoff", 0.3)
	Audio.play_sfx("clash", 4.0, 0.8)
	Audio.play_sfx("sword_hit", 0.0, 1.3)
	screen.flash(Color.WHITE, 0.5)
	camera.shake(1.1)
	_sparks()
	Effects.dust_ring(self, KAITO_AT + Vector3(0, 0.1, 0), 0.7)


## Where the blades meet.
func _sparks() -> void:
	Effects.hit_sparks(self, KAITO_AT + Vector3(-0.6, 1.5, 0.4))


func _press_down() -> void:
	Audio.play_sfx("dark_pulse", 2.0)
	camera.shake(0.4)
	Effects.dark_burst(self, MAGELLAN_AT + Vector3(0.4, 1.4, -0.6), 0.8)
	var push: Tween = create_tween().set_parallel()
	push.tween_property(_kaito, "position:x", KAITO_AT.x + 0.35, 1.1)
	push.tween_property(_magellan, "position:x", MAGELLAN_AT.x + 0.35, 1.1)


func _crack() -> void:
	Audio.play_sfx("sword_crack", 4.0)
	_kaito.flash(Color(2.0, 1.6, 2.6), 0.4)
	_sparks()


func _drop_wall() -> void:
	_magellan.act(&"attack", 1.6)
	Audio.play_sfx("dark_slash", 2.0, 0.8)
	Magic.slash(self, MAGELLAN_AT + Vector3(0.9, 1.6, 0.0), Vector3(3.2, 7.0, -4.0), 1.7, 0.5, 0.2)
	var wall: Node3D = Ruins.burning_wall()
	wall.position = Vector3(2.35, 0.0, -4.4)
	wall.rotation.x = -0.12
	add_child(wall)
	var fall: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_interval(0.3)
	fall.tween_property(wall, "rotation:x", PI / 2.0 - 0.03, 0.75)


func _part_them() -> void:
	Audio.play_sfx("explosion", 2.0, 0.8)
	Audio.play_sfx("body_fall", 4.0, 0.7)
	Audio.play_sfx("flame", 0.0)
	camera.shake(1.5)
	for z: float in [-2.4, 0.0, 2.0]:
		Effects.dust_ring(self, Vector3(2.35, 0.2, z), 0.7)
	_magellan.travel(Vector3(-0.6, 0.0, 2.0), 0.5, &"idle")
	_magellan.face(1.0)
	_kaito.act(&"idle")
	create_tween().tween_property(_kaito, "position:x", 4.6, 0.25)


## Langit has no strength left for a body. What remains hides in the moonstone.
func _gather_langit() -> void:
	Audio.play_music("sky_battle", 0.8)
	Audio.play_sfx("summon", 0.0, 0.8)
	_langit.flash(Color(6, 6, 7), 0.8)
	Magic.white_burst(self, LANGIT_AT + Vector3(-0.6, 0.6, 0.8), 1.3)
	var away: Tween = create_tween()
	away.tween_property(_langit, "scale", Vector3.ONE * 0.1, 0.5)
	away.tween_callback(_langit.hide)
	for index: int in 3:
		var light: GPUParticles3D = Magic.white_ball(0.8)
		light.position = LANGIT_AT + Vector3(-1.2 + 0.6 * index, 0.6, 0.8)
		add_child(light)
		var drift: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		drift.tween_interval(0.35 + 0.18 * index)
		drift.tween_property(light, "position", BattleCast.AMIHAN_AT + Vector3(-0.5, 1.1, 0.3), 0.8)
		drift.tween_callback(light.set_emitting.bind(false))
		drift.tween_interval(0.5)
		drift.tween_callback(light.queue_free)


func _turn_to_her() -> void:
	_kaito.travel(Vector3(4.7, 0.0, 2.0), 0.2, &"run", &"kneel")
	_kaito.face(-1.0)


func _carry_her() -> void:
	_amihan.hide()
	Audio.play_sfx("cloth_hit", -4.0, 1.3)
	_kaito.travel(Vector3(14.5, 0.0, 2.6), 3.0, &"carry", &"carry")
	_footsteps(0.3, -3.0, 1.15)


func _look_after_them() -> void:
	Audio.play_music("magellan", 0.8)
	_magellan.act(&"idle")
	_magellan.face(1.0)


func _footsteps(every: float, volume: float, pitch: float) -> void:
	var steps: Tween = create_tween().set_loops(5)
	steps.tween_callback(Audio.play_sfx.bind("footstep", volume, pitch))
	steps.tween_interval(every)
