class_name Timeline
extends RefCounted
## Calls things at set times. Driven by whoever owns it, so it stops when they do.

signal finished

var time: float = 0.0

var _cues: Array[Cue] = []
var _next: int = 0


class Cue:
	extends RefCounted
	var at: float
	var action: Callable

	func _init(cue_at: float, cue_action: Callable) -> void:
		at = cue_at
		action = cue_action


func add(at: float, action: Callable) -> void:
	var index: int = _cues.size()
	while index > 0 and _cues[index - 1].at > at:
		index -= 1
	_cues.insert(index, Cue.new(at, action))


func duration() -> float:
	return 0.0 if _cues.is_empty() else _cues[-1].at


func is_finished() -> bool:
	return _next >= _cues.size()


## Moves forward and calls every cue that is due, in order.
func advance(delta: float) -> void:
	if is_finished():
		return
	time += delta
	while _next < _cues.size() and _cues[_next].at <= time:
		_next += 1
		_cues[_next - 1].action.call()
	if is_finished():
		finished.emit()
