extends GutTest
## Proves that simulated input reaches a scene under the pinned toolchain.


class InputProbe:
	extends Node
	var accepted: int = 0

	func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed("ui_accept"):
			accepted += 1


func test_simulated_action_reaches_scene() -> void:
	var probe: InputProbe = InputProbe.new()
	add_child_autofree(probe)
	var sender: GutInputSender = GutInputSender.new(Input)
	sender.action_down("ui_accept").wait_frames(2).action_up("ui_accept")
	await sender.idle
	sender.release_all()
	sender.clear()
	assert_eq(probe.accepted, 1)
