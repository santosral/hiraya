extends Node
## Renders every frame in sprites.json to a PNG at SCALE times its final size.
## Usage: godot --path tools/sprites -- <output folder> [sprite name]

const SCALE: int = 4
## People also get normal maps, so that lamps and fires can light one side. As in pack.js.
const LIT: Array[String] = ["amihan", "kaito", "native", "soldier", "magellan"]


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var output: String = args[0]
	var only: String = args[1] if args.size() > 1 else ""
	var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sprites.json"))
	for sprite_name: String in config:
		if only.is_empty() or sprite_name.begins_with(only):
			await _render_sprite(sprite_name, config[sprite_name], output)
	get_tree().quit()


func _render_sprite(sprite_name: String, sprite: Dictionary, output: String) -> void:
	var size: Vector2i = Vector2i(sprite["size"][0], sprite["size"][1])
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size * SCALE
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var rect: ColorRect = ColorRect.new()
	rect.size = viewport.size
	viewport.add_child(rect)
	var animations: Dictionary = _expand(sprite)
	for animation: String in animations:
		var data: Dictionary = animations[animation]
		var count: int = data["frames"]
		# A new one each time, or settings of the last animation would leak into this one.
		var material: ShaderMaterial = ShaderMaterial.new()
		material.shader = load("res://%s.gdshader" % sprite["shader"])
		material.set_shader_parameter("target_size", Vector2(size))
		rect.material = material
		_apply(material, sprite.get("params", {}), 0.0)
		for index: int in count:
			# A looping animation must not repeat its first frame at the end.
			var steps: int = count if data.get("loop", false) else maxi(count - 1, 1)
			_apply(material, data["params"], float(index) / steps)
			var path: String = "%s/%s-%s-%02d" % [output, sprite_name, animation, index]
			await _save(viewport, path + ".png")
			if sprite["shader"] in LIT:
				material.set_shader_parameter("shows_normals", true)
				await _save(viewport, path + "-n.png")
				material.set_shader_parameter("shows_normals", false)
	viewport.queue_free()


func _save(viewport: SubViewport, path: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	viewport.get_texture().get_image().save_png(path)


## An animation with "views" is drawn once for every entry in the sprite's own "views".
## pack.js does the same.
func _expand(sprite: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for animation: String in sprite["animations"]:
		var data: Dictionary = sprite["animations"][animation]
		if not data.has("views"):
			result[animation] = data
			continue
		for view: String in sprite["views"]:
			var drawn: Dictionary = data.duplicate(true)
			(drawn["params"] as Dictionary).merge(sprite["views"][view])
			result[animation + view] = drawn
	return result


## A parameter is either a constant or a list of values spread evenly over the animation.
func _apply(material: ShaderMaterial, params: Dictionary, progress: float) -> void:
	for key: String in params:
		var value: Variant = params[key]
		if key.begins_with("view_center"):
			value = Vector2(value[0], value[1])
		elif value is Array:
			var keys: Array = value
			var position: float = progress * (keys.size() - 1)
			var from: int = mini(int(position), keys.size() - 1)
			var to: int = mini(from + 1, keys.size() - 1)
			value = lerpf(keys[from], keys[to], smoothstep(0.0, 1.0, position - from))
		material.set_shader_parameter(key, value)
