class_name PartyStatus
extends PanelContainer
## The hero's HP and MP.

const LOW_HP: float = 0.3

var _hero: Combatant
var _hp: ProgressBar = UiTheme.bar(Color(0.3, 0.75, 0.42), Vector2(330, 22))
var _mp: ProgressBar = UiTheme.bar(Color(0.28, 0.55, 0.92), Vector2(330, 14))
var _hp_text: Label = UiTheme.label("", 34, Color.WHITE, UiTheme.BOLD_FONT)
var _mp_text: Label = UiTheme.label("", 28)


func _init(hero: Combatant) -> void:
	_hero = hero


func _ready() -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var face: TextureRect = TextureRect.new()
	face.texture = SpriteActor.portrait(_hero.data.id)
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.custom_minimum_size = Vector2(144, 144)
	row.add_child(face)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	column.add_child(UiTheme.label(_hero.data.display_name, 32, UiTheme.GOLD, UiTheme.TITLE_FONT))
	for part: Control in [_hp_text, _hp, _mp_text, _mp]:
		column.add_child(part)
	row.add_child(column)
	add_child(row)
	_hp.max_value = _hero.data.max_hp
	_hp.value = _hero.hp
	_mp.max_value = _hero.data.max_mp
	_mp.value = _hero.mp
	refresh()


func refresh() -> void:
	_hp_text.text = "HP  %d / %d" % [_hero.hp, _hero.data.max_hp]
	_mp_text.text = "MP  %d / %d" % [_hero.mp, _hero.data.max_mp]
	var is_low: bool = _hero.hp <= _hero.data.max_hp * LOW_HP
	_hp_text.add_theme_color_override("font_color", UiTheme.ENEMY if is_low else Color.WHITE)
	modulate = Color.WHITE if _hero.is_alive() else Color(0.55, 0.5, 0.55)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(_hp, "value", _hero.hp, 0.35)
	tween.tween_property(_mp, "value", _hero.mp, 0.35)
