class_name Main
extends Node
## Runs the game: title, cinematic, battle, result, and back again.

signal stage_changed(stage: Stage)

enum Stage { TITLE, CINEMATIC, BATTLE, RESULT }

const QUIT_DELAY: float = 0.15
const START: String = "Begin"
const QUIT: String = "Quit"
const RETRY: String = "Fight again"
const TO_TITLE: String = "Title screen"

var stage: Stage = Stage.TITLE
var battle: Battle
var cinematic: Cinematic
## Set before a battle starts to make it repeatable.
var battle_seed: int = -1

var _camera: CameraRig = CameraRig.new()
var _screen: ScreenFade = ScreenFade.new()
var _subtitles: Subtitles = Subtitles.new()
var _hint: SkipHint = SkipHint.new()
var _scenery: Node3D
var _menu: MenuScreen


func _ready() -> void:
	get_tree().auto_accept_quit = false
	for node: Node in [_camera, _screen, _subtitles, _hint]:
		add_child(node)
	_show_title()
	if "--bot" in OS.get_cmdline_user_args():
		add_child(PlaytestBot.new(self))


func _unhandled_input(event: InputEvent) -> void:
	if stage == Stage.CINEMATIC and event.is_action_pressed("skip"):
		get_viewport().set_input_as_handled()
		cinematic.skip()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit()


## The audio thread needs a moment to let go of the music, or Godot reports leaks.
func quit(code: int = 0) -> void:
	Audio.silence()
	await get_tree().create_timer(QUIT_DELAY, true, false, true).timeout
	get_tree().quit(code)


func _show_title() -> void:
	_clear()
	_scenery = TitleScene.new(_camera)
	add_child(_scenery)
	_screen.show_bars(false)
	_screen.reveal(1.2)
	Audio.play_music("title", 1.5)
	Audio.play_ambience("wind", -14.0)
	var choices: Array[String] = [START, QUIT]
	_open_menu("Hiraya", "The Last Summoner", choices)
	_enter(Stage.TITLE)


func _start_cinematic() -> void:
	_screen.cover(Color.BLACK, 0.7)
	await _screen.settled
	_clear()
	cinematic = Cinematic.new(_camera, _screen)
	cinematic.finished.connect(_start_battle)
	_scenery = cinematic
	add_child(cinematic)
	_hint.appear()
	_enter(Stage.CINEMATIC)


func _start_battle() -> void:
	_clear()
	_screen.flash(Color.WHITE, 0.9)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if battle_seed >= 0:
		rng.seed = battle_seed
	battle = Battle.new(_camera, _screen, rng)
	battle.finished.connect(_show_result)
	_scenery = battle
	add_child(battle)
	_subtitles.raised = true
	_enter(Stage.BATTLE)


func _show_result(won: bool) -> void:
	var choices: Array[String] = [TO_TITLE, RETRY]
	if won:
		_open_menu("Victory", "The city still burns, but its dead are free.", choices)
	else:
		choices.reverse()
		_open_menu("Defeat", "The last summoner has fallen.", choices)
	_screen.cover(Color(0.02, 0.0, 0.05, 0.55), 0.8)
	_enter(Stage.RESULT)


func _open_menu(heading: String, subheading: String, choices: Array[String]) -> void:
	_menu = MenuScreen.new(heading, subheading, choices)
	_menu.picked.connect(_on_picked)
	add_child(_menu)


func _on_picked(choice: String) -> void:
	match choice:
		START:
			_start_cinematic()
		RETRY:
			_start_battle()
		TO_TITLE:
			_show_title()
		QUIT:
			quit()


func _enter(next: Stage) -> void:
	stage = next
	stage_changed.emit(stage)


## Removes the current scene. Only one may exist, because each brings its own sky.
func _clear() -> void:
	Audio.stop_voice()
	_subtitles.raised = false
	_hint.vanish()
	for node: Node in [_scenery, _menu]:
		if is_instance_valid(node):
			node.queue_free()
			remove_child(node)
	_scenery = null
	_menu = null
	battle = null
	cinematic = null
