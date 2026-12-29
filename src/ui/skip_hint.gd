class_name SkipHint
extends CanvasLayer
## Tells the player how to skip the cinematic.

const TEXT: String = "Esc / Start: skip"

var _label: Label = UiTheme.label(TEXT, 28, Color(1, 1, 1, 0.75))


func _ready() -> void:
	layer = 20
	add_child(_label)
	_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 32)
	_label.hide()


func appear() -> void:
	_label.show()


func vanish() -> void:
	_label.hide()
