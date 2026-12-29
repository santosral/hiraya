class_name Magic
extends RefCounted
## White fire, beams and the summoning seal, and Magellan's dark slashes.

const WHITE_COLORS: Array[Color] = [
	Color(1.0, 1.0, 1.0, 0.8),
	Color(0.72, 0.88, 1.0, 0.6),
	Color(0.35, 0.55, 1.0, 0.4),
	Color(0.12, 0.2, 0.7, 0.0)
]
const WHITE_LIGHT: Color = Color(0.75, 0.88, 1.0)
const SLASH_SIZE: Vector2 = Vector2(1.8, 3.0)


## A ball of white fire that leaves a trail while it moves.
static func white_ball(size: float) -> GPUParticles3D:
	var ball: GPUParticles3D = Particles.emitter(110, 0.4, WHITE_COLORS, 0.75 * size, true)
	var process: ParticleProcessMaterial = ball.process_material
	Particles.box(process, Vector3.ONE * 0.1 * size)
	process.scale_curve = Particles.curve([1.1, 0.8, 0.45, 0.1])
	var light: OmniLight3D = OmniLight3D.new()
	light.light_color = WHITE_LIGHT
	light.light_energy = 2.5
	light.omni_range = 5.0 * size
	ball.add_child(light)
	return ball


static func white_burst(parent: Node3D, at: Vector3, size: float) -> void:
	var blast: GPUParticles3D = Particles.burst(
		parent, at, 70, 0.8, WHITE_COLORS, 0.95 * size, true
	)
	Particles.spray(blast, 5.5 * size, 180.0, Vector3(0, 1.0, 0), 5.0 * size)
	var sparks: GPUParticles3D = Particles.burst(
		parent, at, 50, 1.1, WHITE_COLORS, 0.13 * size, true
	)
	Particles.spray(sparks, 11.0 * size, 180.0, Vector3(0, -5, 0), 2.0)
	Particles.light_flash(parent, at, WHITE_LIGHT, 8.0 * size, 11.0 * size)


## A beam that shoots from one point to another, holds, and closes.
static func beam(parent: Node3D, from: Vector3, to: Vector3, width: float, hold: float) -> void:
	var length: float = from.distance_to(to)
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(length, width)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://src/world/beam.gdshader")
	material.set_shader_parameter("pixels", Vector2(length, width) * 14.0)
	quad.material = material
	var mesh: MeshInstance3D = MeshInstance3D.new()
	mesh.mesh = quad
	var along: Vector3 = (to - from).normalized()
	var toward_viewer: Vector3 = (Vector3.BACK - along * along.z).normalized()
	mesh.transform = Transform3D(
		Basis(along, toward_viewer.cross(along), toward_viewer), (from + to) / 2.0
	)
	parent.add_child(mesh)
	Particles.light_flash(parent, from, WHITE_LIGHT, 6.0, 9.0)
	var tween: Tween = mesh.create_tween()
	material.set_shader_parameter("power", 0.7)
	tween.tween_method(_set_number.bind(material, "reach"), 0.0, 1.0, 0.16)
	tween.tween_method(_set_number.bind(material, "power"), 0.7, 1.25, 0.12)
	tween.tween_interval(hold)
	tween.tween_method(_set_number.bind(material, "power"), 1.25, 0.0, 0.28)
	tween.tween_callback(mesh.queue_free)


## The circle that opens on the ground, or in the clouds, when Amihan calls Langit.
static func seal(radius: float, open_time: float) -> MeshInstance3D:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.0
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://src/world/seal.gdshader")
	material.set_shader_parameter("open", 0.0)
	plane.material = material
	var mesh: MeshInstance3D = MeshInstance3D.new()
	mesh.mesh = plane
	mesh.tree_entered.connect(
		_turn_seal.bind(mesh, material, 0.0, 1.0, open_time), CONNECT_ONE_SHOT
	)
	return mesh


static func close_seal(mesh: MeshInstance3D, time: float) -> void:
	var material: ShaderMaterial = (mesh.mesh as PlaneMesh).material
	_turn_seal(mesh, material, 1.0, 0.0, time).tween_callback(mesh.queue_free)


## White motes that rise inside the circle. Stop them with `emitting`.
static func rising_light(radius: float) -> GPUParticles3D:
	var column: GPUParticles3D = Particles.emitter(130, 1.6, WHITE_COLORS, 0.15, true)
	var process: ParticleProcessMaterial = column.process_material
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	process.emission_ring_axis = Vector3.UP
	process.emission_ring_height = 0.1
	process.emission_ring_radius = radius
	process.emission_ring_inner_radius = radius * 0.2
	process.direction = Vector3.UP
	process.spread = 5.0
	process.initial_velocity_min = 1.5
	process.initial_velocity_max = 5.0
	process.scale_curve = Particles.curve([0.4, 1.0, 0.6, 0.1])
	return column


## A crescent of darkness that flies from one point to another and fades out.
static func slash(
	parent: Node3D, from: Vector3, to: Vector3, size: float, time: float, tilt: float = 0.0
) -> MeshInstance3D:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = SLASH_SIZE * size
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://src/world/slash.gdshader")
	quad.material = material
	var mesh: MeshInstance3D = MeshInstance3D.new()
	mesh.mesh = quad
	mesh.position = from
	mesh.rotation.z = atan2(to.y - from.y, to.x - from.x) + tilt
	var light: OmniLight3D = OmniLight3D.new()
	light.light_color = Color(0.7, 0.3, 1.0)
	light.light_energy = 4.0
	light.omni_range = 4.0 * size
	light.position.z = 0.8
	mesh.add_child(light)
	parent.add_child(mesh)
	var tween: Tween = mesh.create_tween().set_parallel()
	tween.tween_property(mesh, "position", to, time)
	tween.tween_property(mesh, "scale", Vector3.ONE, time * 0.5).from(Vector3.ONE * 0.35)
	tween.tween_method(_set_number.bind(material, "fade"), 1.0, 0.0, time * 0.25).set_delay(
		time * 0.75
	)
	tween.chain().tween_callback(mesh.queue_free)
	return mesh


static func _turn_seal(
	mesh: MeshInstance3D, material: ShaderMaterial, from: float, to: float, time: float
) -> Tween:
	var tween: Tween = mesh.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_method(_set_number.bind(material, "open"), from, to, time)
	return tween


static func _set_number(value: float, material: ShaderMaterial, parameter: String) -> void:
	material.set_shader_parameter(parameter, value)
