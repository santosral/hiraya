class_name Act
extends Node3D
## One scene of a film. It books its cues first, and builds its stage only when it begins.

## A breath between two spoken lines.
const PAUSE: float = 0.3

var film: Cinematic
var camera: CameraRig
var screen: ScreenFade


func _init(owner_film: Cinematic) -> void:
	film = owner_film
	camera = film.camera
	screen = film.screen


## Books everything that happens and returns when the act ends.
func schedule(start: float) -> float:
	return start


## Creates the stage and the cast.
func build() -> void:
	pass


func cue(at: float, action: Callable) -> void:
	film.timeline.add(at, action)


## Books a spoken line and returns when the next one may start.
func say(at: float, id: String) -> float:
	return film.say(at, id) + PAUSE


func sound(at: float, id: String, volume: float = 0.0, pitch: float = 1.0) -> void:
	cue(at, Audio.play_sfx.bind(id, volume, pitch))


func cut(at: float, from: Vector3, target: Vector3, view: float) -> void:
	cue(at, camera.cut.bind(from, target, view))


func glide(at: float, from: Vector3, target: Vector3, view: float, time: float) -> void:
	cue(at, camera.glide.bind(from, target, view, time))


## Cuts to a shot that keeps creeping closer, so that nobody talks in a frozen frame.
func push_in(at: float, from: Vector3, target: Vector3, view: float, time: float) -> void:
	cut(at, from, target, view)
	glide(at + 0.02, from.lerp(target, 0.16), target, view, time)


func spawn(sprite: String, at: Vector3, size: float = 1.0) -> SpriteActor:
	var actor: SpriteActor = SpriteActor.create(sprite, size)
	actor.position = at
	add_child(actor)
	return actor


func ship(at: Vector3, size: float = 1.0) -> Galleon:
	var galleon: Galleon = Galleon.new(size)
	galleon.position = at
	add_child(galleon)
	return galleon
