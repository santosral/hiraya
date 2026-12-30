class_name BattleCast
extends Node3D
## The fighters of a battle and where they stand. Without a list, it is the duel on the beach.

const AMIHAN_AT: Vector3 = Vector3(3.9, 0.0, 1.8)
const MAGELLAN_AT: Vector3 = Vector3(-2.7, 0.0, 2.0)
const MAGELLAN_SIZE: float = 1.15
const DUELISTS: Array[CombatantData] = [
	preload("res://data/combatants/amihan.tres"),
	preload("res://data/combatants/magellan.tres"),
]
## The middle of a body, as a share of the height of the head.
const MIDDLE: float = 0.475

var amihan: SpriteActor
var magellan: SpriteActor

var _actors: Dictionary[StringName, SpriteActor] = {}
var _homes: Dictionary[StringName, Vector3] = {}
var _heights: Dictionary[StringName, float] = {}


func _init(fighters: Array[Combatant] = [], spots: Array[Vector3] = []) -> void:
	if fighters.is_empty():
		_place(&"amihan", DUELISTS[0], AMIHAN_AT)
		_place(&"magellan", DUELISTS[1], MAGELLAN_AT)
	for index: int in fighters.size():
		_place(fighters[index].key, fighters[index].data, spots[index])
	amihan = _actors.get(&"amihan")
	magellan = _actors.get(&"magellan")


func actor_for(key: StringName) -> SpriteActor:
	return _actors[key]


func home_of(key: StringName) -> Vector3:
	return _homes[key]


## The middle of a character's body, where hits land.
func body_of(key: StringName) -> Vector3:
	return actor_for(key).global_position + Vector3(0.0, _heights[key] * MIDDLE, 0.3)


## Just above a character's head, for names and HP bars.
func head_of(key: StringName) -> Vector3:
	return actor_for(key).global_position + Vector3(0.0, _heights[key], 0.0)


## The moonstone on Amihan's staff while she casts.
func staff_tip() -> Vector3:
	return amihan.global_position + Vector3(-0.6, 2.0, 0.2)


func _place(key: StringName, data: CombatantData, at: Vector3) -> void:
	var actor: SpriteActor = SpriteActor.create(data.id, data.size)
	actor.position = at
	add_child(actor)
	_actors[key] = actor
	_homes[key] = at
	_heights[key] = data.height
