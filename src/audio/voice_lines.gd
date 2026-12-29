class_name VoiceLines
extends RefCounted
## The script of the game: who says what. Lines live in assets/voice/lines.json.

const LINES: JSON = preload("res://assets/voice/lines.json")


static func ids() -> Array[String]:
	var result: Array[String] = []
	result.assign(LINES.data.keys())
	return result


static func speaker(id: String) -> String:
	return LINES.data[id]["speaker"]


static func text(id: String) -> String:
	return LINES.data[id]["text"]


static func stream(id: String) -> AudioStream:
	return load("res://assets/voice/%s.ogg" % id)
