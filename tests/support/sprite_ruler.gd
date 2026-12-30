class_name SpriteRuler
extends Node
## Measures what can really be seen of a sprite. Watches some sprites on every frame.

static var _outlines: Dictionary[Texture2D, PackedVector2Array] = {}

## The height of the lowest pixel seen so far, for each sprite and animation.
var lowest: Dictionary[String, float] = {}

var _start_of_name: String


func _init(start_of_name: String) -> void:
	_start_of_name = start_of_name


func _process(_delta: float) -> void:
	for node: Node in get_parent().find_children(_start_of_name + "*", "", true, false):
		var actor: SpriteActor = node as SpriteActor
		if actor == null or not actor.is_visible_in_tree():
			continue
		var key: String = "%s %s" % [actor.name, actor.animation]
		lowest[key] = minf(lowest.get(key, INF), bottom_of(actor))


## The height of the lowest visible pixel in the world.
static func bottom_of(actor: SpriteActor) -> float:
	var bottom: float = INF
	for point: Vector2 in outline_of(actor):
		bottom = minf(bottom, (actor.global_transform * Vector3(point.x, point.y, 0.0)).y)
	return bottom


## How much room the visible part of the current frame takes.
static func size_of(actor: SpriteActor) -> Vector2:
	var texture: Texture2D = actor.sprite_frames.get_frame_texture(actor.animation, actor.frame)
	return Vector2(texture.get_image().get_used_rect().size) * actor.pixel_size


## The lowest visible pixel of every column of the current frame, seen from the sprite's origin.
static func outline_of(actor: SpriteActor) -> PackedVector2Array:
	var texture: Texture2D = actor.sprite_frames.get_frame_texture(actor.animation, actor.frame)
	if texture not in _outlines:
		_outlines[texture] = _trace(texture.get_image())
	var middle: Vector2 = texture.get_size() / 2.0
	var outline: PackedVector2Array = []
	for pixel: Vector2 in _outlines[texture]:
		var side: float = pixel.x - middle.x
		var point: Vector2 = Vector2(-side if actor.flip_h else side, middle.y - pixel.y)
		outline.append((point + actor.offset) * actor.pixel_size)
	return outline


static func _trace(image: Image) -> PackedVector2Array:
	image.decompress()
	var outline: PackedVector2Array = []
	for x: int in image.get_width():
		for y: int in range(image.get_height() - 1, -1, -1):
			if image.get_pixel(x, y).a > 0.5:
				outline.append(Vector2(x, y + 1))
				break
	return outline
