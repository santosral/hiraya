extends Act
## Dawn on the river bank. Langit is weak but alive, Kaito gives his name, and they set out.

const FIRE_AT: Vector3 = Vector3(0.0, 0.0, 0.2)
const AMIHAN_AT: Vector3 = Vector3(1.3, 0.0, 0.7)
const KAITO_AT: Vector3 = Vector3(-1.5, 0.0, 0.6)

var _amihan: SpriteActor
var _kaito: SpriteActor
var _glow: GPUParticles3D


func schedule(start: float) -> float:
	glide(start + 0.1, Vector3(0.0, 2.2, 10.5), Vector3(0.0, 1.3, 0.0), 34.0, 4.0)
	cue(start + 2.4, _wake)
	var next: float = say(start + 2.6, "camp_wake")
	push_in(next, Vector3(-0.9, 1.3, 7.4), Vector3(-1.2, 1.0, 0.5), 30.0, 3.0)
	next = say(next + 0.1, "camp_easy")
	push_in(next, Vector3(1.0, 1.7, 7.0), Vector3(1.0, 1.4, 0.6), 28.0, 6.4)
	cue(next + 0.2, _shine)
	next = say(next + 1.0, "camp_light")
	push_in(next, Vector3(0.6, 1.5, 8.0), Vector3(0.0, 1.2, 0.5), 32.0, 3.6)
	next = say(next + 0.1, "camp_why")
	cue(next - 0.2, _stand)
	push_in(next, Vector3(-1.0, 1.5, 7.6), Vector3(-1.3, 1.25, 0.5), 30.0, 8.2)
	next = say(next + 0.2, "camp_name")
	cue(next, _show_sword)
	next = say(next + 0.6, "camp_sword")
	cue(next, _put_away)
	push_in(next, Vector3(1.6, 1.5, 7.4), Vector3(1.2, 1.3, 0.6), 30.0, 5.4)
	next = say(next + 0.2, "camp_cainta")
	cut(next, Vector3(0.6, 2.2, 11.0), Vector3(0.6, 1.5, 0.0), 34.0)
	cue(next + 0.2, _set_out)
	next = say(next + 0.2, "camp_go")
	glide(
		next - 3.0, RoadCamera.offset(), Vector3(0.0, RoadCamera.LOOK_UP, 0.0), RoadCamera.VIEW, 3.2
	)
	return next + 0.7


func build() -> void:
	screen.reveal(1.2)
	Audio.play_music("tondo", 1.5)
	Audio.play_ambience("river", -3.0)
	camera.cut(Vector3(-2.0, 3.4, 13.0), Vector3(-0.4, 1.8, -2.0), 36.0)
	add_child(RoadStage.new())
	var wood: StandardMaterial3D = Scenery.surface("timber")
	for turn: float in [0.3, 1.4, 2.5]:
		Scenery.column(
			self, 0.07, 0.9, FIRE_AT + Vector3.UP * 0.08, wood, Vector3(PI / 2.0, turn, 0.0)
		)
	var fire: Node3D = Effects.fire(0.4, true)
	fire.position = FIRE_AT + Vector3.UP * 0.1
	add_child(fire)
	_amihan = spawn("amihan", AMIHAN_AT)
	_amihan.act(&"fall")
	_amihan.frame = 3
	_kaito = spawn("kaito", KAITO_AT)
	_kaito.act(&"kneel")
	_kaito.face(1.0)


func _wake() -> void:
	_amihan.act(&"idle")


## Langit answers from inside the moonstone.
func _shine() -> void:
	Audio.play_sfx("summon", -8.0, 1.5)
	_glow = Magic.rising_light(0.25)
	_glow.position = AMIHAN_AT + Vector3(-0.68, 1.45, 0.2)
	add_child(_glow)
	Particles.light_flash(self, _glow.position, Magic.WHITE_LIGHT, 3.0, 4.0)


func _stand() -> void:
	_glow.emitting = false
	_kaito.act(&"rest")


func _show_sword() -> void:
	_kaito.act(&"idle")
	Audio.play_sfx("clash", -10.0, 1.5)


func _put_away() -> void:
	_kaito.act(&"rest")
	Audio.play_sfx("menu_confirm", -10.0, 0.6)


## They end up where the player takes over.
func _set_out() -> void:
	_amihan.travel(RoadMap.CAMP + Vector3(0.6, 0, 1.0), 2.6, &"walk")
	_kaito.travel(RoadMap.CAMP + Vector3(-0.6, 0, 1.0), 2.6, &"walk", &"rest")
	_amihan.face(1.0)
