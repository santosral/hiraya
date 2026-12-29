extends Act
## Tondo sees the ships. People run, and Raja Alon calls his warriors.

const RAJA_AT: Vector3 = Vector3(3.4, 0.0, 0.4)
const RANKS: Array[Vector3] = [
	Vector3(0.6, 0, 1.4),
	Vector3(-0.6, 0, 0.0),
	Vector3(-1.6, 0, 1.6),
	Vector3(0.8, 0, -1.6),
	Vector3(-2.4, 0, -1.0),
	Vector3(-3.4, 0, 0.8),
]

var _raja: SpriteActor
var _warriors: Array[SpriteActor] = []


func schedule(start: float) -> float:
	sound(start, "agong", 2.0)
	sound(start + 3.4, "agong", -3.0)
	glide(start + 0.1, Vector3(-3.0, 3.4, 15.0), Vector3(-9.0, 2.6, -16.0), 32.0, 2.4)
	var next: float = say(start + 0.9, "lookout_ships")
	cut(next, Vector3(9.5, 2.6, 13.0), Vector3(8.0, 1.8, -2.0), 38.0)
	glide(next + 0.05, Vector3(6.2, 2.2, 11.5), Vector3(4.6, 1.6, 0.0), 34.0, 3.4)
	cue(next + 1.2, _enter_raja)
	next = say(next + 3.0, "raja_call")
	cue(next - 2.6, _muster)
	for index: int in 5:
		sound(next - 2.4 + index * 0.5, "war_drum", -2.0)
	glide(next - 2.4, Vector3(0.6, 2.5, 13.5), Vector3(0.6, 1.5, 0.0), 36.0, 2.2)
	next = say(next + 0.2, "raja_steel")
	cue(next - 0.15, _cheer)
	glide(next - 0.1, Vector3(-3.6, 1.0, 8.5), Vector3(0.2, 1.5, 0.0), 38.0, 2.6)
	next = say(next, "warriors_shout")
	return next + 0.3


func build() -> void:
	screen.reveal(0.5)
	Audio.play_music("war", 0.8)
	Audio.play_ambience("waves", -9.0)
	camera.cut(Vector3(-2.0, 3.6, 17.0), Vector3(-8.0, 2.4, -16.0), 38.0)
	add_child(TondoStage.new(Weather.armada()))
	for place: Vector3 in [
		Vector3(-16, -0.35, -22), Vector3(-27, -0.35, -34), Vector3(-6, -0.35, -44)
	]:
		ship(place - Vector3(9, 0, 0)).sail_to(place, 14.0)
	_raja = spawn("raja", Vector3(9.8, 0, -1.6))
	var runners: Array[String] = ["villager_a", "villager_b", "villager_c"]
	for index: int in 9:
		var from: Vector3 = Vector3(-4.0 + index * 1.5, 0, -2.6 + 1.7 * (index % 3))
		var runner: SpriteActor = spawn(runners[index % 3], from)
		runner.travel(from + Vector3(17.0, 0, 0), 5.6 + 0.35 * (index % 4))


func _enter_raja() -> void:
	_raja.travel(RAJA_AT, 1.7, &"walk")


func _muster() -> void:
	for index: int in RANKS.size():
		var kind: String = "archer" if index % 3 == 2 else "warrior"
		var fighter: SpriteActor = spawn(kind, RANKS[index] + Vector3(11.0 + index, 0, 0))
		fighter.travel(RANKS[index], 1.9 + 0.12 * index)
		_warriors.append(fighter)


func _cheer() -> void:
	_raja.act(&"cheer")
	for fighter: SpriteActor in _warriors:
		if fighter.sprite_frames.has_animation(&"cheer"):
			fighter.act(&"cheer")
		else:
			fighter.act(&"attack")
