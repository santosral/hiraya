class_name BattleDriver
extends RefCounted
## Presses battle menu buttons for tests.


static func button(battle: Battle, text: String) -> Button:
	for node: Node in battle.find_children("*", "Button", true, false):
		var found: Button = node as Button
		if found.is_visible_in_tree() and found.text.begins_with(text):
			return found
	return null


static func press(battle: Battle, text: String) -> void:
	button(battle, text).pressed.emit()


## Ends the battle at the next chance. Godot leaks what a paused coroutine holds when its
## node is freed, so tests let every battle finish.
static func finish(battle: Battle, won: bool) -> void:
	# The menu of either hero, then its list of targets.
	for attempt: int in 2:
		if button(battle, "") != null:
			press(battle, "")
	for combatant: Combatant in battle.state.combatants:
		if combatant.data.is_hero != won:
			combatant.hp = 0
