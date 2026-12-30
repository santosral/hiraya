class_name TurnBar
extends HBoxContainer
## Portraits in the order they will act. The first one is acting now.

const NOW_SIZE: float = 116.0
const NEXT_SIZE: float = 80.0

var shown: Array[StringName] = []


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_turns(turns: Array[Combatant]) -> void:
	shown.clear()
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	for index: int in turns.size():
		shown.append(turns[index].key)
		add_child(_card(turns[index], index))


func _card(fighter: Combatant, index: int) -> Control:
	var data: CombatantData = fighter.data
	var is_now: bool = index == 0
	var side: float = NOW_SIZE if is_now else NEXT_SIZE
	var column: VBoxContainer = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 0)
	var frame: PanelContainer = PanelContainer.new()
	var color: Color = UiTheme.HERO if data.is_hero else UiTheme.ENEMY
	var box: StyleBoxFlat = UiTheme.panel(UiTheme.GOLD if is_now else color, 4.0)
	box.bg_color = Color(color.darkened(0.65), 0.9)
	box.set_border_width_all(4 if is_now else 3)
	frame.add_theme_stylebox_override("panel", box)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face: TextureRect = TextureRect.new()
	face.texture = SpriteActor.portrait(data.id)
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(side, side)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(face)
	column.add_child(frame)
	if index < 2:
		var caption: Label = UiTheme.label(fighter.label if is_now else "Next", 26)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(caption)
	return column
