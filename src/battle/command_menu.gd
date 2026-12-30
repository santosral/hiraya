class_name CommandMenu
extends PanelContainer
## Lets the player pick an action and, when needed, a target.
## Works with keyboard, gamepad and mouse, because every entry is a focusable button.

signal chosen(action: BattleAction, target: Combatant)
## Whom to point at: the actor, the target in focus, or nobody.
signal aimed(fighter: Combatant)

var _actor: Combatant
var _state: BattleState
var _action: BattleAction
var _title: Label = UiTheme.label("", 28, UiTheme.GOLD, UiTheme.TITLE_FONT)
var _list: VBoxContainer = VBoxContainer.new()
var _hint: Label = UiTheme.label("", 24, Color(0.8, 0.8, 0.88))


func _ready() -> void:
	custom_minimum_size = Vector2(520, 236)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_child(_title)
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_list)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_hint)
	add_child(column)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and _action != null and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Audio.play_sfx("menu_move")
		_list_actions()


func open(actor: Combatant, state: BattleState) -> void:
	_actor = actor
	_state = state
	show()
	_list_actions()


func _list_actions() -> void:
	var previous: BattleAction = _action
	_action = null
	_clear(_actor.label)
	aimed.emit(_actor)
	for action: BattleAction in _actor.data.actions:
		var label: String = action.display_name
		if action.mp_cost > 0:
			label += "   %d MP" % action.mp_cost
		var button: Button = _add_entry(label, action.description, _pick_action.bind(action))
		button.disabled = not _actor.can_use(action)
		if button.disabled:
			button.focus_mode = Control.FOCUS_NONE
		if action == previous:
			button.grab_focus()
	_focus_first()


func _pick_action(action: BattleAction) -> void:
	Audio.play_sfx("menu_confirm")
	if action.hits_all:
		_finish(action, null)
		return
	var targets: Array[Combatant] = _state.targets_for(_actor, action)
	if targets.size() == 1:
		_finish(action, targets[0])
		return
	_action = action
	_clear("%s: choose a target" % action.display_name)
	for target: Combatant in targets:
		var health: String = "%d of %d HP" % [target.hp, target.data.max_hp]
		_add_entry(target.label, health, _pick_target.bind(target)).focus_entered.connect(
			aimed.emit.bind(target)
		)
	_focus_first()


func _pick_target(target: Combatant) -> void:
	Audio.play_sfx("menu_confirm")
	_finish(_action, target)


func _finish(action: BattleAction, target: Combatant) -> void:
	_action = null
	hide()
	aimed.emit(null)
	chosen.emit(action, target)


func _clear(title: String) -> void:
	_title.text = title
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()


func _add_entry(text: String, hint: String, on_pressed: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 38)
	button.pressed.connect(on_pressed)
	button.focus_entered.connect(_on_focused.bind(hint))
	button.mouse_entered.connect(_on_hovered.bind(button))
	_list.add_child(button)
	return button


func _focus_first() -> void:
	if _list.get_children().any(func(entry: Button) -> bool: return entry.has_focus()):
		return
	for entry: Button in _list.get_children():
		if not entry.disabled:
			entry.grab_focus()
			return


func _on_hovered(button: Button) -> void:
	if not button.disabled:
		button.grab_focus()


func _on_focused(hint: String) -> void:
	_hint.text = hint
	Audio.play_sfx("menu_move", -8.0)
