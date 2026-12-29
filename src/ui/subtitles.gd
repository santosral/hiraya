class_name Subtitles
extends CanvasLayer
## Shows the line being spoken, with the speaker's name.

const BOTTOM: float = 124.0
const ABOVE_MENU: float = 400.0

## Moves the text up, out of the way of the battle menu.
var raised: bool = false:
	set(value):
		raised = value
		_box.offset_bottom = -(ABOVE_MENU if raised else BOTTOM)

var _box: VBoxContainer = VBoxContainer.new()
var _speaker: Label = UiTheme.label("", 34, UiTheme.GOLD, UiTheme.TITLE_FONT)
var _text: Label = UiTheme.label("", 44)
var _fade: Tween


func _ready() -> void:
	layer = 20
	_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_box.alignment = BoxContainer.ALIGNMENT_END
	_box.offset_bottom = -BOTTOM
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.modulate.a = 0.0
	add_child(_box)
	for line: Label in [_speaker, _text]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_box.add_child(line)
	Audio.line_started.connect(_on_line_started)
	Audio.line_finished.connect(_fade_to.bind(0.0, 0.25))


func shown_text() -> String:
	return _text.text if _box.modulate.a > 0.0 else ""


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
