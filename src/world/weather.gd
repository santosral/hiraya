class_name Weather
extends RefCounted
## The light and sky of a place at one moment of the day.

const SUN: Vector3 = Vector3(-0.42, 0.07, -1.0)

var top: Color
var middle: Color
var horizon: Color
var below: Color
var ambient: Color
var sunlight: Color
var fog: Color
var water: Color
var shore: Color
var sun_strength: float


func _init(colors: PackedColorArray, strength: float) -> void:
	top = colors[0]
	middle = colors[1]
	horizon = colors[2]
	below = colors[3]
	ambient = colors[4]
	sunlight = colors[5]
	fog = colors[6]
	water = colors[7]
	shore = colors[8]
	sun_strength = strength


## Before sunrise, for the title screen.
static func dawn() -> Weather:
	return Weather.new(
		(
			[0x14204cff, 0x4a4a86ff, 0xf0a878ff, 0x2a3a60ff, 0x9a9cc8ff]
			+ [0xffd0a8ff, 0x7a6a8cff, 0x123058ff, 0x2f6c8cff]
		),
		0.7
	)


## A golden morning, before anything goes wrong.
static func morning() -> Weather:
	return Weather.new(
		(
			[0x4a7fc4ff, 0x9cc4dcff, 0xffe2a8ff, 0x7fa9b8ff, 0xb4b8d0ff]
			+ [0xffe0b0ff, 0xe8cfa8ff, 0x1c5c80ff, 0x46a8a4ff]
		),
		0.8
	)


## The armada brings its own weather: smoke, and a low red sun.
static func armada() -> Weather:
	return Weather.new(
		(
			[0x161a34ff, 0x5a3a52ff, 0xe88a50ff, 0x3a2a40ff, 0x8a84a4ff]
			+ [0xffb080ff, 0x8a5048ff, 0x14283eff, 0x2a5566ff]
		),
		0.9
	)


## Tondo in flames.
static func burning() -> Weather:
	return Weather.new(
		(
			[0x120e24ff, 0x5a1c28ff, 0xf07030ff, 0x2a1420ff, 0x787090ff]
			+ [0xffa070ff, 0x8a3a24ff, 0x141f38ff, 0x2c4a5cff]
		),
		0.5
	)


## The morning after, under drifting smoke.
static func ashen() -> Weather:
	return Weather.new(
		(
			[0x3a4a72ff, 0x8c86a0ff, 0xf6c496ff, 0x4a4a5cff, 0xaaa6bcff]
			+ [0xffdcb4ff, 0xb49ca4ff, 0x24465eff, 0x4a7a80ff]
		),
		0.75
	)


## A clear, quiet morning under tall bamboo.
static func clear() -> Weather:
	return Weather.new(
		(
			[0x3f7cb8ff, 0x8fc4d8ff, 0xf4ecc8ff, 0x7fa99cff, 0xa8bccaff]
			+ [0xffeec8ff, 0xc6dcc4ff, 0x143c48ff, 0x2f7068ff]
		),
		0.5
	)


## Inside a bamboo house: warm shade, and sunlight only through the openings.
static func indoors() -> Weather:
	return Weather.new(
		(
			[0x9cc8d8ff, 0xc8e0d4ff, 0xf4ecc8ff, 0x9ab89cff, 0x8c7c84ff]
			+ [0xffe6b8ff, 0x5a4838ff, 0x143c48ff, 0x2f7068ff]
		),
		0.3
	)


## Lights a scene. Only one may exist at a time.
func apply(parent: Node3D, fog_from: float, fog_to: float) -> void:
	var world: WorldEnvironment = WorldEnvironment.new()
	var scene: Environment = Scenery.environment(
		{"top": top, "middle": middle, "horizon": horizon, "below": below}, SUN, sun_strength
	)
	scene.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	scene.ambient_light_color = ambient
	scene.ambient_light_energy = 0.75
	scene.fog_enabled = true
	scene.fog_mode = Environment.FOG_MODE_DEPTH
	scene.fog_light_color = fog
	scene.fog_depth_begin = fog_from
	scene.fog_depth_end = fog_to
	scene.fog_density = 0.8
	scene.fog_sky_affect = 0.15
	world.environment = scene
	parent.add_child(world)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.light_color = sunlight
	sun.light_energy = 1.0
	sun.rotation_degrees = Vector3(-46, -30, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45.0
	parent.add_child(sun)


func sea(has_beach: bool, drift: Vector2 = Vector2.ZERO) -> MeshInstance3D:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(260, 180)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = preload("res://src/world/water.gdshader")
	material.set_shader_parameter("deep", water)
	material.set_shader_parameter("shallow", shore)
	material.set_shader_parameter("glint", horizon)
	material.set_shader_parameter("has_beach", has_beach)
	material.set_shader_parameter("drift", drift)
	plane.material = material
	var mesh: MeshInstance3D = MeshInstance3D.new()
	mesh.mesh = plane
	return mesh
