class_name MenuScreen
extends CanvasLayer
## A big heading with a list of choices: the title screen and the result screens.

signal picked(choice: String)

var _heading: String
var _subheading: String
var _choices: Array[String]
var _is_done: bool = false


func _init(heading: String, subheading: String, choices: Array[String]) -> void:
	_heading = heading
	_subheading = subheading
	_choices = choices


func _ready() -> void:
	layer = 15
	var column: VBoxContainer = VBoxContainer.new()
	column.theme = UiTheme.create()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(column)
	var title: Label = UiTheme.label(_heading, 170, UiTheme.GOLD, UiTheme.TITLE_FONT)
	var tagline: Label = UiTheme.label(_subheading, 42)
	for line: Label in [title, tagline]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(line)
	var gap: Control = Control.new()
	gap.custom_minimum_size.y = 90.0
	column.add_child(gap)
	for choice: String in _choices:
		_add_choice(column, choice)
	column.modulate.a = 0.0
	create_tween().tween_property(column, "modulate:a", 1.0, 0.8)


func _add_choice(column: VBoxContainer, choice: String) -> void:
	var button: Button = Button.new()
	button.text = choice
	button.custom_minimum_size.x = 340.0
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 44)
	button.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.08, 0.9))
	button.add_theme_constant_override("outline_size", 8)
	button.pressed.connect(_pick.bind(choice))
	button.mouse_entered.connect(button.grab_focus)
	column.add_child(button)
	if choice == _choices[0]:
		button.grab_focus()
	button.focus_entered.connect(Audio.play_sfx.bind("menu_move", -8.0))


func _pick(choice: String) -> void:
	if _is_done:
		return
	_is_done = true
	Audio.play_sfx("menu_confirm")
	picked.emit(choice)
