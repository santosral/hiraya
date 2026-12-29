class_name BattleCast
extends Node3D
## The two duelists on the beach, and where they stand.

const AMIHAN_AT: Vector3 = Vector3(3.9, 0.0, 1.8)
const MAGELLAN_AT: Vector3 = Vector3(-2.7, 0.0, 2.0)
const MAGELLAN_SIZE: float = 1.15

var amihan: SpriteActor = SpriteActor.create("amihan")
var magellan: SpriteActor = SpriteActor.create("magellan", MAGELLAN_SIZE)


func _ready() -> void:
	add_child(amihan)
	add_child(magellan)
	amihan.position = AMIHAN_AT
	magellan.position = MAGELLAN_AT


func actor_for(id: StringName) -> SpriteActor:
	return amihan if id == &"amihan" else magellan


## The middle of a character's body, where hits land.
func body_of(id: StringName) -> Vector3:
	return actor_for(id).global_position + Vector3(0.0, 0.9 if id == &"amihan" else 1.1, 0.3)


## Just above a character's head, for names and HP bars.
func head_of(id: StringName) -> Vector3:
	return actor_for(id).global_position + Vector3(0.0, 1.9 if id == &"amihan" else 2.3, 0.0)


## The moonstone on Amihan's staff while she casts.
func staff_tip() -> Vector3:
	return amihan.global_position + Vector3(-0.6, 2.0, 0.2)
