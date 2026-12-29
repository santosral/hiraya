class_name Scenery
extends RefCounted
## Shared building blocks for the locations.

const SKY: Shader = preload("res://src/world/sky.gdshader")
## How many world units one 64 pixel texture covers. Matches the size of a character's pixels.
const TILE: float = 1.4


static func environment(
	colors: Dictionary[String, Color], sun: Vector3, sun_strength: float
) -> Environment:
	var sky_material: ShaderMaterial = ShaderMaterial.new()
	sky_material.shader = SKY
	for key: String in colors:
		sky_material.set_shader_parameter(key, colors[key])
	sky_material.set_shader_parameter("sun_direction", sun)
	sky_material.set_shader_parameter("sun_strength", sun_strength)
	var result: Environment = Environment.new()
	result.background_mode = Environment.BG_SKY
	result.sky = Sky.new()
	result.sky.sky_material = sky_material
	result.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	result.glow_enabled = true
	result.glow_intensity = 0.7
	result.glow_bloom = 0.06
	result.glow_hdr_threshold = 0.95
	result.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	result.ssao_enabled = true
	return result


static func surface(texture_name: String, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = load("res://assets/textures/%s.png" % texture_name)
	material.albedo_color = tint
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_triplanar_sharpness = 20.0
	material.uv1_scale = Vector3.ONE / TILE
	material.roughness = 1.0
	return material


static func block(
	parent: Node3D, size: Vector3, at: Vector3, material: Material, tilt: Vector3 = Vector3.ZERO
) -> void:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	_place(parent, mesh, at, material, tilt)


## A roof ridge running along x.
static func roof(
	parent: Node3D, size: Vector3, at: Vector3, material: Material, tilt: Vector3 = Vector3.ZERO
) -> void:
	var mesh: PrismMesh = PrismMesh.new()
	mesh.size = size
	_place(parent, mesh, at, material, tilt)


static func column(
	parent: Node3D, radius: float, height: float, at: Vector3, material: Material, tilt: Vector3
) -> void:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius * 0.88
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	_place(parent, mesh, at, material, tilt)


static func _place(
	parent: Node3D, mesh: PrimitiveMesh, at: Vector3, material: Material, tilt: Vector3
) -> void:
	mesh.material = material
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	instance.rotation = tilt
	parent.add_child(instance)
