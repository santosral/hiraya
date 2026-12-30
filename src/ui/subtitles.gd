class_name Subtitles
extends CanvasLayer
## Shows the line being spoken, with the speaker's name.

const BOTTOM: float = 124.0
## Space kept free on both sides, so long lines wrap.
const SIDES: float = 330.0

var _box: VBoxContainer = VBoxContainer.new()
var _speaker: Label = UiTheme.label("", 34, UiTheme.GOLD, UiTheme.TITLE_FONT)
var _text: Label = UiTheme.label("", 44)
var _fade: Tween


func _ready() -> void:
	layer = 20
	_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_box.alignment = BoxContainer.ALIGNMENT_END
	_box.offset_bottom = -BOTTOM
	_box.offset_left = SIDES
	_box.offset_right = -SIDES
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.modulate.a = 0.0
	add_child(_box)
	for line: Label in [_speaker, _text]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_box.add_child(line)
	Audio.line_started.connect(_on_line_started)
	Audio.line_finished.connect(_fade_to.bind(0.0, 0.25))


func shown_text() -> String:
	return _text.text if _box.modulate.a > 0.0 else ""


## Makes room below, for panels that reach across the bottom of the screen.
func lift(room: float) -> void:
	_box.offset_bottom = -maxf(BOTTOM, room)


func area() -> Rect2:
	return _speaker.get_global_rect().merge(_text.get_global_rect())


func _on_line_started(id: String) -> void:
	_speaker.text = VoiceLines.speaker(id)
	_text.text = VoiceLines.text(id)
	_box.modulate.a = 0.01
	_fade_to(1.0, 0.12)


func _fade_to(alpha: float, time: float) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(_box, "modulate:a", alpha, time)
