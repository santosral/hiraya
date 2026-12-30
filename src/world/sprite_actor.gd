class_name SpriteActor
extends AnimatedSprite3D
## A pixel-art character in the 3D world. Its origin is at the sculpture's origin (the feet).

const INDEX: JSON = preload("res://assets/sprites/index.json")
const FPS: float = 10.0

static var _cache: Dictionary[String, SpriteFrames] = {}

var _flash: Tween
var _travel: Tween
var _faces: float = -1.0
## The animation that returns to idling when it ends.
var _once: StringName


static func create(sprite: String, size_factor: float = 1.0) -> SpriteActor:
	var actor: SpriteActor = SpriteActor.new()
	var info: Dictionary = INDEX.data[sprite]
	actor.name = sprite.to_pascal_case()
	actor.sprite_frames = _frames(sprite, info)
	actor.pixel_size = info["unit"] * size_factor
	actor.offset = Vector2(info["origin"][0], info["origin"][1])
	actor._faces = info["faces"]
	actor.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	actor.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	actor.shaded = true
	for start: StringName in [&"idle", &"fly", &"drift", &"sail", &"sway", &"face"]:
		if actor.sprite_frames.has_animation(start):
			actor.act(start)
	return actor


static func portrait(sprite: String) -> Texture2D:
	return load("res://assets/sprites/portrait_%s_face.png" % sprite)


## An attack starts over when it is repeated. A loop such as walking goes on without a hitch.
func act(animation_name: StringName, speed: float = 1.0) -> void:
	_once = &""
	if animation == animation_name and not sprite_frames.get_animation_loop(animation_name):
		stop()
	play(animation_name, speed)


## Stands still in one frame of an animation.
func hold(animation_name: StringName, at_frame: int) -> void:
	act(animation_name)
	pause()
	frame = at_frame


## Plays an animation once, then goes back to idling.
## Uses a signal, because Godot leaks what a paused `await` holds when its node is freed.
func act_once(animation_name: StringName) -> void:
	act(animation_name)
	_once = animation_name
	if not animation_finished.is_connected(_rest):
		animation_finished.connect(_rest, CONNECT_ONE_SHOT)


func _rest() -> void:
	if animation == _once:
		play(&"idle")


## Turns to look left (below zero) or right (above zero).
func face(direction: float) -> void:
	flip_h = direction * _faces < 0.0


## Goes somewhere while playing one animation, then changes to another.
func travel(
	to: Vector3, time: float, moving: StringName = &"run", after: StringName = &"idle"
) -> void:
	if _travel:
		_travel.kill()
	face(to.x - position.x)
	act(moving)
	_travel = create_tween()
	_travel.tween_property(self, "position", to, time)
	_travel.tween_callback(act.bind(after))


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
