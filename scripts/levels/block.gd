@tool
class_name Block
extends StaticBody2D
## Grey-box level piece: a solid rectangle of `size`, centred on the node, on
## layer `world`. Its shape and visual are built in code (also in the editor)
## and not saved into the scene, so a level file only stores position and size.

const COLOR: Color = Color(0.78, 0.74, 0.66, 1.0)

@export var size: Vector2 = Vector2(64, 16):
	set(value):
		size = value
		_rebuild()

var _shape: CollisionShape2D
var _visual: Polygon2D


func _ready() -> void:
	_shape = CollisionShape2D.new()
	add_child(_shape)
	_visual = Polygon2D.new()
	_visual.color = COLOR
	add_child(_visual)
	_rebuild()


func _rebuild() -> void:
	if _shape == null:
		return
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = size
	_shape.shape = rect
	var half: Vector2 = size / 2.0
	_visual.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y), half, Vector2(-half.x, half.y),
	])
