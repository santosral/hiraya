extends GutTest
## Every asset the game asks for by name must exist.


func test_every_line_has_a_voice_and_a_subtitle() -> void:
	assert_gt(VoiceLines.ids().size(), 10)
	for id: String in VoiceLines.ids():
		assert_true(ResourceLoader.exists("res://assets/voice/%s.ogg" % id), id)
		assert_gt(VoiceLines.text(id).length(), 3, id)
		assert_false(VoiceLines.speaker(id).is_empty(), id)


func test_every_music_track_is_credited() -> void:
	var credits: String = FileAccess.get_file_as_string("res://assets/CREDITS.md")
	for file: String in DirAccess.get_files_at("res://assets/audio/music"):
		if file.ends_with(".ogg"):
			assert_string_contains(credits, "music/%s" % file)
