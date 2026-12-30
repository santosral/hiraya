extends GutTest

var _camera: CameraRig
var _screen: ScreenFade
var _cinematic: Cinematic


func before_each() -> void:
	_camera = CameraRig.new()
	_screen = ScreenFade.new()
	add_child_autofree(_camera)
	add_child_autofree(_screen)
	_cinematic = _film(Cinematic.OPENING)


func after_each() -> void:
	Engine.time_scale = 1.0
	Audio.silence()


func test_voice_lines_never_overlap() -> void:
	for film: Cinematic in [
		_cinematic, _film(Cinematic.ENDING), _film(Cinematic.RESCUE), _film(Cinematic.CAINTA)
	]:
		var ids: Array[String] = []
		ids.assign(film.voice_cues.keys())
		assert_gt(ids.size(), 3)
		for index: int in ids.size() - 1:
			var ends: float = film.voice_cues[ids[index]]
			ends += VoiceLines.stream(ids[index]).get_length()
			assert_lt(ends, film.voice_cues[ids[index + 1]], "%s is cut off" % ids[index])
		var last: float = film.voice_cues[ids[-1]] + VoiceLines.stream(ids[-1]).get_length()
		assert_lt(last, film.timeline.duration(), "the last line is cut off")


func test_every_line_in_the_script_is_used() -> void:
	var battles: String = ""
	for file: String in ["battle_moves", "battle_plan", "skirmish_moves", "skirmish_plan"]:
		battles += FileAccess.get_file_as_string("res://src/battle/%s.gd" % file)
	var used: Array[String] = []
	for acts: Array[GDScript] in [
		Cinematic.OPENING, Cinematic.ENDING, Cinematic.RESCUE, Cinematic.CAINTA
	]:
		used.append_array(_film(acts).voice_cues.keys())
	for id: String in VoiceLines.ids():
		assert_true(id in used or battles.contains('"%s"' % id), "%s is never spoken" % id)


func test_opening_plays_to_the_end_without_input() -> void:
	watch_signals(_cinematic)
	Engine.time_scale = 20.0
	await wait_for_signal(_cinematic.finished, 600.0)
	assert_signal_emit_count(_cinematic, "finished", 1)
	var cast: BattleCast = _cinematic.current.get("cast")
	assert_true(cast.magellan.visible)
	assert_true(cast.amihan.visible)
	# The battle starts from the same places, so the cut to it does not jump.
	assert_almost_eq(cast.amihan.position, BattleCast.AMIHAN_AT, Vector3.ONE * 0.01)
	assert_almost_eq(cast.magellan.position, BattleCast.MAGELLAN_AT, Vector3.ONE * 0.01)


func test_ending_plays_to_the_end_without_input() -> void:
	var ending: Cinematic = _film(Cinematic.ENDING)
	remove_child(_cinematic)
	_cinematic.free()
	watch_signals(ending)
	Engine.time_scale = 20.0
	await wait_for_signal(ending.finished, 300.0)
	assert_signal_emit_count(ending, "finished", 1)


func test_kaito_takes_amihan_away_from_magellan_who_stays_unbeaten() -> void:
	var rescue: Cinematic = _film(Cinematic.RESCUE)
	remove_child(_cinematic)
	_cinematic.free()
	watch_signals(rescue)
	Engine.time_scale = 20.0
	await wait_until(func() -> bool: return _pose(rescue, "Kaito") == &"block", 60.0)
	assert_eq(_pose(rescue, "Kaito"), &"block")
	await wait_until(func() -> bool: return _pose(rescue, "Kaito") == &"carry", 60.0)
	assert_eq(_pose(rescue, "Kaito"), &"carry")
	assert_false(_actor(rescue, "Amihan").visible, "he carries her, so she is part of his sprite")
	assert_ne(_pose(rescue, "Magellan"), &"kneel")
	await wait_for_signal(rescue.finished, 300.0)
	assert_signal_emit_count(rescue, "finished", 1)
	# They set out from the camp, where the player takes over.
	assert_not_null(_actor(rescue, "Kaito"))
	assert_not_null(_actor(rescue, "Amihan"))


func test_skip_ends_it_once_and_silences_it() -> void:
	watch_signals(_cinematic)
	_cinematic.timeline.advance(3.0)
	assert_true(Audio.is_speaking())
	_cinematic.skip()
	_cinematic.skip()
	assert_signal_emit_count(_cinematic, "finished", 1)
	assert_false(Audio.is_speaking())


func test_a_cut_moves_the_camera_and_its_focus_at_once() -> void:
	_camera.cut(Vector3(0, 0, 6), Vector3.ZERO)
	var near: float = (_camera.attributes as CameraAttributesPractical).dof_blur_far_distance
	_camera.cut(Vector3(0, 0, 19), Vector3.ZERO)
	var far: float = (_camera.attributes as CameraAttributesPractical).dof_blur_far_distance
	assert_eq(_camera.position, Vector3(0, 0, 19))
	assert_gt(far, near)


func _actor(film: Cinematic, actor: String) -> SpriteActor:
	return film.find_child(actor, true, false) as SpriteActor


func _pose(film: Cinematic, actor: String) -> StringName:
	return _actor(film, actor).animation if _actor(film, actor) != null else &""


func _film(acts: Array[GDScript]) -> Cinematic:
	var film: Cinematic = Cinematic.new(_camera, _screen, acts)
	add_child_autofree(film)
	return film
