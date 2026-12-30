class_name Visit
extends RefCounted
## What must outlast a room or a scene in Cainta: where the party stands, and whom they met.

var at: Vector3 = TownMap.ARRIVAL
var kaito_at: Vector3 = TownMap.ARRIVAL - RoadMap.APART
var is_new: bool = true
var has_met_leader: bool = false
