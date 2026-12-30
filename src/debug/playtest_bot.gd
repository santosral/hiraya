class_name PlaytestBot
extends Node
## Plays the game through real input events and takes screenshots.
## Start the game with `-- --bot [--skip] [--shots=<folder>]`. Exits 0 when it got through.

const TIME_LIMIT: float = 480.0
## Frames that take longer are listed, in seconds.
const SLOW_FRAME: float = 0.2
const PRESS_EVERY: float = 0.6
const SHOT_EVERY: float = 3.0

var _main: Main
var _shots: String = ""
var _skips: bool = false
var _seen: Array[Main.Stage] = []
var _summoned: bool = false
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
	_last_frame = Time.get_ticks_usec()
	_main.battle_seed = 3
	_main.stage_changed.connect(_on_stage_changed)


func _process(delta: float) -> void:
	_elapsed += delta
	_measure()
	if _elapsed > TIME_LIMIT:
		_stop(1, "out of time in stage %s" % Main.Stage.keys()[_main.stage])
		return
	_walk()
	_until_shot -= delta
	if _until_shot <= 0.0 and not _shots.is_empty():
		_until_shot = SHOT_EVERY
		_take_shot()
	_until_press -= delta
	if _until_press <= 0.0:
		_until_press = PRESS_EVERY
		_play()


func _on_stage_changed(stage: Main.Stage) -> void:
	print("bot: %s at %.1f s" % [Main.Stage.keys()[stage], _elapsed])
	if stage == Main.Stage.TITLE and Main.Stage.ENDING in _seen:
		_stop(0, "back at the title")
	_seen.append(stage)
	_until_press = 2.0


func _play() -> void:
	match _main.stage:
		Main.Stage.CINEMATIC, Main.Stage.ENDING, Main.Stage.RESCUE:
			if _skips:
				_press("skip")
		Main.Stage.BATTLE:
			_play_battle()
		Main.Stage.TRAIL:
			if not _main.road.hud.prompt_text().is_empty() or _main.road.is_talking():
				_press("ui_accept")
		_:
			_press("ui_accept")


## Holds the keys that lead to the gate, and stops to talk to the first people it meets.
func _walk() -> void:
	var wanted: Array[StringName] = []
	if _main.stage == Main.Stage.TRAIL:
		wanted = RoadGuide.steer(_main.road.walker.position)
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
