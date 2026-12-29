class_name CameraRig
extends Camera3D
## A film camera: cuts, moves, shakes and keeps its subject in focus.

const SHAKE_FADE: float = 1.8

var _from: Vector3 = Vector3(0, 2, 12)
var _target: Vector3 = Vector3.ZERO
var _shake: float = 0.0
var _move: Tween
var _noise: FastNoiseLite = FastNoiseLite.new()
var _time: float = 0.0
var _lens: CameraAttributesPractical = CameraAttributesPractical.new()


func _ready() -> void:
	_noise.frequency = 0.9
	_lens.dof_blur_far_enabled = true
	_lens.dof_blur_near_enabled = true
	_lens.dof_blur_amount = 0.09
	attributes = _lens
	make_current()


func _process(delta: float) -> void:
	_time += delta
	_shake = maxf(_shake - SHAKE_FADE * delta * maxf(_shake, 0.15), 0.0)
	_aim()
	if _shake > 0.0:
		var x: float = _noise.get_noise_2d(_time * 24.0, 0.0)
		var y: float = _noise.get_noise_2d(0.0, _time * 24.0)
		position += basis * Vector3(x, y, 0.0) * _shake
		rotation.z += _noise.get_noise_2d(_time * 20.0, 50.0) * _shake * 0.03


func cut(from: Vector3, target: Vector3, view: float = 34.0) -> void:
	if _move:
		_move.kill()
	_from = from
	_target = target
	fov = view
	# At once, so that anything placed on screen this frame lands in the right spot.
	_aim()


func glide(from: Vector3, target: Vector3, view: float, time: float) -> void:
	if _move:
		_move.kill()
	_move = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_move.tween_property(self, "_from", from, time)
	_move.tween_property(self, "_target", target, time)
	_move.tween_property(self, "fov", view, time)


func shake(strength: float) -> void:
	_shake = maxf(_shake, strength)


func _aim() -> void:
	position = _from
	look_at(_target)
	_focus(_from.distance_to(_target))


## Sharp around the subject and soft elsewhere, like a miniature.
func _focus(distance: float) -> void:
	_lens.dof_blur_far_distance = distance + 5.0
	_lens.dof_blur_far_transition = 14.0
	_lens.dof_blur_near_distance = maxf(distance - 5.0, 0.1)
	_lens.dof_blur_near_transition = 5.0
