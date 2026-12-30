class_name Effects
extends RefCounted
## Builds fire, smoke, explosions and magic out of pixel puffs.

const FIRE_COLORS: Array[Color] = [
	Color(1.0, 0.72, 0.32, 0.5),
	Color(1.0, 0.42, 0.1, 0.5),
	Color(0.75, 0.14, 0.04, 0.4),
	Color(0.2, 0.02, 0.03, 0.0)
]
const SMOKE_COLORS: Array[Color] = [
	Color(0.3, 0.13, 0.1, 0.0),
	Color(0.16, 0.11, 0.14, 0.6),
	Color(0.1, 0.08, 0.12, 0.45),
	Color(0.08, 0.07, 0.1, 0.0)
]
const DUST_COLORS: Array[Color] = [
	Color(0.5, 0.38, 0.36, 0.5), Color(0.36, 0.27, 0.3, 0.32), Color(0.25, 0.2, 0.25, 0.0)
]
const SPARK_COLORS: Array[Color] = [
	Color(1.0, 0.9, 0.55, 1.0), Color(1.0, 0.5, 0.12, 1.0), Color(0.8, 0.15, 0.05, 0.0)
]
const DARK_COLORS: Array[Color] = [
	Color(0.62, 0.22, 0.85, 0.75),
	Color(0.36, 0.08, 0.60, 0.7),
	Color(0.14, 0.02, 0.28, 0.6),
	Color(0.03, 0.0, 0.06, 0.0)
]


## A burning spot with smoke, sparks and a flickering light.
static func fire(size: float, with_light: bool = false) -> Node3D:
	var root: Node3D = Node3D.new()
	var flames: GPUParticles3D = Particles.emitter(
		int(26 * size) + 10, 0.9, FIRE_COLORS, 0.7 * size, true
	)
	var process: ParticleProcessMaterial = flames.process_material
	Particles.box(process, Vector3(0.5, 0.05, 0.3) * size)
	process.direction = Vector3.UP
	process.spread = 12.0
	process.initial_velocity_min = 1.2 * size
	process.initial_velocity_max = 2.8 * size
	process.scale_curve = Particles.curve([0.9, 1.0, 0.55, 0.15])
	flames.preprocess = 1.0
	root.add_child(flames)
	var smoke: GPUParticles3D = Particles.emitter(18, 4.5, SMOKE_COLORS, 1.9 * size, false)
	process = smoke.process_material
	Particles.box(process, Vector3(0.3, 0.1, 0.2) * size)
	process.direction = Vector3(0.25, 1.0, 0.0)
	process.spread = 9.0
	process.initial_velocity_min = 1.2
	process.initial_velocity_max = 2.0
	process.scale_curve = Particles.curve([0.3, 0.7, 1.0, 1.3])
	smoke.position.y = 1.1 * size
	smoke.preprocess = 4.0
	root.add_child(smoke)
	if with_light:
		var light: FireLight = FireLight.new()
		light.position = Vector3(0.0, 1.0 * size, 0.8)
		light.omni_range = 7.0 * size
		root.add_child(light)
	return root


## Glowing ash drifting over an area.
static func embers(area: Vector3, amount: int, drift: Vector3) -> GPUParticles3D:
	var ash: GPUParticles3D = Particles.emitter(amount, 6.0, SPARK_COLORS, 0.07, true)
	var process: ParticleProcessMaterial = ash.process_material
	Particles.box(process, area)
	process.gravity = drift
	process.turbulence_enabled = true
	process.turbulence_noise_strength = 0.8
	process.turbulence_noise_scale = 3.0
	ash.preprocess = 6.0
	return ash


## Pollen and dust that hang in the sunlight.
static func motes(area: Vector3, amount: int) -> GPUParticles3D:
	var pale: Array[Color] = [
		Color(1.0, 0.95, 0.75, 0.0), Color(1.0, 0.95, 0.75, 0.55), Color(1.0, 0.95, 0.75, 0.0)
	]
	var dust: GPUParticles3D = Particles.emitter(amount, 7.0, pale, 0.055, true)
	var process: ParticleProcessMaterial = dust.process_material
	Particles.box(process, area)
	process.gravity = Vector3(0.02, -0.01, 0.0)
	process.turbulence_enabled = true
	process.turbulence_noise_strength = 0.3
	dust.preprocess = 7.0
	return dust


static func explosion(parent: Node3D, at: Vector3, size: float) -> void:
	var blast: GPUParticles3D = Particles.burst(parent, at, 46, 0.8, FIRE_COLORS, 1.6 * size, true)
	Particles.spray(blast, 5.0 * size, 180.0, Vector3(0, 1.5, 0), 5.0 * size)
	var smoke: GPUParticles3D = Particles.burst(
		parent, at, 26, 2.8, SMOKE_COLORS, 2.4 * size, false
	)
	Particles.spray(smoke, 2.4 * size, 180.0, Vector3(0, 0.8, 0), 1.0 * size)
	var sparks: GPUParticles3D = Particles.burst(
		parent, at, 60, 1.3, SPARK_COLORS, 0.14 * size, true
	)
	Particles.spray(sparks, 11.0 * size, 180.0, Vector3(0, -7, 0), 2.0)
	Particles.light_flash(parent, at, Color(1.0, 0.6, 0.25), 9.0 * size, 12.0 * size)


## Dust thrown out along the ground.
static func dust_ring(parent: Node3D, at: Vector3, size: float) -> void:
	var dust: GPUParticles3D = Particles.burst(parent, at, 70, 1.7, DUST_COLORS, 1.3 * size, false)
	Particles.spray(dust, 7.0 * size, 180.0, Vector3(0, 0.6, 0), 5.0 * size)
	var process: ParticleProcessMaterial = dust.process_material
	process.flatness = 0.92
	var rocks: GPUParticles3D = Particles.burst(parent, at, 30, 1.1, DUST_COLORS, 0.2 * size, false)
	Particles.spray(rocks, 8.0 * size, 50.0, Vector3(0, -16, 0), 0.5)


static func dark_burst(parent: Node3D, at: Vector3, size: float) -> void:
	var magic: GPUParticles3D = Particles.burst(parent, at, 60, 0.9, DARK_COLORS, 0.7 * size, false)
	Particles.spray(magic, 4.5 * size, 180.0, Vector3(0, 1.0, 0), 5.0 * size)
	Particles.light_flash(parent, at, Color(0.8, 0.3, 1.0), 6.0 * size, 8.0 * size)


static func hit_sparks(parent: Node3D, at: Vector3) -> void:
	var sparks: GPUParticles3D = Particles.burst(parent, at, 34, 0.5, SPARK_COLORS, 0.16, true)
	Particles.spray(sparks, 8.0, 180.0, Vector3(0, -6, 0), 6.0)
	Particles.light_flash(parent, at, Color(1.0, 0.85, 0.6), 3.0, 5.0)


## A dark column of light around someone who draws on the deep. Stop it with `emitting`.
static func rift(size: float) -> GPUParticles3D:
	var column: GPUParticles3D = Particles.emitter(130, 1.5, DARK_COLORS, 0.55, false)
	var process: ParticleProcessMaterial = column.process_material
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	process.emission_ring_axis = Vector3.UP
	process.emission_ring_height = 0.1
	process.emission_ring_radius = size
	process.emission_ring_inner_radius = size * 0.7
	process.direction = Vector3.UP
	process.spread = 6.0
	process.initial_velocity_min = 1.0
	process.initial_velocity_max = 3.6
	process.scale_curve = Particles.curve([0.4, 1.0, 0.6, 0.1])
	return column
