extends GutTest

var _fast: Combatant
var _slow: Combatant
var _order: TurnOrder


func before_each() -> void:
	_fast = _fighter(20)
	_slow = _fighter(10)
	_order = TurnOrder.new([_slow, _fast])


func test_faster_fighter_acts_twice_as_often() -> void:
	var turns: Array[Combatant] = []
	for i: int in 9:
		turns.append(_order.advance())
	assert_eq(turns.count(_fast), 6)
	assert_eq(turns.count(_slow), 3)
	assert_eq(turns[0], _fast)


func test_preview_matches_the_real_order_and_changes_nothing() -> void:
	var expected: Array[Combatant] = _order.preview(8)
	assert_eq(_order.preview(8), expected)
	var actual: Array[Combatant] = []
	for i: int in 8:
		actual.append(_order.advance())
	assert_eq(actual, expected)


func test_the_fallen_get_no_turns() -> void:
	_fast.hp = 0
	assert_does_not_have(_order.preview(6), _fast)
	assert_eq(_order.advance(), _slow)


func test_nobody_left() -> void:
	_fast.hp = 0
	_slow.hp = 0
	assert_null(_order.advance())
	assert_eq(_order.preview(3).size(), 0)


func _fighter(speed: int) -> Combatant:
	var data: CombatantData = CombatantData.new()
	data.speed = speed
	return Combatant.new(data)
