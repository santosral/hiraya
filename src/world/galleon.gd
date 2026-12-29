class_name Galleon
extends Node3D
## A machina warship. It bobs on the waves, smokes, fires its cannons and can be sunk.

const FUNNEL: Vector3 = Vector3(-1.7, 3.0, -0.2)
const MUZZLES: Array[Vector3] = [Vector3(1.3, 1.5, 0.4), Vector3(4.0, 1.7, 0.4)]
const SHELL: Color = Color(2.4, 1.3, 0.5)

var is_sunk: bool = false

var _hull: SpriteActor
var _size: float
var _time: float = 0.0


func _init(size: float = 1.0) -> void:
	_size = size
	_hull = SpriteActor.create("galleon", size)
	add_child(_hull)


## A ship that Langit already broke, half under water and burning.
static func wreck(at: Vector3) -> Node3D:
	var root: Node3D = Node3D.new()
	root.position = at
	var hull: SpriteActor = SpriteActor.create("galleon")
	hull.act(&"ruin")
	hull.rotation.z = 0.2
	root.add_child(hull)
	var blaze: Node3D = Effects.fire(1.4)
	blaze.position = Vector3(1.0, 1.9, 0.4)
	root.add_child(blaze)
	return root


func _ready() -> void:
	_time = position.x * 0.7 + position.z
	var smoke: GPUParticles3D = Particles.emitter(26, 4.0, Effects.SMOKE_COLORS, 1.5 * _size, false)
	var process: ParticleProcessMaterial = smoke.process_material
	process.direction = Vector3(-0.6, 1.0, 0.0)
	process.spread = 10.0
	process.initial_velocity_min = 1.2 * _size
	process.initial_velocity_max = 2.0 * _size
	process.scale_curve = Particles.curve([0.35, 0.7, 1.0, 1.4])
	smoke.position = FUNNEL * _size
	smoke.preprocess = 4.0
	add_child(smoke)


func _process(delta: float) -> void:
	if is_sunk:
		return
	_time += delta
	_hull.position.y = sin(_time * 1.1) * 0.12 * _size
	_hull.rotation.z = sin(_time * 0.8 + 1.0) * 0.018


func middle() -> Vector3:
	return position + Vector3(0.4, 1.8, 0.6) * _size


func muzzle(index: int) -> Vector3:
	return position + MUZZLES[index % MUZZLES.size()] * _size


func sail_to(at: Vector3, time: float) -> void:
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position", at, time)


## Lobs a glowing shell. `on_land` is called when it hits.
func fire(gun: int, target: Vector3, time: float, on_land: Callable = Callable()) -> void:
	if is_sunk:
		return
	var from: Vector3 = muzzle(gun)
	Effects.hit_sparks(get_parent(), from)
	Audio.play_sfx("cannon", -5.0, randf_range(0.85, 1.1))
	var shell: MeshInstance3D = MeshInstance3D.new()
	var ball: SphereMesh = SphereMesh.new()
	ball.radius = 0.17
	ball.height = 0.34
	var glow: StandardMaterial3D = StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = SHELL
	ball.material = glow
	shell.mesh = ball
	shell.position = from
	get_parent().add_child(shell)
	var arc: float = from.distance_to(target) * 0.16
	var tween: Tween = shell.create_tween()
	tween.tween_method(_fly.bind(shell, from, target, arc), 0.0, 1.0, time)
	if on_land.is_valid():
		tween.tween_callback(on_land)
	tween.tween_callback(shell.queue_free)


## Blows up and goes down by the stern.
func sink() -> void:
	is_sunk = true
	_hull.act(&"ruin")
	_hull.flash(Color(2.2, 2.4, 3.0), 0.8)
	Audio.play_sfx("explosion", -1.0)
	Effects.explosion(get_parent(), middle(), 1.7 * _size)
	var blaze: Node3D = Effects.fire(1.9 * _size)
	blaze.position = Vector3(-0.4, 1.3, 0.5) * _size
	add_child(blaze)
	var tween: Tween = create_tween()
	tween.tween_interval(0.45)
	tween.tween_callback(_second_blast)
	var fall: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(
		Tween.EASE_IN
	)
	fall.tween_property(self, "position:y", position.y - 4.2 * _size, 7.0)
	fall.tween_property(_hull, "rotation:z", 0.42, 6.0)


func _second_blast() -> void:
	Effects.explosion(get_parent(), middle() + Vector3(-2.4, 0.3, 0.4) * _size, 1.3 * _size)
	Audio.play_sfx("hit_ship", -3.0)


static func _fly(t: float, shell: Node3D, from: Vector3, to: Vector3, arc: float) -> void:
	shell.position = from.lerp(to, t) + Vector3.UP * arc * 4.0 * t * (1.0 - t)
