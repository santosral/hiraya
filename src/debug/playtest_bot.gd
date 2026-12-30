class_name PlaytestBot
extends Node
## Plays the game through real input events and takes screenshots.
## Start the game with `-- --bot [--skip] [--shots=<folder>]`. Exits 0 when it got through.

const HURRY: float = 4.0
const TIME_LIMIT: float = 1020.0
## Frames that take longer are listed, in seconds.
const SLOW_FRAME: float = 0.2
const PRESS_EVERY: float = 0.6
const SHOT_EVERY: float = 3.0

## For tests: plays without ending the game.
var is_quiet: bool = false
var tour: TownTour = TownTour.new()

var _main: Main
var _shots: String = ""
var _skips: bool = false
var _summoned: bool = false
var _talked: Array[Talk] = []
var _menus_shot: Array[String] = []
var _until_press: float = 1.5
var _until_shot: float = 1.0
var _elapsed: float = 0.0
var _shot_count: int = 0
var _last_frame: int = 0
var _slowest: Dictionary[Main.Stage, float] = {}
var _frames: Dictionary[Main.Stage, int] = {}
var _spent: Dictionary[Main.Stage, float] = {}


func _init(main: Main) -> void:
	_main = main


func _ready() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--shots="):
			_shots = argument.trim_prefix("--shots=")
		elif argument == "--skip":
			_skips = true
		elif argument == "--fast":
			_hurry()
		elif argument.begins_with("--from="):
			_start_at.call_deferred(argument.trim_prefix("--from="))
	_last_frame = Time.get_ticks_usec()
	_main.battle_seed = 3
	_main.stage_changed.connect(_on_stage_changed)


## More steps a second, so that each one is as small as in the real game.
func _hurry() -> void:
	Engine.time_scale = HURRY
	Engine.physics_ticks_per_second = int(60 * HURRY)
	Engine.max_physics_steps_per_frame = int(8 * HURRY)


func _start_at(place: String) -> void:
	_main._start_journey()
	if place == "town":
		await _main._enter_town()
	# The jump loads several places at once, which no player sees.
	_frames.clear()
	_spent.clear()
	_slowest.clear()
	_last_frame = Time.get_ticks_usec()


func _process(delta: float) -> void:
	_elapsed += delta
	_measure()
	if _elapsed > TIME_LIMIT:
		_stop(1, "out of time in stage %s" % Main.Stage.keys()[_main.stage])
		return
	_until_shot -= delta
	if _until_shot <= 0.0 and not _shots.is_empty():
		_until_shot = SHOT_EVERY
		_take_shot()
	_until_press -= delta
	if _until_press <= 0.0:
		_until_press = PRESS_EVERY
		_play()


## Steers in every physics step, or she would overshoot when frames are slow.
func _physics_process(_delta: float) -> void:
	_walk()


func _on_stage_changed(stage: Main.Stage) -> void:
	print("bot: %s at %.1f s" % [Main.Stage.keys()[stage], _elapsed])
	if stage in [Main.Stage.ROOM, Main.Stage.LEADER]:
		tour.move_on()
	_until_press = 2.0


func _play() -> void:
	match _main.stage:
		Main.Stage.CINEMATIC, Main.Stage.ENDING, Main.Stage.RESCUE, Main.Stage.LEADER:
			if _skips:
				_press("skip")
		Main.Stage.BATTLE:
			_play_battle()
		Main.Stage.SKIRMISH:
			_play_skirmish()
		Main.Stage.TRAIL:
			_play_road()
		Main.Stage.TOWN, Main.Stage.ROOM:
			_play_town()
		_:
			_press("ui_accept")


## Talks to everyone on the way once, and knocks on the gate.
func _play_road() -> void:
	var talk: Talk = _next_talk()
	if _main.road.is_talking():
		# Counted here and not when the button is pressed, because the talk may fail to start.
		if _main.road.current_talk() not in _talked:
			_talked.append(_main.road.current_talk())
		_press("ui_accept")
	elif talk != null and _main.road.hud.prompt_text() == "Talk":
		_press("ui_accept")
	elif _main.road.hud.prompt_text().begins_with("Enter"):
		if _talked.size() < Road.TALKS.size():
			_stop(1, "missed somebody on the road")
			return
		_press("ui_accept")


## Visits everything, meets the leader, and stops once she has walked on after the message.
func _play_town() -> void:
	var place: Stroll = _main.stroll
	if place.is_talking():
		tour.hear(place.current_talk(), place)
		_press("ui_accept")
	elif tour.is_at_the_end(place):
		tour.move_on()
		_stop(0, "walked on through Cainta after the demo message")
	elif tour.is_there(place):
		_press("ui_accept")


## Someone close by who has not been talked to yet.
func _next_talk() -> Talk:
	for talk: Talk in Road.TALKS:
		if talk not in _talked and absf(talk.at.x - _main.road.walker.position.x) < 3.0:
			return talk
	return null


## Holds the keys that lead to the next person, or to the gate.
func _walk() -> void:
	var wanted: Array[StringName] = []
	if _main.stage == Main.Stage.TRAIL:
		var talk: Talk = _next_talk()
		var at: Vector3 = _main.road.walker.position
		if talk == null:
			wanted = RoadGuide.steer(at)
		else:
			wanted = RoadGuide.toward(at, talk.at + Vector3(-1.1, 0.0, 0.7))
	elif _main.stroll != null and not _main.stroll.is_talking():
		wanted = tour.steer(_main.stroll)
	for action: StringName in [&"walk_left", &"walk_right", &"walk_up", &"walk_down"]:
		if action in wanted:
			Input.action_press(action)
		else:
			Input.action_release(action)


## Summons whenever it can, otherwise attacks.
func _play_battle() -> void:
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused == null or not focused.is_visible_in_tree():
		return
	if focused is Button and (focused as Button).text not in _menus_shot:
		_menus_shot.append((focused as Button).text)
		_until_shot = 0.0
		return
	var hero: Combatant = _main.battle.state.combatants[0]
	var can_summon: bool = hero.can_use(hero.data.actions[1])
	if focused is Button and (focused as Button).text == "Attack" and can_summon and not _summoned:
		_summoned = true
		_press("ui_down")
		return
	_summoned = false
	_press("ui_accept")


## Heals whoever is hurt, breathes white fire once, and otherwise uses the strongest cut.
func _play_skirmish() -> void:
	var focused: Button = get_viewport().gui_get_focus_owner() as Button
	if focused == null or not focused.is_visible_in_tree():
		return
	if focused.text not in _menus_shot:
		_menus_shot.append(focused.text)
		_until_shot = 0.0
		return
	var wanted: Button = _find_choice(focused.get_parent())
	if wanted == focused:
		_press("ui_accept")
	else:
		_press("ui_down" if wanted.get_index() > focused.get_index() else "ui_up")


## The entry to pick from a list of actions or targets.
func _find_choice(list: Node) -> Button:
	var heroes: Array[Combatant] = _main.battle.state.living(true)
	heroes.sort_custom(func(a: Combatant, b: Combatant) -> bool: return a.hp < b.hp)
	var wishes: Array[String] = ["Langit's Breath", "Heavy Slash", heroes[0].label]
	if heroes[0].hp_share() < 0.45:
		wishes.push_front("Heal")
	for wish: String in wishes:
		for button: Button in list.get_children():
			if button.text.begins_with(wish) and not button.disabled:
				return button
	return list.get_child(0)


func _press(action: StringName) -> void:
	for is_down: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = is_down
		Input.parse_input_event(event)


## Uses the clock, because Godot caps `delta` after a freeze.
func _measure() -> void:
	var now: int = Time.get_ticks_usec()
	var spent: float = (now - _last_frame) / 1_000_000.0
	_last_frame = now
	var stage: Main.Stage = _main.stage
	if spent > SLOW_FRAME:
		print("bot: a frame took %.0f ms at %.1f s" % [spent * 1000.0, _elapsed])
	_frames[stage] = _frames.get(stage, 0) + 1
	_spent[stage] = _spent.get(stage, 0.0) + spent
	_slowest[stage] = maxf(_slowest.get(stage, 0.0), spent)


func _take_shot() -> void:
	await RenderingServer.frame_post_draw
	_shot_count += 1
	var stage: String = Main.Stage.keys()[_main.stage].to_lower()
	var image: Image = get_viewport().get_texture().get_image()
	image.save_jpg("%s/%03d_%s.jpg" % [_shots, _shot_count, stage], 0.9)


func _stop(code: int, reason: String) -> void:
	set_process(false)
	if is_quiet:
		return
	for stage: Main.Stage in _frames:
		# The slowest frame has its own limit, so one hitch does not lower the average too.
		var fps: float = (_frames[stage] - 1) / maxf(_spent[stage] - _slowest[stage], 0.001)
		var worst: float = _slowest[stage] * 1000.0
		print(
			(
				"bot: %s ran at %.0f fps, slowest frame %.0f ms"
				% [Main.Stage.keys()[stage], fps, worst]
			)
		)
	print("bot: %s, %s" % ["PASS" if code == 0 else "FAIL", reason])
	_main.quit(code)
