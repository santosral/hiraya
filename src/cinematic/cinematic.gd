class_name Cinematic
extends Node3D
## A film made of acts that play one after another. skip() jumps to the end.

signal finished

const OPENING: Array[GDScript] = [
	preload("res://src/cinematic/tale_act.gd"),
	preload("res://src/cinematic/armada_act.gd"),
	preload("res://src/cinematic/alarm_act.gd"),
	preload("res://src/cinematic/landing_act.gd"),
	preload("res://src/cinematic/summoning_act.gd"),
	preload("res://src/cinematic/flight_act.gd"),
	preload("res://src/cinematic/meeting_act.gd"),
]
const ENDING: Array[GDScript] = [
	preload("res://src/cinematic/ending_act.gd"),
]
const RESCUE: Array[GDScript] = [
	preload("res://src/cinematic/rescue_act.gd"),
	preload("res://src/cinematic/closing_act.gd"),
	preload("res://src/cinematic/camp_act.gd"),
]

var timeline: Timeline = Timeline.new()
var camera: CameraRig
var screen: ScreenFade
## When each voice line starts, so that tests can check that none overlap.
var voice_cues: Dictionary[String, float] = {}
## The act on screen.
var current: Act

var _scripts: Array[GDScript] = []
var _last: Act
var _skipped: bool = false


func _init(rig: CameraRig, fade: ScreenFade, scripts: Array[GDScript]) -> void:
	camera = rig
	screen = fade
	_scripts = scripts


func _ready() -> void:
	screen.show_bars(true)
	var at: float = 0.0
	for script: GDScript in _scripts:
		var act: Act = script.new(self)
		add_child(act)
		_last = act
		timeline.add(at, _begin.bind(act))
		at = act.schedule(at)
	# The last cue keeps the film running until its last act is over.
	timeline.add(at, finished.emit)


func _process(delta: float) -> void:
	timeline.advance(delta)


## Books a voice line and returns when it ends.
func say(at: float, id: String) -> float:
	voice_cues[id] = at
	timeline.add(at, Audio.speak.bind(id))
	return at + VoiceLines.stream(id).get_length()


func skip() -> void:
	if _skipped or timeline.is_finished():
		return
	_skipped = true
	set_process(false)
	Audio.stop_voice()
	Audio.stop_sfx()
	finished.emit()


## Leaves the view of the last act on screen, also when the film was skipped.
func show_last_act() -> void:
	if current != _last:
		_begin(_last)


## The last stage must be gone first, because each one brings its own sky.
func _begin(act: Act) -> void:
	if current != null:
		remove_child(current)
		current.queue_free()
	current = act
	act.build()
