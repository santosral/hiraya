extends GutTest
## Godot 4.6 empties a packed array in a `.tres` file when the game is exported, if the script
## gives it a default value. It only shows in the exported game, so no other test can notice.


func test_no_exported_packed_array_has_a_default() -> void:
	var pattern: RegEx = RegEx.create_from_string("@export var \\w+: Packed\\w+Array *=")
	var wrong: Array[String] = []
	for path: String in _scripts("res://src"):
		if pattern.search(FileAccess.get_file_as_string(path)) != null:
			wrong.append(path)
	assert_eq(wrong, [] as Array[String])


func _scripts(folder: String) -> Array[String]:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			found.append(folder.path_join(file))
	for inner: String in DirAccess.get_directories_at(folder):
		found.append_array(_scripts(folder.path_join(inner)))
	return found
