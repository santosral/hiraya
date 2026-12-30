class_name Forge
extends RefCounted
## The smithy: an open shed from outside, and the hearth with its two bamboo bellows.


static func shed(parent: Node3D, at: Vector3) -> void:
	var root: Node3D = Node3D.new()
	root.position = at
	parent.add_child(root)
	var wood: StandardMaterial3D = Scenery.surface("timber")
	for x: float in [-1.8, 1.8]:
		for z: float in [-1.3, 1.3]:
			Scenery.column(root, 0.12, 2.5, Vector3(x, 1.25, z), wood, Vector3.ZERO)
	var walls: StandardMaterial3D = Scenery.surface("bamboo", Color(0.72, 0.62, 0.5))
	Scenery.block(root, Vector3(3.6, 2.2, 0.1), Vector3(0, 1.1, -1.3), walls)
	House.hip_roof(root, 2.8, 1.5, Vector3(0, 3.2, 0), Scenery.surface("nipa"))
	hearth(root, Vector3(-0.8, 0, -0.5))
	anvil(root, Vector3(0.7, 0, 0.4))


## Charcoal on a clay bed. A helper pushes air in with two upright bamboo pumps.
static func hearth(parent: Node3D, at: Vector3) -> void:
	var clay: StandardMaterial3D = Scenery.surface("sand", Color(0.5, 0.36, 0.3))
	var bamboo: StandardMaterial3D = Scenery.surface("bamboo")
	Scenery.block(parent, Vector3(1.1, 0.4, 0.9), at + Vector3(0, 0.2, 0), clay)
	for x: float in [-0.18, 0.18]:
		var pump: Vector3 = at + Vector3(x, 0.75, -0.62)
		Scenery.column(parent, 0.13, 1.5, pump, bamboo, Vector3.ZERO)
		Scenery.column(parent, 0.03, 0.6, pump + Vector3(0, 0.95 + x, 0), bamboo, Vector3.ZERO)
	var fire: Node3D = Effects.fire(0.3, true)
	fire.position = at + Vector3(0, 0.42, 0)
	parent.add_child(fire)


static func anvil(parent: Node3D, at: Vector3) -> void:
	var wood: StandardMaterial3D = Scenery.surface("timber")
	Scenery.column(parent, 0.3, 0.5, at + Vector3(0, 0.25, 0), wood, Vector3.ZERO)
	var iron: StandardMaterial3D = TownProps.metal(Color(0.3, 0.32, 0.38))
	Scenery.block(parent, Vector3(0.5, 0.2, 0.32), at + Vector3(0, 0.58, 0), iron)
	var hot: StandardMaterial3D = TownProps.plain(Color(1.0, 0.5, 0.2))
	hot.emission_enabled = true
	hot.emission = Color(1.0, 0.35, 0.1)
	hot.emission_energy_multiplier = 1.6
	Scenery.block(parent, Vector3(0.5, 0.04, 0.09), at + Vector3(0.12, 0.7, 0), hot)
