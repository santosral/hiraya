class_name PauseMenu
extends MenuScreen
## Stops the game while it is open. The menu button closes it again.

const RESUME: String = "Resume"
const QUIT: String = "Quit to title"


func _init() -> void:
	super("Paused", "", [RESUME, QUIT])
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.02, 0.0, 0.05, 0.62)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	super()
	get_tree().paused = true


func _exit_tree() -> void:
	get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"menu"):
		get_viewport().set_input_as_handled()
		_pick(RESUME)
