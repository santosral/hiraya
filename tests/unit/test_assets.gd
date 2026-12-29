extends GutTest
## Every asset the game asks for by name must exist.


func test_every_music_track_is_credited() -> void:
	var credits: String = FileAccess.get_file_as_string("res://assets/CREDITS.md")
	for file: String in DirAccess.get_files_at("res://assets/audio/music"):
		if file.ends_with(".ogg"):
			assert_string_contains(credits, "music/%s" % file)
