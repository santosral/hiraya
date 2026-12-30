extends Act
## Amihan lands in front of Magellan. They talk, and he draws his sword.

## The frame in which her wings are up.
const GLIDE: int = 3
const LANDING: Vector3 = Vector3(6.6, 1.55, -0.6)

var cast: BattleCast

var _langit: SpriteActor


func schedule(start: float) -> float:
	cue(start + 0.2, _swoop)
	glide(start + 0.2, Vector3(2.0, 3.2, 15.0), Vector3(2.6, 2.4, 0.0), 38.0, 2.2)
	cue(start + 2.0, _touch_down)
	cue(start + 3.1, _dismount)
	cue(start + 4.4, _part)
	cue(start + 5.0, _send_magellan)
	glide(start + 5.2, Vector3(-3.6, 1.9, 10.4), Vector3(-3.4, 1.4, 0.8), 32.0, 1.6)
	sound(start + 5.4, "war_drum", 0.0)
	sound(start + 6.4, "war_drum", 0.0)
	sound(start + 7.4, "war_drum", 0.0)
	push_in(start + 8.0, Vector3(2.8, 1.7, 8.9), Vector3(3.7, 1.3, 1.4), 28.0, 3.4)
	var next: float = say(start + 8.2, "amihan_home")
	push_in(next, Vector3(-1.6, 1.6, 9.0), Vector3(-2.6, 1.4, 1.6), 28.0, 6.4)
	next = say(next + 0.1, "magellan_shore")
	push_in(next, Vector3(3.0, 1.5, 8.0), Vector3(3.8, 1.35, 1.4), 27.0, 4.5)
	next = say(next + 0.1, "amihan_name")
	cut(next, Vector3(-1.4, 1.2, 8.4), Vector3(-2.3, 1.45, 1.6), 30.0)
	glide(next + 0.05, Vector3(-1.8, 1.3, 7.2), Vector3(-2.4, 1.5, 1.6), 30.0, 5.0)
	cue(next + 2.4, _draw_sword)
	next = say(next + 0.1, "magellan_drowned")
	glide(next, Vector3(0.6, 2.0, 12.5), Vector3(0.6, 1.3, 1.0), 36.0, 0.9)
	cue(next + 0.1, cast_ready)
	cue(next + 1.3, screen.flash.bind(Color.WHITE, 0.9))
	return next + 1.35


func build() -> void:
	screen.flash(Color(1.0, 0.5, 0.25), 1.0)
	Audio.play_music("standoff", 0.6)
	Audio.play_ambience("shore_fire", -4.0)
	camera.cut(Vector3(-1.0, 4.6, 18.0), Vector3(1.0, 4.4, -2.0), 40.0)
	add_child(BattleField.new())
	cast = BattleCast.new()
	add_child(cast)
	cast.amihan.hide()
	cast.magellan.hide()
	_langit = spawn("langit_ride", Vector3(15.0, 13.0, -4.0))
	_langit.rotation.z = 0.35
	_langit.hold(&"fly", GLIDE)


func cast_ready() -> void:
	cast.amihan.act(&"cast")


func _swoop() -> void:
	Audio.play_sfx("wing", 0.0, 0.7)
	var tween: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(
		Tween.EASE_IN
	)
	tween.tween_property(_langit, "position", LANDING + Vector3(0, 0.4, 0), 1.8)
	tween.tween_property(_langit, "rotation:z", 0.0, 1.8)


func _touch_down() -> void:
	_langit.queue_free()
	_langit = spawn("langit", LANDING)
	Audio.play_sfx("landing", 3.0)
	camera.shake(1.0)
	Effects.dust_ring(self, Vector3(6.0, 0.2, 0.4), 1.6)


## Amihan jumps down from the saddle and steps forward.
func _dismount() -> void:
	var amihan: SpriteActor = cast.amihan
	amihan.position = Vector3(5.8, 2.3, 1.0)
	amihan.show()
	var jump: Tween = create_tween()
	jump.tween_property(amihan, "position:y", 2.8, 0.2).set_ease(Tween.EASE_OUT)
	jump.tween_property(amihan, "position:y", 0.0, 0.35).set_ease(Tween.EASE_IN)
	jump.tween_callback(Effects.dust_ring.bind(self, Vector3(5.2, 0.1, 1.2), 0.35))
	jump.tween_callback(amihan.travel.bind(BattleCast.AMIHAN_AT, 1.2, &"walk"))
	create_tween().tween_property(amihan, "position:x", 5.2, 0.55)


## Langit goes back into the light, to wait for her call.
func _part() -> void:
	Audio.play_sfx("summon", -4.0, 1.3)
	Magic.white_burst(self, LANDING + Vector3(-0.4, 1.4, 0.8), 1.7)
	_langit.flash(Color(6, 6, 7), 0.4)
	var tween: Tween = create_tween()
	tween.tween_property(_langit, "scale", Vector3(0.15, 1.8, 1.0), 0.35)
	# Stretches up from her feet, not into the ground.
	tween.parallel().tween_property(_langit, "position:y", LANDING.y * 1.8, 0.35)
	tween.tween_callback(_langit.hide)


func _send_magellan() -> void:
	cast.magellan.show()
	cast.magellan.position = Vector3(-7.6, 0, 1.2)
	cast.magellan.travel(BattleCast.MAGELLAN_AT, 2.6, &"stride", &"wait")


func _draw_sword() -> void:
	cast.magellan.act(&"draw")
	Audio.play_sfx("sword_draw", 2.0, 0.7)
	Audio.play_sfx("rift", -4.0)
	Effects.dark_burst(self, BattleCast.MAGELLAN_AT + Vector3(-0.2, 1.2, -1.6), 0.9)
