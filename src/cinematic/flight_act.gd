extends Act
## Langit burns the ships at sea. Magellan answers with a slash that splits the sky.

const HOME: Vector3 = Vector3(4.2, 5.4, 0.0)
## Langit's mouth, seen from her origin.
const MOUTH: Vector3 = Vector3(-2.78, 0.22, 0.2)
const FLEET: Array[Vector4] = [
	Vector4(-9.5, 0.0, -8.0, 1.0),
	Vector4(-20.0, 0.0, -20.0, 1.05),
	Vector4(1.0, 0.0, -30.0, 1.1),
	Vector4(-32.0, 0.0, -36.0, 1.1),
]
## The frame in which her wings are up, to pass low over the water.
const GLIDE: int = 3
const DECK_AT: Vector3 = Vector3(70.0, 3.0, 0.0)

var _langit: SpriteActor
var _ships: Array[Galleon] = []
var _magellan: SpriteActor
var _home: Vector3 = Vector3(18.0, 9.0, 2.0)
var _time: float = 0.0


func schedule(start: float) -> float:
	cue(start + 0.1, _fly_to.bind(HOME, 2.6))
	glide(start + 0.1, Vector3(1.0, 4.4, 17.5), Vector3(-0.5, 4.2, -3.0), 42.0, 3.4)
	for index: int in 13:
		cue(start + 1.2 + index * 0.55, _shoot_up.bind(index))
	cue(start + 2.4, _dodge)
	var next: float = say(start + 2.6, "amihan_ships")
	cue(next - 0.2, _blast.bind(0))
	next = say(next + 1.5, "captain_dragon")
	cue(next - 1.2, _dodge)
	cue(next + 0.4, _blast.bind(1))
	glide(next + 0.4, Vector3(3.0, 4.0, 18.0), Vector3(-3.0, 3.6, -8.0), 42.0, 2.0)
	next = say(next + 1.8, "amihan_last")
	cue(next - 0.2, _blast.bind(2))
	cue(next + 1.1, _blast.bind(3))

	# Magellan watches from the deck of his ship on the shore.
	next += 2.7
	push_in(next, DECK_AT + Vector3(0.8, 1.2, 6.6), DECK_AT + Vector3(0.3, 1.35, 0), 30.0, 5.2)
	cue(next, Audio.play_music.bind("magellan", 0.8))
	cue(next + 0.3, _draw_sword)
	next = say(next + 0.4, "magellan_sky")
	cue(next - 0.7, _swing)
	cut(next, Vector3(0.0, 4.6, 19.0), Vector3(-0.6, 5.4, 0.0), 44.0)
	cue(next + 0.05, _slash_sky)
	cue(next + 0.2, _dive_under)
	cue(next + 1.5, _slash_again)
	cue(next + 1.6, _climb_over)
	next = say(next + 2.8, "amihan_beach")
	cue(next - 0.6, _dive)
	cue(next + 0.4, screen.cover.bind(Color(1.0, 0.5, 0.25), 0.5))
	return next + 0.9


func build() -> void:
	Audio.play_music("sky_battle", 0.5)
	Audio.play_ambience("wind", -8.0)
	camera.cut(Vector3(6.0, 6.5, 14.0), Vector3(3.0, 6.0, 0.0), 40.0)
	add_child(SeaStage.new(Weather.burning(), -9.0))
	for place: Vector4 in FLEET:
		_ships.append(ship(Vector3(place.x, place.y, place.z), place.w))
	ShipDeck.build(self, DECK_AT, 12.0)
	_magellan = spawn("magellan", DECK_AT, 1.15)
	_magellan.act(&"wait")
	_langit = spawn("langit_ride", _home)


func _process(delta: float) -> void:
	if _langit == null:
		return
	_time += delta
	_langit.position = _home + Vector3(sin(_time * 0.9) * 0.25, sin(_time * 2.1) * 0.2, 0.0)


func _fly_to(to: Vector3, time: float) -> void:
	var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "_home", to, time)
	Audio.play_sfx("wing", -2.0, 0.8)


func _shoot_up(index: int) -> void:
	var miss: Vector3 = _home + Vector3(5.0, 3.0 - 2.2 * (index % 4), 3.0)
	_ships[index % _ships.size()].fire(index, miss, 0.95)


func _dodge() -> void:
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	for offset: Vector3 in [Vector3(0.8, 1.5, 0), Vector3(-0.4, -1.0, 0), Vector3.ZERO]:
		tween.tween_property(self, "_home", HOME + offset, 0.45)
	camera.shake(0.25)


## A white beam from her mouth sinks one ship.
func _blast(index: int) -> void:
	_langit.act(&"breathe")
	var target: Vector3 = _ships[index].middle()
	Audio.play_sfx("white_blast", 1.0, 1.05 - 0.05 * index)
	Magic.beam(self, _langit.position + MOUTH, target, 1.5, 0.55)
	camera.shake(0.35)
	var tween: Tween = create_tween()
	tween.tween_interval(0.18)
	tween.tween_callback(_hit_ship.bind(index))
	tween.tween_interval(0.7)
	tween.tween_callback(_langit.act.bind(&"fly"))


func _hit_ship(index: int) -> void:
	Magic.white_burst(self, _ships[index].middle(), 2.0)
	_ships[index].sink()
	camera.shake(0.6)


func _draw_sword() -> void:
	_magellan.act(&"draw")
	Audio.play_sfx("clash", -3.0, 0.7)


func _swing() -> void:
	_magellan.act(&"attack")
	Audio.play_sfx("dark_slash", 3.0)
	Effects.dark_burst(self, DECK_AT + Vector3(1.0, 1.4, 0.3), 1.0)


func _slash_sky() -> void:
	Audio.play_sfx("dark_slash", 2.0, 0.8)
	camera.shake(0.8)
	screen.flash(Color(0.5, 0.2, 0.75, 0.8), 0.5)
	Magic.slash(self, Vector3(-13.0, 3.7, 1.0), Vector3(17.0, 13.7, 1.0), 3.0, 1.25)


## The first slash passes just above them, the second just below.
func _dive_under() -> void:
	Audio.play_sfx("wing", 3.0)
	_langit.hold(&"fly", GLIDE)
	_swerve(HOME + Vector3(-0.6, -2.4, 0), 0.4)
	var roll: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	roll.tween_property(_langit, "rotation:z", 0.5, 0.3)
	roll.tween_property(_langit, "rotation:z", -0.4, 0.9)
	roll.tween_property(_langit, "rotation:z", 0.0, 0.8)
	roll.tween_callback(_langit.act.bind(&"fly"))


func _climb_over() -> void:
	Audio.play_sfx("wing", 3.0, 1.1)
	_swerve(HOME + Vector3(0.6, 3.9, 0), 0.5).tween_property(self, "_home", HOME, 1.1)


func _swerve(to: Vector3, time: float) -> Tween:
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "_home", to, time)
	return tween


func _slash_again() -> void:
	Audio.play_sfx("dark_slash", 0.0, 1.0)
	camera.shake(0.6)
	Magic.slash(self, Vector3(-14.0, 11.5, -3.0), Vector3(16.0, -2.0, -1.0), 2.5, 1.2)


func _dive() -> void:
	Audio.play_sfx("dragon_roar", -3.0, 1.1)
	_langit.hold(&"fly", GLIDE)
	var tween: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(
		Tween.EASE_IN
	)
	tween.tween_property(self, "_home", Vector3(-15.0, 3.0, 5.0), 1.5)
	tween.tween_property(_langit, "rotation:z", 0.5, 1.0)
