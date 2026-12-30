extends GutTest
## Every asset the game asks for by name must exist.


func test_every_line_has_a_voice_and_a_subtitle() -> void:
	assert_gt(VoiceLines.ids().size(), 10)
	for id: String in VoiceLines.ids():
		assert_true(ResourceLoader.exists("res://assets/voice/%s.ogg" % id), id)
		assert_gt(VoiceLines.text(id).length(), 3, id)
		assert_false(VoiceLines.speaker(id).is_empty(), id)


func test_every_sprite_builds_all_its_frames() -> void:
	for sprite: String in SpriteActor.INDEX.data:
		var actor: SpriteActor = SpriteActor.create(sprite)
		var animations: Dictionary = SpriteActor.INDEX.data[sprite]["animations"]
		for key: String in animations:
			assert_eq(actor.sprite_frames.get_frame_count(key), int(animations[key]["frames"]))
			var last: AtlasTexture = actor.sprite_frames.get_frame_texture(
				key, actor.sprite_frames.get_frame_count(key) - 1
			)
			assert_lte(last.region.end.x, float(last.atlas.get_width()), "%s %s" % [sprite, key])
		actor.free()


func test_every_fighter_has_a_portrait() -> void:
	for id: String in ["amihan", "magellan", "kaito", "knight_sword", "knight_gun"]:
		assert_not_null(SpriteActor.portrait(id))


func test_every_music_track_is_credited() -> void:
	var credits: String = FileAccess.get_file_as_string("res://assets/CREDITS.md")
	for file: String in DirAccess.get_files_at("res://assets/audio/music"):
		if file.ends_with(".ogg"):
			assert_string_contains(credits, "music/%s" % file)


func test_every_sound_in_the_code_exists_and_every_sound_file_is_used() -> void:
	var code: String = _read_scripts("res://src")
	var calls: RegEx = RegEx.create_from_string(
		'play_(music|sfx|ambience)(?:\\.bind)?\\("([a-z_]+)"'
	)
	for call: RegExMatch in calls.search_all(code):
		var path: String = {
			"music": "res://assets/audio/music/%s.ogg",
			"sfx": "res://assets/audio/sfx/%s.wav",
			"ambience": "res://assets/audio/sfx/%s.ogg",
		}[call.get_string(1)]
		var sound: String = call.get_string(2)
		for number: int in range(1, Audio.VARIANTS.get(sound, 1) + 1):
			var file: String = "%s_%d" % [sound, number] if sound in Audio.VARIANTS else sound
			assert_true(ResourceLoader.exists(path % file), call.get_string())
	for folder: String in ["music", "sfx"]:
		for file: String in DirAccess.get_files_at("res://assets/audio/%s" % folder):
			if not file.ends_with(".import"):
				var sound: String = file.get_basename().rstrip("0123456789").trim_suffix("_")
				assert_true(code.contains('"%s"' % sound), "%s is never played" % file)


func _read_scripts(folder: String) -> String:
	var code: String = ""
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			code += FileAccess.get_file_as_string("%s/%s" % [folder, file])
	for inner: String in DirAccess.get_directories_at(folder):
		code += _read_scripts("%s/%s" % [folder, inner])
	return code


## The Boxer Codex: only the men wear ornaments on their legs. See docs/decisions/0011.
func test_women_wear_no_anklets() -> void:
	assert_gt(_gold_at_the_ankles("guard"), 0, "men do")
	for woman: String in ["amihan", "villager_a", "villager_b", "loom_woman", "innkeeper"]:
		assert_eq(_gold_at_the_ankles(woman), 0, woman)


func _gold_at_the_ankles(sprite: String) -> int:
	var actor: SpriteActor = SpriteActor.create(sprite)
	var picture: Image = actor.sprite_frames.get_frame_texture(&"idle", 0).get_image()
	actor.free()
	picture.decompress()
	var used: Rect2i = picture.get_used_rect()
	var gold: int = 0
	for y: int in range(used.end.y - 9, used.end.y - 5):
		for x: int in range(used.position.x, used.end.x):
			var color: Color = picture.get_pixel(x, y)
			if color.a > 0.5 and color.g > 0.7 and color.b < 0.5:
				gold += 1
	return gold
