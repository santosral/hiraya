class_name Particles
extends RefCounted
## The building blocks of every particle effect.

const PUFF: Texture2D = preload("res://assets/textures/puff.png")


static func emitter(
	amount: int, lifetime: float, colors: Array[Color], size: float, additive: bool
) -> GPUParticles3D:
	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.amount = amount
	particles.lifetime = lifetime
	particles.process_material = ParticleProcessMaterial.new()
	var process: ParticleProcessMaterial = particles.process_material
	process.gravity = Vector3.ZERO
	process.scale_min = 0.6
	process.scale_max = 1.2
	process.angle_max = 360.0
	process.color_ramp = ramp(colors)
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE * size
	quad.material = puff_material(additive)
	particles.draw_pass_1 = quad
	return particles


static func burst(
	parent: Node3D,
	at: Vector3,
	amount: int,
	lifetime: float,
	colors: Array[Color],
	size: float,
	additive: bool
) -> GPUParticles3D:
	var particles: GPUParticles3D = emitter(amount, lifetime, colors, size, additive)
	particles.one_shot = true
	particles.explosiveness = 0.95
	particles.position = at
	particles.finished.connect(particles.queue_free)
	parent.add_child(particles)
	particles.emitting = true
	return particles


static func spray(
	particles: GPUParticles3D, speed: float, spread: float, gravity: Vector3, damping: float
) -> void:
	var process: ParticleProcessMaterial = particles.process_material
	process.direction = Vector3.UP
	process.spread = spread
	process.initial_velocity_min = speed * 0.25
	process.initial_velocity_max = speed
	process.gravity = gravity
	process.damping_min = damping * 0.6
	process.damping_max = damping
	process.scale_curve = curve([0.5, 1.0, 0.9, 0.5])


static func light_flash(
	parent: Node3D, at: Vector3, color: Color, energy: float, reach: float
) -> void:
	var light: OmniLight3D = OmniLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.position = at + Vector3(0, 0, 1.0)
	parent.add_child(light)
	var tween: Tween = light.create_tween()
	tween.tween_property(light, "light_energy", 0.0, 0.6).set_ease(Tween.EASE_OUT).set_trans(
		Tween.TRANS_QUAD
	)
	tween.tween_callback(light.queue_free)


static func box(process: ParticleProcessMaterial, extents: Vector3) -> void:
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = extents


static func puff_material(additive: bool) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = (
		BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	)
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.billboard_keep_scale = true
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = PUFF
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.disable_receive_shadows = true
	return material


static func ramp(colors: Array[Color]) -> GradientTexture1D:
	var gradient: Gradient = Gradient.new()
	gradient.colors = PackedColorArray(colors)
	var offsets: PackedFloat32Array = []
	for index: int in colors.size():
		offsets.append(float(index) / (colors.size() - 1))
	gradient.offsets = offsets
	var texture: GradientTexture1D = GradientTexture1D.new()
	texture.gradient = gradient
	return texture


static func curve(values: Array[float]) -> CurveTexture:
	var curve: Curve = Curve.new()
	curve.max_value = 2.0
	for index: int in values.size():
		curve.add_point(Vector2(float(index) / (values.size() - 1), values[index]))
	var texture: CurveTexture = CurveTexture.new()
	texture.curve = curve
	return texture
