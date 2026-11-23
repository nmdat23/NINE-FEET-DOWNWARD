extends TestCase


func test_block_builds_shape_from_size() -> void:
	var block: Block = Block.new()
	block.size = Vector2(96, 16)
	add_child(block)
	var shape: CollisionShape2D = null
	var visual: Polygon2D = null
	for child: Node in block.get_children():
		if child is CollisionShape2D:
			shape = child as CollisionShape2D
		elif child is Polygon2D:
			visual = child as Polygon2D
	check(shape != null and visual != null, "creates a collision shape and a visual")
	check_eq((shape.shape as RectangleShape2D).size, Vector2(96, 16))
	check_eq(visual.polygon[2], Vector2(48, 8))
	check_eq(block.collision_layer, 1, "world layer")


func test_resizing_updates_shape() -> void:
	var block: Block = Block.new()
	add_child(block)
	block.size = Vector2(32, 32)
	for child: Node in block.get_children():
		if child is CollisionShape2D:
			check_eq(((child as CollisionShape2D).shape as RectangleShape2D).size, Vector2(32, 32))
