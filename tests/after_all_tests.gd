extends GutHookScript
## The audio thread needs a moment to let go of the last sounds, or Godot reports leaks.


func run() -> void:
	Audio.silence()
	await gut.get_tree().create_timer(0.5, true, false, true).timeout
