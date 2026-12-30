class_name RoadHud
extends CanvasLayer
## What the player reads on the road: the place, the controls, a prompt and dialogue.

const CONTROLS: String = (
	"Walk: arrows, WASD or stick     Run: Shift / B" + "     Talk: Enter / A     Menu: Esc / Start"
)
const MARGIN: int = 44

var _place: Label
var _controls: Label = UiTheme.label(CONTROLS, 28, Color(1, 1, 1, 0.8))
var _prompt: PanelContainer = PanelContainer.new()
var _prompt_label: Label = UiTheme.label("", 34, Color.WHITE, UiTheme.BOLD_FONT)
var _box: PanelContainer = PanelContainer.new()
var _speaker: Label = UiTheme.label("", 32, UiTheme.GOLD, UiTheme.TITLE_FONT)
var _line: Label = UiTheme.label("", 40)


func _init(title: String) -> void:
	_place = UiTheme.label(title, 64, UiTheme.GOLD, UiTheme.TITLE_FONT)


func _ready() -> void:
	layer = 5
	var root: Control = Control.new()
	root.theme = UiTheme.create()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	for part: Control in [_place, _controls, _prompt, _box]:
		root.add_child(part)
	_prompt.add_child(_prompt_label)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_child(_speaker)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_line)
	_box.add_child(column)
	_box.custom_minimum_size = Vector2(1240, 210)
	_place.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 90
	)
	for part: Control in [_controls, _box]:
		part.set_anchors_and_offsets_preset(
			Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, MARGIN
		)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_prompt.hide()
	_box.hide()


## Shows the name of the place and the controls for a while.
func introduce() -> void:
	for label: Label in [_place, _controls]:
		label.modulate.a = 0.0
		var tween: Tween = create_tween()
		tween.tween_property(label, "modulate:a", 1.0, 0.8)
		tween.tween_interval(3.5 if label == _place else 8.0)
		tween.tween_property(label, "modulate:a", 0.0, 1.2)


func hide_introduction() -> void:
	_place.hide()
	_controls.hide()


## An empty text takes the prompt away.
func show_prompt(text: String) -> void:
	_prompt.visible = not text.is_empty()
	if _prompt_label.text != text:
		_prompt_label.text = text
		_prompt.reset_size()


func place_prompt(at: Vector2) -> void:
	_prompt.position = at - Vector2(_prompt.size.x / 2.0, _prompt.size.y)


func prompt_text() -> String:
	return _prompt_label.text if _prompt.visible else ""


func show_line(line: String) -> void:
	hide_introduction()
	_box.show()
	_speaker.text = Talk.speaker_of(line)
	_line.text = Talk.text_of(line)


func close_dialogue() -> void:
	_box.hide()


func dialogue_text() -> String:
	return _line.text if _box.visible else ""


func dialogue_area() -> Rect2:
	return _box.get_global_rect()
