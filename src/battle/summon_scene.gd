class_name SummonScene
extends Node3D
## Langit answers: a seal, a pillar of light, and a white blast. skip() jumps to the end.

signal finished

const SKY_SEAL: Vector3 = Vector3(4.6, 9.5, -4.0)
const HOVER: Vector3 = Vector3(5.0, 4.5, -3.0)
## Langit's mouth when she hovers, seen from her origin.
const MOUTH: Vector3 = Vector3(-1.73, 1.15, 0.3)

var timeline: Timeline = Timeline.new()

var _cast: BattleCast
var _camera: CameraRig
var _circle: MeshInstance3D
var _gate: MeshInstance3D
var _langit: SpriteActor
var _is_done: bool = false


func _init(cast: BattleCast, camera: CameraRig) -> void:
	_cast = cast
	_camera = camera


func _ready() -> void:
	var hint: SkipHint = SkipHint.new()
	add_child(hint)
	hint.appear()
	timeline.add(0.0, _open_circle)
	timeline.add(1.7, _send_pillar)
	timeline.add(2.5, _descend)
	timeline.add(4.4, _roar)
	timeline.add(5.3, _blast)
	timeline.add(5.55, _hit)
	timeline.add(7.0, _end)


func _process(delta: float) -> void:
	timeline.advance(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skip") and not _is_done:
		get_viewport().set_input_as_handled()
		skip()


func skip() -> void:
	Audio.stop_voice()
	Audio.stop_sfx()
	_end()


func _end() -> void:
	if _is_done:
		return
	_is_done = true
	set_process(false)
	finished.emit()


func _open_circle() -> void:
	_cast.amihan.act(&"cast")
	Audio.play_sfx("summon")
	_camera.glide(Vector3(2.8, 1.7, 8.6), Vector3(3.8, 1.4, 1.2), 32.0, 0.7)
	_circle = Magic.seal(2.0, 0.8)
	_circle.position = _cast.amihan.position + Vector3(0, 0.06, 0)
	add_child(_circle)
	var motes: GPUParticles3D = Magic.rising_light(1.6)
	motes.position = _circle.position
	add_child(motes)


func _send_pillar() -> void:
	Audio.play_sfx("white_blast", -2.0, 1.3)
	Magic.beam(self, _cast.staff_tip(), SKY_SEAL, 1.1, 0.8)
	_camera.glide(Vector3(2.0, 1.4, 15.0), Vector3(3.4, 5.4, -4.0), 46.0, 0.7)
	_gate = Magic.seal(4.2, 0.9)
	_gate.position = SKY_SEAL
	add_child(_gate)


func _descend() -> void:
	_langit = SpriteActor.create("langit_hover")
	_langit.position = SKY_SEAL
	add_child(_langit)
	Magic.white_burst(self, SKY_SEAL, 1.4)
	Audio.play_sfx("wing", 1.0, 0.7)
	var fall: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(
		Tween.EASE_OUT
	)
	fall.tween_property(_langit, "position", HOVER, 1.7)
	fall.tween_property(_langit, "scale", Vector3.ONE, 1.7).from(Vector3.ONE * 0.2)


func _roar() -> void:
	Audio.play_sfx("dragon_roar", 1.0)
	_camera.shake(0.6)
	_langit.act(&"breathe")
	Magic.close_seal(_gate, 0.6)
	_camera.glide(Vector3(0.6, 2.9, 15.5), Vector3(0.8, 2.6, -1.0), 42.0, 0.8)


func _blast() -> void:
	Audio.play_sfx("white_blast", 3.0)
	Magic.beam(self, HOVER + MOUTH, _cast.body_of(&"magellan"), 2.2, 0.8)
	_camera.shake(0.7)


func _hit() -> void:
	var at: Vector3 = _cast.body_of(&"magellan")
	Magic.white_burst(self, at, 1.9)
	Effects.dust_ring(self, Vector3(at.x, 0.15, at.z), 1.2)
	Audio.play_sfx("explosion", 0.0)
	_cast.magellan.act(&"hurt")
	_cast.magellan.flash(Color(4, 4, 5), 0.8)
	_camera.shake(1.1)
