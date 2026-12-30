extends GutTest
## The bot's tour must reach everything in Cainta, or the playtest proves too little.


func test_the_tour_meets_everyone_and_enters_both_houses() -> void:
	Engine.time_scale = 10.0
	Engine.physics_ticks_per_second = 600
	Engine.max_physics_steps_per_frame = 80
	var main: Main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	add_child_autofree(main)
	var stages: Array[Main.Stage] = []
	main.stage_changed.connect(func(stage: Main.Stage) -> void: stages.append(stage))
	main._start_journey()
	main._enter_town()
	var bot: PlaytestBot = PlaytestBot.new(main)
	bot.is_quiet = true
	add_child_autofree(bot)
	await wait_until(func() -> bool: return bot.tour.is_over(), 200.0)
	assert_true(bot.tour.is_over())
	assert_eq(stages.count(Main.Stage.ROOM), 2)
	assert_eq(stages.count(Main.Stage.LEADER), 1)
	assert_eq(stages.count(Main.Stage.RESULT), 1)
	assert_eq(main.stage, Main.Stage.TOWN, "she walks on after the message")
	var names: Array = bot.tour.heard.map(func(talk: Talk) -> String: return talk.sprite)
	for talk: Talk in Town.TALKS + Room.TALKS.values():
		assert_has(names, talk.sprite)
	for action: StringName in [&"walk_left", &"walk_right", &"walk_up", &"walk_down"]:
		Input.action_release(action)
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 60
	Engine.max_physics_steps_per_frame = 8
	Audio.silence()
