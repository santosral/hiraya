class_name EnemyBar
extends VBoxContainer
## An enemy's name and HP, floating above its head.

var combatant: Combatant

var _bar: ProgressBar = UiTheme.bar(UiTheme.ENEMY, Vector2(190, 14))


func _init(enemy: Combatant) -> void:
	combatant = enemy


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 2)
	var title: Label = UiTheme.label(
		combatant.data.display_name, 28, Color.WHITE, UiTheme.BOLD_FONT
	)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	add_child(_bar)
	_bar.max_value = combatant.data.max_hp
	_bar.value = combatant.hp


func refresh() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_bar, "value", combatant.hp, 0.35)
	if not combatant.is_alive():
		tween.tween_property(self, "modulate:a", 0.0, 0.5)
