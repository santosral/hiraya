class_name BattleField
extends Node3D
## Where the duel takes place: Tondo's burning beach, with Magellan's ship on the sand.

const SHIP_AT: Vector3 = Vector3(-15.5, -0.35, -5.0)


func _ready() -> void:
	var village: TondoStage = TondoStage.new(Weather.burning())
	add_child(village)
	village.ignite_all()
	var ship: Galleon = Galleon.new()
	ship.position = SHIP_AT
	add_child(ship)
	for wreck: Vector3 in [Vector3(-23, -1.7, -24), Vector3(-8.5, -1.9, -30)]:
		add_child(Galleon.wreck(wreck))
