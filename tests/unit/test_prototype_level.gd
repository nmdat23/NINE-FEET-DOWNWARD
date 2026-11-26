extends TestCase
## D-15: the level is a 224 px wide well centred on screen.

const LEVEL_SCENE: PackedScene = preload("res://scenes/levels/prototype_level.tscn")
const WELL_WIDTH: float = 224.0
const WELL_INNER_LEFT: float = 16.0
const WELL_INNER_RIGHT: float = 208.0
## Half the width of a PatrolEnemy body.
const ENEMY_HALF_WIDTH: float = 8.0


func _spawn() -> Node:
	var level: Node = LEVEL_SCENE.instantiate()
	add_child(level)
	return level


func test_player_spawns_safely_on_entry_platform() -> void:
	var level: Node = _spawn()
	var player: Player = level.get_node("Player") as Player
	for i: int in 30:
		await get_tree().physics_frame
	check(player.is_on_floor(), "player stands on the first platform")
	check(not player.is_dead, "spawn is safe")
	check_eq(player.health.current, 3)


func test_level_has_enemies() -> void:
	var level: Node = _spawn()
	var count: int = 0
	# find_children() type filter does not know script classes, so test with `is`.
	for node: Node in level.find_children("*", "Node2D", true, false):
		if node is PatrolEnemy:
			count += 1
	check(count >= 8, "expected at least 8 enemies, got %d" % count)


func test_every_block_is_inside_the_well() -> void:
	var level: Node = _spawn()
	var count: int = 0
	for node: Node in level.find_children("*", "StaticBody2D", true, false):
		var block: Block = node as Block
		if block == null:
			continue
		count += 1
		var left: float = block.global_position.x - block.size.x / 2.0
		var right: float = block.global_position.x + block.size.x / 2.0
		check(left >= -0.01 and right <= WELL_WIDTH + 0.01,
				"%s spans x %d..%d" % [level.get_path_to(block), roundi(left), roundi(right)])
	check(count > 0, "level has blocks")


func test_enemies_patrol_inside_the_well() -> void:
	var level: Node = _spawn()
	for node: Node in level.find_children("*", "Node2D", true, false):
		var enemy: PatrolEnemy = node as PatrolEnemy
		if enemy == null:
			continue
		var reach: float = enemy.patrol_distance + ENEMY_HALF_WIDTH
		var x: float = enemy.global_position.x
		check(x - reach >= WELL_INNER_LEFT - 0.01 and x + reach <= WELL_INNER_RIGHT + 0.01,
				"%s walks x %d..%d" % [level.get_path_to(enemy), roundi(x - reach), roundi(x + reach)])


func test_camera_is_centred_on_the_well() -> void:
	var level: Node = _spawn()
	var camera: DescentCamera = level.get_node("DescentCamera") as DescentCamera
	check_eq(camera.fixed_x, 112.0)
	check_eq(camera.limit_left, -208)
	check_eq(camera.limit_right, 432)
	check_eq(camera.limit_bottom, 2240)


func test_level_has_spiked_enemies() -> void:
	var level: Node = _spawn()
	var spiked: int = 0
	for node: Node in level.find_children("*", "Node2D", true, false):
		if node is PatrolEnemy and node.has_node("SpikeTop"):
			spiked += 1
	check(spiked >= 3, "expected at least 3 spiked enemies, got %d" % spiked)
