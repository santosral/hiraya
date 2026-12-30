extends Node
## Plays music, ambience, effects and voices. An autoload, so music survives scene changes.

signal line_started(id: String)
signal line_finished
signal sfx_started(sound: String)

const SFX_PLAYERS: int = 16
const SILENT_DB: float = -60.0
## How many recordings there are of a sound that is heard often.
const VARIANTS: Dictionary[String, int] = {
	"slash": 3,
	"heavy_swing": 3,
	"sword_hit": 3,
	"clash": 3,
	"armor_hit": 3,
	"sword_draw": 2,
	"dark_slash": 2,
	"footstep": 3,
	"footstep_grass": 3,
	"footstep_wood": 3,
}
## Brings every track to about -18.4 LUFS, as measured by ffmpeg's ebur128.
const MUSIC_DB: Dictionary[String, float] = {
	"title": -1.1,
	"victory": -1.1,
	"cainta": -0.6,
	"dark": 0.8,
	"fall": 0.6,
	"standoff": 1.7,
	"tondo": 1.9,
}

var current_music: String = ""

var _music: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _voice: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _next_sfx: int = 0
var _last_variant: Dictionary[String, int] = {}
## Where a track was cut off, in seconds.
var _left_at: Dictionary[String, float] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music = _add_player(&"Music")
	_ambience = _add_player(&"SFX")
	_voice = _add_player(&"Voice")
	_voice.finished.connect(line_finished.emit)
	for i: int in SFX_PLAYERS:
		_sfx.append(_add_player(&"SFX"))


## Fades from the current track to another one. An empty name fades to silence.
## With `goes_on`, a track continues where it was cut off.
func play_music(track: String, fade: float = 1.0, goes_on: bool = false) -> void:
	if track == current_music:
		return
	_left_at[current_music] = _music.get_playback_position()
	current_music = track
	_fade_out(_music, fade)
	_music = _add_player(&"Music")
	if not track.is_empty():
		_start_loop(
			_music,
			"res://assets/audio/music/%s.ogg" % track,
			MUSIC_DB.get(track, 0.0),
			minf(fade, 0.4)
		)
		if goes_on:
			_music.seek(_left_at.get(track, 0.0))


func music_position() -> float:
	return _music.get_playback_position()


func play_ambience(sound: String, volume_db: float = 0.0, fade: float = 1.0) -> void:
	_fade_out(_ambience, fade)
	_ambience = _add_player(&"SFX")
	if not sound.is_empty():
		_start_loop(_ambience, "res://assets/audio/sfx/%s.ogg" % sound, volume_db, fade)


func play_sfx(sound: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var player: AudioStreamPlayer = _sfx[_next_sfx]
	_next_sfx = (_next_sfx + 1) % SFX_PLAYERS
	player.stream = pick(sound)
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()
	sfx_started.emit(sound)


## A recording of a sound, never the same one twice in a row.
func pick(sound: String) -> AudioStream:
	var count: int = VARIANTS.get(sound, 1)
	if count == 1:
		return load("res://assets/audio/sfx/%s.wav" % sound)
	var last: int = _last_variant.get(sound, 0)
	_last_variant[sound] = (last + randi_range(1, count - 1)) % count
	return load("res://assets/audio/sfx/%s_%d.wav" % [sound, _last_variant[sound] + 1])


## Speaks a line, cutting off the previous one, and returns how long it takes.
func speak(id: String) -> float:
	stop_voice()
	_voice.stream = VoiceLines.stream(id)
	_voice.play()
	line_started.emit(id)
	return _voice.stream.get_length()


func is_speaking() -> bool:
	return _voice.playing


func stop_voice() -> void:
	if _voice.playing:
		_voice.stop()
		line_finished.emit()


## Stops everything at once, without fading.
func silence() -> void:
	current_music = ""
	for player: AudioStreamPlayer in find_children("*", "AudioStreamPlayer", true, false):
		player.stop()


func _exit_tree() -> void:
	silence()


func stop_sfx() -> void:
	for player: AudioStreamPlayer in _sfx:
		player.stop()


func _add_player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _start_loop(player: AudioStreamPlayer, path: String, volume_db: float, fade: float) -> void:
	var stream: AudioStreamOggVorbis = load(path)
	stream.loop = true
	player.stream = stream
	player.volume_db = SILENT_DB
	player.play()
	(
		create_tween()
		. tween_property(player, "volume_db", volume_db, fade)
		. set_ease(Tween.EASE_OUT)
		. set_trans(Tween.TRANS_EXPO)
	)


func _fade_out(player: AudioStreamPlayer, fade: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(player, "volume_db", SILENT_DB, fade).set_ease(Tween.EASE_IN)
	tween.tween_callback(player.queue_free)
