extends GutTest

var _calls: Array[String] = []
var _timeline: Timeline


func before_each() -> void:
	_calls.clear()
	_timeline = Timeline.new()


func test_cues_run_in_time_order_however_they_were_added() -> void:
	_timeline.add(2.0, _calls.append.bind("late"))
	_timeline.add(1.0, _calls.append.bind("early"))
	_timeline.add(1.0, _calls.append.bind("early too"))
	_timeline.advance(0.5)
	assert_eq(_calls, [] as Array[String])
	_timeline.advance(5.0)
	assert_eq(_calls, ["early", "early too", "late"] as Array[String])


func test_each_cue_runs_once_and_finish_is_announced_once() -> void:
	watch_signals(_timeline)
	_timeline.add(1.0, _calls.append.bind("only"))
	_timeline.advance(1.0)
	_timeline.advance(1.0)
	assert_eq(_calls.size(), 1)
	assert_signal_emit_count(_timeline, "finished", 1)
	assert_eq(_timeline.duration(), 1.0)
