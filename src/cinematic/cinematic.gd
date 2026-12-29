class_name Cinematic
extends Node3D
## The opening: a dragon fight above the clouds, then the landing in the burning city.
## Plays on a timeline; skip() jumps to the end.

signal finished

var timeline: Timeline = Timeline.new()
## When each voice line starts, so that tests can check that none overlap.
var voice_cues: Dictionary[String, float] = {}

var _camera: CameraRig
var _screen: ScreenFade
var _skipped: bool = false


func _init(camera: CameraRig, screen: ScreenFade) -> void:
	_camera = camera
	_screen = screen


func _ready() -> void:
	timeline.finished.connect(finished.emit)


func _process(delta: float) -> void:
	timeline.advance(delta)


func say(at: float, id: String) -> void:
	voice_cues[id] = at
	timeline.add(at, Audio.speak.bind(id))


func skip() -> void:
	if _skipped or timeline.is_finished():
		return
	_skipped = true
	set_process(false)
	Audio.stop_voice()
	Audio.stop_sfx()
	finished.emit()
