extends Act
## The armada crosses the sea, its knights arm themselves, and Magellan waits on the bow.

const DECK_AT: Vector3 = Vector3(70.0, 3.0, 0.0)
const BOW_AT: Vector3 = Vector3(100.0, 3.0, 0.0)
const FLEET: Array[Vector4] = [
	Vector4(-3.0, 0.0, 0.0, 1.0),
	Vector4(-15.0, 0.0, -13.0, 1.0),
	Vector4(9.0, 0.0, -18.0, 1.0),
	Vector4(-4.0, 0.0, -34.0, 1.1),
	Vector4(26.0, 0.0, -38.0, 1.1),
	Vector4(-34.0, 0.0, -36.0, 1.1),
	Vector4(62.0, 0.0, -20.0, 1.0),
	Vector4(86.0, 0.0, -27.0, 1.0),
	Vector4(108.0, 0.0, -24.0, 1.0),
]

var _knights: Array[SpriteActor] = []
var _magellan: SpriteActor


func schedule(start: float) -> float:
	glide(start + 0.1, Vector3(3.0, 7.0, 27.0), Vector3(0.0, 4.0, -10.0), 44.0, 8.0)
	var next: float = say(start + 1.0, "tale_armada")

	var eyes: Vector3 = DECK_AT + Vector3(0, 1.0, 0)
	cut(next, eyes + Vector3(-6.4, 0.8, 7.6), eyes + Vector3(-5.6, 0.1, 0), 30.0)
	glide(next + 0.05, eyes + Vector3(4.6, 0.7, 7.0), eyes + Vector3(4.6, 0.1, 0), 30.0, 7.6)
	for index: int in 6:
		cue(next + 0.7 + index * 1.05, _ready_weapon.bind(index))
	next = say(next + 0.3, "tale_knights")

	# From the greatsword at his waist, up to his eyes, then the whole figure on the bow.
	var waist: Vector3 = BOW_AT + Vector3(-0.35, 0.85, 0.0)
	cut(next, waist + Vector3(0.0, 0.0, 4.4), waist, 22.0)
	sound(next, "war_drum", 2.0)
	glide(next + 1.9, BOW_AT + Vector3(0.2, 1.6, 4.4), BOW_AT + Vector3(0.05, 1.42, 0), 20.0, 1.9)
	sound(next + 1.9, "war_drum", 2.0)
	cut(next + 4.6, BOW_AT + Vector3(2.4, 0.7, 9.0), BOW_AT + Vector3(1.6, 1.9, 0), 38.0)
	sound(next + 4.6, "rift", -2.0)
	cue(next + 4.6, _show_darkness)
	next = say(next + 0.3, "tale_magellan")
	next = say(next, "captain_range")
	glide(next, BOW_AT + Vector3(0.9, 1.5, 5.4), BOW_AT + Vector3(0.4, 1.35, 0), 26.0, 3.6)
	next = say(next + 0.1, "magellan_order")
	cue(next - 0.2, screen.cover.bind(Color.BLACK, 0.4))
	return next + 0.4


func build() -> void:
	screen.reveal(1.0)
	Audio.play_music("magellan", 1.5)
	Audio.play_ambience("waves", -6.0)
	camera.cut(Vector3(-9.0, 1.1, 13.0), Vector3(-1.0, 3.2, -4.0), 40.0)
	add_child(SeaStage.new(Weather.armada(), 2.6))
	for place: Vector4 in FLEET:
		ship(Vector3(place.x, place.y, place.z), place.w)
	ShipDeck.build(self, DECK_AT, 24.0)
	ShipDeck.build(self, BOW_AT, 9.0)
	for index: int in 6:
		var kind: String = "knight_gun" if index % 2 == 1 else "knight_sword"
		_knights.append(
			spawn(kind, DECK_AT + Vector3(-6.0 + index * 2.3, 0, 0.3 - 0.5 * (index % 2)))
		)
		spawn("knight_gun", DECK_AT + Vector3(-7.0 + index * 2.3, 0, -1.9))
	_magellan = spawn("magellan", BOW_AT, 1.15)
	_magellan.act(&"wait")


func _ready_weapon(index: int) -> void:
	_knights[index].act_once(&"attack")
	Audio.play_sfx("clash", -9.0, 0.9 + 0.06 * index)


func _show_darkness() -> void:
	camera.shake(0.25)
	Effects.dark_burst(self, BOW_AT + Vector3(0, 1.0, -0.9), 1.3)
	var aura: GPUParticles3D = Effects.rift(0.8)
	aura.position = BOW_AT + Vector3(0, 0.05, -1.0)
	add_child(aura)
