class_name ScreenFade
extends CanvasLayer
## Covers the screen with a color, for fades and flashes, plus film bars and a vignette.

signal settled

const BAR_HEIGHT: float = 104.0
const VIGNETTE: Shader = preload("res://src/ui/vignette.gdshader")

var _cover: ColorRect
var _bars: Array[ColorRect] = []
var _tween: Tween


func _ready() -> void:
	layer = 10
	# The vignette sits below the interface, so it darkens only the picture.
	var below: CanvasLayer = CanvasLayer.new()
	below.layer = 1
	add_child(below)
	var vignette: ColorRect = _full_rect(below)
	vignette.material = ShaderMaterial.new()
	(vignette.material as ShaderMaterial).shader = VIGNETTE
	for preset: Control.LayoutPreset in [Control.PRESET_TOP_WIDE, Control.PRESET_BOTTOM_WIDE]:
		var strip: ColorRect = ColorRect.new()
		strip.color = Color.BLACK
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		strip.set_anchors_and_offsets_preset(preset)
		strip.grow_vertical = (
			Control.GROW_DIRECTION_END
			if preset == Control.PRESET_TOP_WIDE
			else Control.GROW_DIRECTION_BEGIN
		)
		add_child(strip)
		_bars.append(strip)
	_cover = _full_rect(self)
	_cover.color = Color.BLACK


## Fades the cover away.
func reveal(time: float) -> void:
	_fade_to(Color(_cover.color, 0.0), time)


func cover(color: Color, time: float) -> void:
	if _cover.color.a == 0.0:
		_cover.color = Color(color, 0.0)
	_fade_to(color, time)


## A burst of color that hides a cut.
func flash(color: Color, time: float) -> void:
	_cover.color = color
	reveal(time)


func show_bars(visible_bars: bool) -> void:
	var height: float = BAR_HEIGHT if visible_bars else 0.0
	var tween: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for strip: ColorRect in _bars:
		tween.tween_property(strip, "custom_minimum_size:y", height, 0.6)


func _fade_to(color: Color, time: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_cover, "color", color, time)
	_tween.tween_callback(settled.emit)


func _full_rect(parent: Node) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect
