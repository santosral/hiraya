class_name TargetMarker
extends Polygon2D
## A small arrow that bobs above a fighter: whose turn it is, or who will be hit.

const SHAPE: PackedVector2Array = [Vector2(-17, -26), Vector2(17, -26), Vector2(0, 0)]
const BOB: float = 6.0

var _time: float = 0.0


func _ready() -> void:
	polygon = SHAPE
	color = UiTheme.GOLD
	var edge: Line2D = Line2D.new()
	edge.points = SHAPE
	edge.closed = true
	edge.width = 4.0
	edge.default_color = Color(0.03, 0.02, 0.08, 0.9)
	add_child(edge)


func _process(delta: float) -> void:
	_time += delta
	offset.y = BOB * sin(_time * 5.0) - BOB
	(get_child(0) as Line2D).position.y = offset.y
