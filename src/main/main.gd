class_name Main
extends Node
## Runs the game: title, opening, duel, rescue, the road, and back again.

signal stage_changed(stage: Stage)

enum Stage { TITLE, CINEMATIC, BATTLE, ENDING, RESCUE, TRAIL, SKIRMISH, TOWN, ROOM, LEADER, RESULT }

const FILMS: Array[Stage] = [Stage.CINEMATIC, Stage.ENDING, Stage.RESCUE, Stage.LEADER]
const QUIT_DELAY: float = 0.15
const START: String = "Begin"
const QUIT: String = "Quit"
const RETRY: String = "Fight again"
const WALK_ON: String = "Keep walking"
const TO_TITLE: String = "Title screen"
const THANKS: String = (
	"This is the end of the demo. Amihan and Langit will return.\n"
	+ "Thank you for testing Hiraya. Tell us what you felt, and what broke."
)

var stage: Stage = Stage.TITLE
var battle: Battle
var cinematic: Cinematic
## The place the party walks through, if any.
var stroll: Stroll
var road: Road
var journey: Journey
var visit: Visit
## Set before a battle or a journey starts to make it repeatable.
var battle_seed: int = -1

var _camera: CameraRig = CameraRig.new()
var _screen: ScreenFade = ScreenFade.new()
var _subtitles: Subtitles = Subtitles.new()
var _hint: SkipHint = SkipHint.new()
var _scenery: Node3D
## Starts the last battle again.
var _retry: Callable = _start_battle
var _menu: MenuScreen


func _ready() -> void:
	get_tree().auto_accept_quit = false
	for node: Node in [_camera, _screen, _subtitles, _hint]:
		add_child(node)
	_show_title()
	if "--bot" in OS.get_cmdline_user_args():
		add_child(PlaytestBot.new(self))


func _unhandled_input(event: InputEvent) -> void:
	if stage in FILMS and event.is_action_pressed("skip"):
		get_viewport().set_input_as_handled()
		cinematic.skip()
	elif stroll != null and stroll.is_open() and event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		_menu = PauseMenu.new()
		_menu.picked.connect(_on_picked)
		add_child(_menu)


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
	_open_menu("Hiraya", "The Fall of Tondo", choices)
	_enter(Stage.TITLE)


func _start_cinematic() -> void:
	_screen.cover(Color.BLACK, 0.7)
	await _screen.settled
	_clear()
	_play_film(Cinematic.OPENING, _start_battle)
	_enter(Stage.CINEMATIC)


func _play_film(acts: Array[GDScript], then: Callable) -> void:
	cinematic = Cinematic.new(_camera, _screen, acts)
	cinematic.finished.connect(then)
	_scenery = cinematic
	add_child(cinematic)
	_hint.appear()


func _start_battle() -> void:
	_retry = _start_battle
	_fight(BattlePlan.new(), _end_battle)
	_enter(Stage.BATTLE)


func _fight(plan: BattlePlan, then: Callable) -> void:
	_clear()
	_screen.flash(Color.WHITE, 0.9)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if battle_seed >= 0:
		rng.seed = battle_seed
	battle = Battle.new(_camera, _screen, rng, plan)
	battle.finished.connect(then)
	_scenery = battle
	add_child(battle)


## Winning the duel does not save Tondo.
func _end_battle(won: bool) -> void:
	if not won:
		_show_result("Defeat", "The sky will answer if you call again.", [RETRY, TO_TITLE])
		return
	_screen.cover(Color.BLACK, 0.7)
	await _screen.settled
	_clear()
	_play_film(Cinematic.ENDING, _start_rescue)
	_enter(Stage.ENDING)


## Goes straight on from the lost ending.
func _start_rescue() -> void:
	_clear()
	_play_film(Cinematic.RESCUE, _start_journey)
	_enter(Stage.RESCUE)


func _start_journey() -> void:
	journey = Journey.new(battle_seed if battle_seed >= 0 else randi())
	_show_road()


func _show_road() -> void:
	_clear()
	_screen.show_bars(false)
	_screen.reveal(Stroll.SETTLE_TIME)
	road = Road.new(_camera, journey)
	road.arrived.connect(_enter_town)
	road.ambushed.connect(_meet_knights)
	_walk_through(road, Stage.TRAIL)


func _walk_through(place: Stroll, next: Stage) -> void:
	stroll = place
	_scenery = place
	add_child(place)
	_enter(next)


func _enter_town() -> void:
	_screen.cover(Color.BLACK, 0.6)
	await _screen.settled
	visit = Visit.new()
	_show_town()


func _show_town() -> void:
	_clear()
	_screen.show_bars(false)
	_screen.reveal(Stroll.SETTLE_TIME)
	var town: Town = Town.new(_camera, visit)
	town.leader_met.connect(_go_through.bind(_meet_leader))
	_walk_through(town, Stage.TOWN)
	town.door_used.connect(func(door: Door) -> void: _go_through(_show_room.bind(door.id)))


## The story of the demo ends with this film.
func _meet_leader() -> void:
	_clear()
	_play_film(Cinematic.CAINTA, _show_thanks)
	_enter(Stage.LEADER)


func _show_room(id: StringName) -> void:
	_clear()
	_screen.reveal(Stroll.SETTLE_TIME)
	_walk_through(Room.new(_camera, id), Stage.ROOM)
	stroll.door_used.connect(func(_door: Door) -> void: _go_through(_show_town))


## Darkens the screen for a moment while the place behind the door is set up.
func _go_through(next: Callable) -> void:
	_screen.cover(Color.BLACK, 0.4)
	await _screen.settled
	next.call()


func _meet_knights() -> void:
	Audio.play_sfx("sword_draw", 2.0)
	_screen.cover(Color.WHITE, 0.35)
	await _screen.settled
	_start_skirmish()


func _start_skirmish() -> void:
	_retry = _start_skirmish
	_fight(SkirmishPlan.new(journey.encounters.roster, journey.at.x), _end_skirmish)
	_enter(Stage.SKIRMISH)


func _end_skirmish(won: bool) -> void:
	if not won:
		_show_result("Defeat", "Heal before it is too late, and gang up.", [RETRY, TO_TITLE])
		return
	_screen.cover(Color.BLACK, 0.5)
	await _screen.settled
	_show_road()


func _show_thanks() -> void:
	_show_result("Fin", THANKS, [WALK_ON, TO_TITLE])


func _show_result(heading: String, message: String, choices: Array[String]) -> void:
	_open_menu(heading, message, choices)
	_screen.show_bars(false)
	_screen.cover(Color(0.02, 0.0, 0.05, 0.62), 0.8)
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
			_retry.call()
		WALK_ON:
			_go_through(_show_town)
		TO_TITLE, PauseMenu.QUIT:
			_show_title()
		PauseMenu.RESUME:
			_menu.queue_free()
			remove_child(_menu)
			_menu = null
		QUIT:
			quit()


func _enter(next: Stage) -> void:
	stage = next
	_subtitles.lift(BattleHud.PANEL_ROOM if stage == Stage.SKIRMISH else 0.0)
	stage_changed.emit(stage)


## Removes the current scene. Only one may exist, because each brings its own sky.
func _clear() -> void:
	Audio.stop_voice()
	_hint.vanish()
	for node: Node in [_scenery, _menu]:
		if is_instance_valid(node):
			node.queue_free()
			remove_child(node)
	_scenery = null
	_menu = null
	battle = null
	cinematic = null
	road = null
	stroll = null
