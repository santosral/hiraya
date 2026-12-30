extends Act
## Cannon fire falls on Tondo, a ship lands, and knights fight their way through the beach.

const SHORE: Vector3 = Vector3(-13.6, -0.35, -2.6)
const RAMP: Vector3 = Vector3(-8.6, 0.0, -1.4)
const LINE: Array[Vector3] = [
	Vector3(0.6, 0, 1.4),
	Vector3(-0.6, 0, -0.4),
	Vector3(1.6, 0, 2.6),
	Vector3(1.4, 0, -1.8),
	Vector3(3.0, 0, 0.4),
	Vector3(3.6, 0, -2.6),
]

var _village: TondoStage
var _lander: Galleon
var _fleet: Array[Galleon] = []
var _warriors: Array[SpriteActor] = []
var _knights: Array[SpriteActor] = []
var _raja: SpriteActor
var _amihan: SpriteActor


func schedule(start: float) -> float:
	# The bombardment.
	for index: int in 9:
		cue(start + 0.3 + index * 0.5, _bombard.bind(index))
	cut(start + 2.3, Vector3(9.0, 3.4, 13.5), Vector3(9.5, 2.4, -5.0), 40.0)
	cut(start + 5.0, Vector3(-3.0, 2.6, 13.5), Vector3(-7.6, 1.9, -2.0), 40.0)

	# One ship drives onto the sand while the others keep firing.
	cue(start + 4.6, _beach_ship)
	sound(start + 6.6, "landing", 3.0)
	cue(start + 6.6, camera.shake.bind(1.2))
	for index: int in 14:
		cue(start + 7.2 + index * 1.2, _bombard.bind(index + 9))
	var next: float = say(start + 6.9, "captain_land")
	for index: int in 9:
		cue(start + 7.4 + index * 0.42, _land_knight.bind(index))

	for index: int in 12:
		cue(start + 7.0 + index * 0.55, _loose_arrow.bind(index))

	# The clash, from close by.
	glide(next, Vector3(-1.6, 1.9, 10.0), Vector3(-0.6, 1.3, 0.0), 36.0, 2.0)
	cue(next + 0.3, _charge)
	for index: int in 20:
		cue(next + 1.7 + index * 0.3, _trade_blows.bind(index))
	next = say(next + 2.0, "raja_hold")
	for index: int in LINE.size():
		cue(next + 0.4 + index * 0.8, _fell_warrior.bind(index))
	cut(next + 1.6, Vector3(5.5, 2.4, 12.5), Vector3(3.6, 1.8, -2.0), 38.0)
	for index: int in 3:
		cue(next + 1.4 + index * 0.9, _ignite.bind(index))
	cue(next + 2.6, _push_on)
	cue(next + 3.0, _bring_amihan)
	next = say(next + 4.6, "raja_wake")
	cue(next, screen.flash.bind(Color(1.0, 0.8, 0.6), 0.5))
	return next + 0.1


func build() -> void:
	screen.flash(Color(1.0, 0.8, 0.5), 0.5)
	Audio.play_music("assault", 0.4)
	camera.cut(Vector3(-4.0, 3.4, 15.0), Vector3(-7.0, 2.4, -12.0), 40.0)
	_village = TondoStage.new(Weather.armada())
	add_child(_village)
	for place: Vector3 in [
		Vector3(-16, -0.35, -18), Vector3(-26, -0.35, -28), Vector3(-7, -0.35, -36)
	]:
		_fleet.append(ship(place))
	_lander = ship(SHORE + Vector3(-17.0, 0, -3.0))
	for index: int in LINE.size():
		_warriors.append(spawn("archer" if index % 3 == 2 else "warrior", LINE[index]))
	_raja = spawn("raja", Vector3(6.2, 0, 0.8))
	_raja.act(&"cheer")


## The first shells hit the village, later ones the sand and the shallows.
func _bombard(index: int) -> void:
	var gunner: Galleon = _fleet[index % _fleet.size()]
	var hits_house: bool = index % 3 == 1 and index < 9
	var target: Vector3 = Vector3(
		-4.0 + fmod(index * 5.3, 17.0), 0.2, -7.0 + fmod(index * 3.1, 4.0)
	)
	if hits_house:
		var spot: Vector4 = TondoStage.HOUSES[index / 3]
		target = Vector3(spot.x, 2.8 * spot.w, spot.z + 1.2)
	gunner.fire(index, target, 1.3, _shell_lands.bind(target, index / 3 if hits_house else -1))


func _shell_lands(at: Vector3, house: int) -> void:
	Effects.explosion(self, at, 0.9)
	Effects.dust_ring(self, Vector3(at.x, 0.1, at.z), 0.8)
	Audio.play_sfx("explosion", -4.0, randf_range(0.85, 1.15))
	camera.shake(0.45)
	if house >= 0:
		_village.ignite(house)


func _ignite(index: int) -> void:
	_village.ignite(index + 3)
	Audio.play_sfx("flame", -6.0)


func _beach_ship() -> void:
	_lander.sail_to(SHORE, 2.4)


func _land_knight(index: int) -> void:
	var kind: String = "knight_gun" if index % 3 == 2 else "knight_sword"
	var knight: SpriteActor = spawn(kind, RAMP + Vector3(-0.8, 1.2, 0.0))
	_knights.append(knight)
	create_tween().tween_property(knight, "position:y", 0.0, 0.3).set_ease(Tween.EASE_IN)
	var at: Vector3 = Vector3(-6.6 + 0.8 * (index % 3), 0, -2.0 + 0.62 * index)
	if kind == "knight_gun":
		at = Vector3(-5.4, 0, -1.4 + 0.5 * index)
	knight.travel(at, 1.1)


func _loose_arrow(index: int) -> void:
	var archer: SpriteActor = _warriors[2 if index % 2 == 0 else 5]
	if archer.animation == &"fall":
		return
	archer.act_once(&"attack")
	var target: Vector3 = Vector3(-6.5 + 0.35 * (index % 5), 0.06, -1.2 + 0.7 * (index % 3))
	Arrow.shoot(self, archer.position + Vector3(-0.5, 1.15, 0.2), target, 0.55)
	Audio.play_sfx("slash", -12.0, 1.7)


func _charge() -> void:
	for index: int in _knights.size():
		var knight: SpriteActor = _knights[index]
		if knight.sprite_frames.has_animation(&"walk") and index % 3 != 2:
			var foe: Vector3 = LINE[index % LINE.size()]
			knight.travel(foe + Vector3(-1.15, 0, 0.12 * (index % 2)), 1.3)
	for index: int in _warriors.size():
		if index % 3 != 2:
			_warriors[index].travel(LINE[index] + Vector3(-0.1, 0, 0), 0.8)


func _trade_blows(index: int) -> void:
	var knight: SpriteActor = _knights[index % _knights.size()]
	if knight.animation == &"fall":
		return
	knight.act_once(&"attack")
	var is_gun: bool = index % 3 == 2
	Audio.play_sfx("gunshot" if is_gun else "clash", -5.0, randf_range(0.9, 1.1))
	Effects.hit_sparks(self, knight.position + Vector3(0.95, 1.05, 0.3))
	var warrior: SpriteActor = _warriors[index % _warriors.size()]
	if warrior.animation != &"fall":
		warrior.act_once(&"attack")
	# Some knights fall too.
	if index in [6, 13]:
		knight.act(&"fall")


func _fell_warrior(index: int) -> void:
	_warriors[index].act(&"fall")
	Effects.hit_sparks(self, _warriors[index].position + Vector3(0, 0.9, 0.3))
	Audio.play_sfx("slash" if index % 2 == 0 else "gunshot", -4.0)
	camera.shake(0.2)


## The knights who still stand run on toward the houses.
func _push_on() -> void:
	for index: int in _knights.size():
		var knight: SpriteActor = _knights[index]
		if knight.animation != &"fall":
			knight.travel(Vector3(0.4 + 0.42 * index, 0, -4.2 + 0.55 * index), 2.6)


func _bring_amihan() -> void:
	_raja.act(&"idle")
	_raja.face(1.0)
	_amihan = spawn("amihan", Vector3(12.5, 0, 1.6))
	_amihan.travel(Vector3(7.7, 0, 1.4), 1.4, &"walk")
