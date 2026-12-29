class_name SpriteActor
extends AnimatedSprite3D
## A pixel-art character in the 3D world. Its origin is at the sculpture's origin (the feet).

const INDEX: JSON = preload("res://assets/sprites/index.json")
const FPS: float = 10.0

static var _cache: Dictionary[String, SpriteFrames] = {}

var _flash: Tween


static func create(sprite: String, size_factor: float = 1.0) -> SpriteActor:
	var actor: SpriteActor = SpriteActor.new()
	var info: Dictionary = INDEX.data[sprite]
	actor.name = sprite.to_pascal_case()
	actor.sprite_frames = _frames(sprite, info)
	actor.pixel_size = info["unit"] * size_factor
	actor.offset = Vector2(info["origin"][0], info["origin"][1])
	actor.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	actor.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	actor.shaded = true
	for start: StringName in [&"idle", &"fly", &"drift", &"face"]:
		if actor.sprite_frames.has_animation(start):
			actor.act(start)
	return actor


static func portrait(sprite: String) -> Texture2D:
	return load("res://assets/sprites/portrait_%s_face.png" % sprite)


func act(animation_name: StringName) -> void:
	play(animation_name)


## Plays an animation once, then goes back to idling.
func act_once(animation_name: StringName) -> void:
	play(animation_name)
	await animation_finished
	if animation == animation_name:
		play(&"idle")


func flash(color: Color, time: float = 0.3) -> void:
	if _flash:
		_flash.kill()
	modulate = color
	_flash = create_tween()
	_flash.tween_property(self, "modulate", Color.WHITE, time)


static func _frames(sprite: String, info: Dictionary) -> SpriteFrames:
	if sprite in _cache:
		return _cache[sprite]
	var frames: SpriteFrames = SpriteFrames.new()
	var size: Vector2 = Vector2(info["size"][0], info["size"][1])
	var animations: Dictionary = info["animations"]
	for key: String in animations:
		var sheet: Texture2D = load("res://assets/sprites/%s_%s.png" % [sprite, key])
		frames.add_animation(key)
		frames.set_animation_loop(key, animations[key]["loop"])
		frames.set_animation_speed(key, FPS)
		for index: int in int(animations[key]["frames"]):
			var frame: AtlasTexture = AtlasTexture.new()
			frame.atlas = sheet
			frame.region = Rect2(Vector2(size.x * index, 0.0), size)
			frames.add_frame(key, frame)
	frames.remove_animation(&"default")
	_cache[sprite] = frames
	return frames
