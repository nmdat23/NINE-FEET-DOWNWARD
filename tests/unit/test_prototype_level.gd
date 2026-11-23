extends TestCase

const LEVEL_SCENE: PackedScene = preload("res://scenes/levels/prototype_level.tscn")


func test_player_spawns_safely_on_entry_platform() -> void:
	var level: Node = LEVEL_SCENE.instantiate()
	add_child(level)
	var player: Player = level.get_node("Player") as Player
	for i: int in 30:
		await get_tree().physics_frame
	check(player.is_on_floor(), "player stands on the first platform")
	check(not player.is_dead, "spawn is safe")
	check_eq(player.health.current, 3)


func test_level_has_enemies() -> void:
	var level: Node = LEVEL_SCENE.instantiate()
	add_child(level)
	var count: int = 0
	# find_children() type filter does not know script classes, so test with `is`.
	for node: Node in level.find_children("*", "Node2D", true, false):
		if node is PatrolEnemy:
			count += 1
	check(count >= 8, "expected at least 8 enemies, got %d" % count)
