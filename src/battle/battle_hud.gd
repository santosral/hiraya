class_name BattleHud
extends CanvasLayer
## The battle interface: turn order on top, commands and party status at the bottom.

signal chosen(action: BattleAction, target: Combatant)

const MARGIN: float = 44.0
## The height that the panels of a party take at the bottom.
const PANEL_ROOM: float = 256.0

var _state: BattleState
var _cast: BattleCast
var _camera: Camera3D
var _root: Control = Control.new()
var _turns: TurnBar = TurnBar.new()
var _menu: CommandMenu = CommandMenu.new()
var _party: HBoxContainer = HBoxContainer.new()
var _statuses: Array[PartyStatus] = []
var _marker: TargetMarker = TargetMarker.new()
var _marked: Combatant
var _banner: Label = UiTheme.label("", 40, UiTheme.GOLD, UiTheme.TITLE_FONT)
var _banner_tween: Tween
var _enemy_bars: Array[EnemyBar] = []


func _init(state: BattleState, cast: BattleCast, camera: Camera3D) -> void:
	_state = state
	_cast = cast
	_camera = camera


func _ready() -> void:
	layer = 5
	_root.theme = UiTheme.create()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	for enemy: Combatant in _state.living(false):
		var bar: EnemyBar = EnemyBar.new(enemy)
		_root.add_child(bar)
		_enemy_bars.append(bar)
	for hero: Combatant in _state.living(true):
		_statuses.append(PartyStatus.new(hero))
		_party.add_child(_statuses[-1])
	_root.add_child(_marker)
	_pin(_turns, Control.PRESET_CENTER_TOP, 22.0)
	_pin(_banner, Control.PRESET_CENTER_TOP, 190.0)
	_pin(_menu, Control.PRESET_BOTTOM_LEFT, MARGIN)
	_pin(_party, Control.PRESET_BOTTOM_RIGHT, MARGIN)
	_menu.chosen.connect(chosen.emit)
	_menu.aimed.connect(_mark)
	_banner.modulate.a = 0.0


func _process(_delta: float) -> void:
	for bar: EnemyBar in _enemy_bars:
		var head: Vector3 = _cast.head_of(bar.combatant.key)
		var at: Vector2 = _camera.unproject_position(head)
		bar.position = at - Vector2(bar.size.x / 2.0, bar.size.y)
	_marker.visible = _marked != null
	if _marked != null:
		# Above the name and the HP bar of an enemy.
		var gap: float = 10.0 if _marked.data.is_hero else 64.0
		var above: Vector2 = _camera.unproject_position(_cast.head_of(_marked.key))
		_marker.position = above - Vector2(0.0, gap)


func show_turns(turns: Array[Combatant]) -> void:
	_turns.show_turns(turns)


func ask(actor: Combatant) -> void:
	_menu.open(actor, _state)


## Points at a fighter, or at nobody.
func _mark(fighter: Combatant) -> void:
	_marked = fighter


func refresh() -> void:
	for status: PartyStatus in _statuses:
		status.refresh()
	for bar: EnemyBar in _enemy_bars:
		bar.refresh()


func announce(text: String) -> void:
	_banner.text = text
	if _banner_tween:
		_banner_tween.kill()
	_banner.modulate.a = 1.0
	_banner_tween = create_tween()
	_banner_tween.tween_interval(1.1)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.4)


## A number that pops out of whoever was hit.
func show_damage(at: Vector3, amount: int, on_hero: bool) -> void:
	_pop_number(at, amount, Color(1.0, 0.45, 0.4) if on_hero else Color.WHITE)


func show_healing(at: Vector3, amount: int) -> void:
	_pop_number(at, amount, Color(0.55, 1.0, 0.6))


func _pop_number(at: Vector3, amount: int, color: Color) -> void:
	var number: Label = UiTheme.label(str(amount), 72, color, UiTheme.BOLD_FONT)
	_root.add_child(number)
	number.position = _camera.unproject_position(at) - number.size / 2.0
	var top: float = number.position.y - 70.0
	var tween: Tween = number.create_tween()
	tween.tween_property(number, "position:y", top, 0.18).set_ease(Tween.EASE_OUT)
	tween.tween_property(number, "position:y", top + 26.0, 0.16).set_ease(Tween.EASE_IN)
	tween.tween_interval(0.5)
	tween.tween_property(number, "modulate:a", 0.0, 0.3)
	tween.tween_callback(number.queue_free)


func close() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_root, "modulate:a", 0.0, 0.5)


func _pin(control: Control, preset: Control.LayoutPreset, margin: float) -> void:
	_root.add_child(control)
	control.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, int(margin))
	if preset == Control.PRESET_CENTER_TOP:
		control.grow_horizontal = Control.GROW_DIRECTION_BOTH
	if preset == Control.PRESET_BOTTOM_RIGHT:
		control.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	if preset in [Control.PRESET_BOTTOM_LEFT, Control.PRESET_BOTTOM_RIGHT]:
		control.grow_vertical = Control.GROW_DIRECTION_BEGIN
