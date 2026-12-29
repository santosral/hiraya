class_name UiTheme
extends RefCounted
## Colors, fonts and panels shared by every screen.

const TITLE_FONT: FontVariation = preload("res://src/ui/title_font.tres")
const TEXT_FONT: FontFile = preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
const BOLD_FONT: FontFile = preload("res://assets/fonts/AlegreyaSans-Bold.ttf")
const GOLD: Color = Color(0.93, 0.78, 0.45)
const INK: Color = Color(0.05, 0.05, 0.12, 0.86)
const HERO: Color = Color(0.35, 0.75, 0.9)
const ENEMY: Color = Color(0.88, 0.27, 0.32)


static func create() -> Theme:
	var theme: Theme = Theme.new()
	theme.default_font = TEXT_FONT
	theme.default_font_size = 32
	theme.set_stylebox("panel", "PanelContainer", panel(GOLD.darkened(0.25)))
	theme.set_stylebox("normal", "Button", _button(Color.TRANSPARENT, Color.TRANSPARENT))
	theme.set_stylebox("hover", "Button", _button(Color(1, 1, 1, 0.06), Color.TRANSPARENT))
	theme.set_stylebox("pressed", "Button", _button(Color(GOLD, 0.35), GOLD))
	theme.set_stylebox("focus", "Button", _button(Color(GOLD, 0.16), GOLD))
	theme.set_stylebox("disabled", "Button", _button(Color.TRANSPARENT, Color.TRANSPARENT))
	theme.set_color("font_disabled_color", "Button", Color(0.55, 0.55, 0.6))
	theme.set_color("font_focus_color", "Button", Color.WHITE)
	theme.set_font("font", "Button", BOLD_FONT)
	return theme


static func panel(border: Color, margin: float = 20.0) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = INK
	box.border_color = border
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(margin)
	box.shadow_color = Color(0, 0, 0, 0.35)
	box.shadow_size = 8
	return box


static func label(
	text: String, size: int, color: Color = Color.WHITE, font: Font = TEXT_FONT
) -> Label:
	var result: Label = Label.new()
	result.text = text
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.add_theme_font_override("font", font)
	result.add_theme_font_size_override("font_size", size)
	result.add_theme_color_override("font_color", color)
	result.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.08, 0.9))
	result.add_theme_constant_override("outline_size", maxi(6, size / 4 if size < 60 else size / 7))
	return result


static func bar(fill: Color, size: Vector2) -> ProgressBar:
	var result: ProgressBar = ProgressBar.new()
	result.custom_minimum_size = size
	result.show_percentage = false
	result.step = 0.0
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back: StyleBoxFlat = StyleBoxFlat.new()
	back.bg_color = Color(0.02, 0.02, 0.06, 0.9)
	back.border_color = Color(0, 0, 0, 0.8)
	back.set_border_width_all(2)
	var front: StyleBoxFlat = StyleBoxFlat.new()
	front.bg_color = fill
	front.border_color = fill.lightened(0.45)
	front.border_width_top = 2
	result.add_theme_stylebox_override("background", back)
	result.add_theme_stylebox_override("fill", front)
	return result


static func _button(fill: Color, border: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.border_width_left = 5
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 7
	box.content_margin_bottom = 7
	return box
