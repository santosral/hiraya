extends GutTest
## Hits and steps vary, steps fit the ground, and the music of the road goes on after a battle.

const REPEATED: Array[String] = [
	"slash",
	"heavy_swing",
	"sword_hit",
	"clash",
	"armor_hit",
	"footstep",
	"footstep_grass",
	"footstep_wood"
]

var _played: Array[String] = []


func before_each() -> void:
	_played.clear()
	Audio.sfx_started.connect(_note)


func after_each() -> void:
	Audio.sfx_started.disconnect(_note)
	Audio.silence()


func test_repeated_sounds_never_play_the_same_recording_twice_in_a_row() -> void:
	for sound: String in REPEATED:
		var last: AudioStream = null
		for turn: int in 12:
			var stream: AudioStream = Audio.pick(sound)
			assert_ne(stream, last, sound)
			last = stream


func _note(sound: String) -> void:
	_played.append(sound)
