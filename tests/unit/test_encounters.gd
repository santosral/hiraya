extends GutTest
## When knights attack on the road.

const STEP: float = 0.05
const ROAD: float = 98.0


func test_the_same_seed_and_path_give_the_same_battles() -> void:
	assert_eq(_walk(4), _walk(4))
	assert_ne(_walk(4), _walk(5))


func test_one_walk_meets_three_or_four_groups_with_room_between_them() -> void:
	for battle_seed: int in 100:
		var met: Array = _walk(battle_seed)
		assert_between(met.size(), 3, 4)
		var last: float = 0.0
		for meeting: Array in met:
			assert_gte(meeting[0] - last, Encounters.NEAREST - 0.001)
			last = meeting[0]
			assert_between((meeting[1] as Array).size(), 1, 2)


func test_the_first_group_is_a_single_knight_and_both_kinds_appear() -> void:
	var kinds: Dictionary[StringName, bool] = {}
	for battle_seed: int in 30:
		var met: Array = _walk(battle_seed)
		assert_eq((met[0][1] as Array).size(), 1)
		for meeting: Array in met:
			for id: StringName in meeting[1]:
				kinds[id] = true
	assert_eq(kinds.size(), 2)


func test_a_battle_waits_while_it_is_not_allowed() -> void:
	var encounters: Encounters = Encounters.new(1)
	assert_false(encounters.walk(500.0, false))
	assert_true(encounters.walk(0.0, true))
	assert_false(encounters.walk(1.0, true), "the next one needs a new walk")


## Where each battle starts, and against whom.
func _walk(battle_seed: int) -> Array:
	var encounters: Encounters = Encounters.new(battle_seed)
	var met: Array = []
	for step: int in int(ROAD / STEP):
		if encounters.walk(STEP, true):
			var ids: Array = encounters.roster.map(
				func(one: CombatantData) -> StringName: return one.id
			)
			met.append([step * STEP, ids])
	return met
