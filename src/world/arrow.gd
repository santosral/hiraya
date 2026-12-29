class_name Arrow
extends RefCounted
## An arrow that flies in an arc and stays where it lands for a moment.

const LENGTH: float = 0.62


static func shoot(parent: Node3D, from: Vector3, to: Vector3, time: float) -> Node3D:
	var arrow: Node3D = Node3D.new()
	arrow.position = from
	parent.add_child(arrow)
	Scenery.block(arrow, Vector3(LENGTH, 0.035, 0.035), Vector3.ZERO, Scenery.surface("timber"))
	Scenery.block(
		arrow, Vector3(0.12, 0.09, 0.03), Vector3(-LENGTH / 2.0, 0, 0), _paint(Color.WHITE)
	)
	Scenery.block(
		arrow,
		Vector3(0.1, 0.06, 0.06),
		Vector3(LENGTH / 2.0, 0, 0),
		_paint(Color(0.35, 0.38, 0.45))
	)
	var arc: float = from.distance_to(to) * 0.10
	var tween: Tween = arrow.create_tween()
	tween.tween_method(_fly.bind(arrow, from, to, arc), 0.0, 1.0, time)
	tween.tween_interval(0.6)
	tween.tween_callback(arrow.queue_free)
	return arrow


static func _paint(color: Color) -> StandardMaterial3D:
	var paint: StandardMaterial3D = StandardMaterial3D.new()
	paint.albedo_color = color
	return paint


static func _fly(t: float, arrow: Node3D, from: Vector3, to: Vector3, arc: float) -> void:
	arrow.position = from.lerp(to, t) + Vector3.UP * arc * 4.0 * t * (1.0 - t)
	var heading: Vector3 = to - from + Vector3.UP * arc * 4.0 * (1.0 - 2.0 * t)
	arrow.rotation.z = atan2(heading.y, heading.x)
