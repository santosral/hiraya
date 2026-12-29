extends GutTest
## Godot compiles a script only when something loads it. This loads all of them, so that
## type errors in unused scripts are found too.


func test_every_script_compiles() -> void:
	var paths: Array[String] = _scripts_in("res://src")
	assert_gt(paths.size(), 20)
	for path: String in paths:
		var script: GDScript = load(path)
		assert_true(script != null and script.can_instantiate(), path)


func _scripts_in(folder: String) -> Array[String]:
	var paths: Array[String] = []
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			paths.append(folder.path_join(file))
	for child: String in DirAccess.get_directories_at(folder):
		paths.append_array(_scripts_in(folder.path_join(child)))
	return paths
