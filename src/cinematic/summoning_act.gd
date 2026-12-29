extends Act
## Amihan opens a seal of light, and Langit comes down through the clouds.

const CIRCLE: Vector3 = Vector3(3.2, 0.06, 1.0)
const SKY_SEAL: Vector3 = Vector3(0.6, 11.5, -5.0)
const HOVER: Vector3 = Vector3(0.6, 5.0, -5.0)

var _amihan: SpriteActor
var _langit: SpriteActor
var _circle: MeshInstance3D
var _gate: MeshInstance3D
var _motes: GPUParticles3D
var _knights: Array[SpriteActor] = []


func schedule(start: float) -> float:
	cue(start + 0.7, _open_circle)
	glide(start + 0.5, Vector3(2.3, 1.5, 7.6), Vector3(3.0, 1.3, 0.8), 32.0, 5.4)
	var next: float = say(start + 1.3, "amihan_call")
	# A pillar of light leaves the staff and tears the clouds open.
	cue(next - 0.7, _send_pillar)
	cut(next + 0.1, Vector3(1.0, 1.2, 15.0), Vector3(0.6, 7.4, -5.0), 52.0)
	cue(next + 0.3, _open_gate)
	cue(next + 1.7, _descend)
	glide(next + 1.8, Vector3(0.4, 1.0, 14.5), Vector3(0.6, 4.6, -5.0), 48.0, 2.8)
	sound(next + 2.0, "wing", 2.0, 0.6)
	sound(next + 3.0, "wing", 0.0, 0.7)
	cut(next + 4.45, Vector3(-3.6, 4.4, 6.0), Vector3(-0.2, 5.5, -5.0), 40.0)
	cue(next + 4.5, _roar)
	cue(next + 6.6, _take_off)
	cut(next + 6.55, Vector3(0.4, 1.8, 15.0), Vector3(0.6, 4.6, -5.0), 46.0)
	glide(next + 6.6, Vector3(-2.0, 3.0, 15.0), Vector3(-5.0, 6.0, -4.0), 46.0, 1.6)
	cue(next + 8.0, screen.flash.bind(Color.WHITE, 0.7))
	return next + 8.05


func build() -> void:
	Audio.play_music("dark", 1.0)
	Audio.play_ambience("fire", -6.0)
	camera.cut(Vector3(4.6, 1.9, 9.6), Vector3(3.2, 1.2, 0.8), 34.0)
	var village: TondoStage = TondoStage.new(Weather.burning())
	add_child(village)
	village.ignite_all()
	for place: Vector3 in [Vector3(-16, -0.35, -18), Vector3(-26, -0.35, -28)]:
		ship(place)
	_amihan = spawn("amihan", Vector3(CIRCLE.x, 0, CIRCLE.z))
	for index: int in 5:
		var kind: String = "knight_gun" if index % 2 == 1 else "knight_sword"
		var knight: SpriteActor = spawn(kind, Vector3(-6.5 - 0.9 * index, 0, -1.6 + 1.0 * index))
		knight.travel(Vector3(-2.2 - 0.9 * index, 0, -1.6 + 1.0 * index), 4.0, &"walk")
		_knights.append(knight)


func _open_circle() -> void:
	Audio.play_sfx("summon", 1.0)
	_amihan.act(&"cast")
	_circle = Magic.seal(2.4, 1.4)
	_circle.position = CIRCLE
	add_child(_circle)
	_motes = Magic.rising_light(2.0)
	_motes.position = CIRCLE
	add_child(_motes)
	var glow: OmniLight3D = OmniLight3D.new()
	glow.light_color = Magic.WHITE_LIGHT
	glow.light_energy = 0.0
	glow.omni_range = 8.0
	glow.position = CIRCLE + Vector3(0, 1.0, 1.2)
	add_child(glow)
	create_tween().tween_property(glow, "light_energy", 1.6, 2.0)


func _send_pillar() -> void:
	Audio.play_sfx("white_blast", 0.0, 1.2)
	var top: Vector3 = _amihan.position + Vector3(-0.6, 2.0, 0.1)
	Magic.beam(self, top, SKY_SEAL, 1.3, 1.6)
	Magic.white_burst(self, top, 0.7)
	camera.shake(0.4)


func _open_gate() -> void:
	Audio.play_sfx("summon", 2.0, 0.7)
	_gate = Magic.seal(6.5, 1.3)
	_gate.position = SKY_SEAL
	add_child(_gate)
	for knight: SpriteActor in _knights:
		knight.act(&"idle")


func _descend() -> void:
	Audio.play_music("sky_battle", 1.2)
	screen.flash(Color(1, 1, 1, 0.8), 0.8)
	Magic.white_burst(self, SKY_SEAL, 2.2)
	_langit = spawn("langit_hover", SKY_SEAL, 1.0)
	var tween: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(
		Tween.EASE_OUT
	)
	tween.tween_property(_langit, "position", HOVER, 2.6)
	tween.tween_property(_langit, "scale", Vector3.ONE * 1.1, 2.6).from(Vector3.ONE * 0.25)


func _roar() -> void:
	_langit.act(&"breathe")
	Audio.play_sfx("dragon_roar", 4.0)
	camera.shake(1.0)
	Magic.close_seal(_gate, 0.8)
	Magic.white_burst(self, _langit.position + Vector3(0.0, 0.6, -1.2), 1.4)
	Effects.dust_ring(self, Vector3(0.6, 0.15, -3.0), 1.6)
	for index: int in _knights.size():
		_knights[index].travel(_knights[index].position + Vector3(-11, 0, 0), 2.2 + 0.15 * index)


## Amihan turns into light, and the two of them fly out to sea.
func _take_off() -> void:
	Audio.play_sfx("wing", 3.0, 0.8)
	Magic.white_burst(self, _amihan.position + Vector3(0, 1, 0.2), 0.8)
	Magic.close_seal(_circle, 0.5)
	_motes.emitting = false
	_amihan.hide()
	_langit.hide()
	var riders: SpriteActor = spawn("langit_ride", HOVER)
	var tween: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(riders, "position", Vector3(-17.0, 8.5, -2.0), 1.7)
