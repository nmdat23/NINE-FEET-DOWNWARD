extends TestCase
## FP-11: a dying enemy or breakable drops gems into the node in group `pickups` (TDD 4.1),
## never under itself, so they outlive it.

const ENEMY_POSITION: Vector2 = Vector2(30, 40)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


## A minimal dying thing: a Node2D with a HealthComponent and a GemDropper that drops `count` gems.
func _make_enemy(count: int) -> Array[Node]:
	var enemy: Node2D = Node2D.new()
	enemy.position = ENEMY_POSITION
	var health: HealthComponent = HealthComponent.new()
	health.max_health = 1
	health.invulnerable_time = 0.0
	enemy.add_child(health)
	var dropper: GemDropper = GemDropper.new()
	dropper.health = health
	dropper.count = count
	enemy.add_child(dropper)
	add_child(enemy)
	var nodes: Array[Node] = [enemy, health, dropper]
	return nodes


func _gems_in(container: Node) -> Array[Gem]:
	var gems: Array[Gem] = []
	for child: Node in container.get_children():
		if child is Gem:
			gems.append(child as Gem)
	return gems


func test_dying_enemy_drops_its_gems_into_the_pickups_container() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var nodes: Array[Node] = _make_enemy(3)
	(nodes[1] as HealthComponent).kill()
	await _frames(2)
	check_eq(_gems_in(container).size(), 3, "three gems under the pickups container")


func test_gems_appear_where_the_enemy_died() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var nodes: Array[Node] = _make_enemy(2)
	(nodes[1] as HealthComponent).kill()
	await _frames(2)
	for gem: Gem in _gems_in(container):
		check(gem.global_position.distance_to(ENEMY_POSITION) < 10.0, "gem starts at the enemy: %s" % gem.global_position)


func test_gems_are_tossed_upward() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var nodes: Array[Node] = _make_enemy(2)
	(nodes[1] as HealthComponent).kill()
	await _frames(2)
	for gem: Gem in _gems_in(container):
		check(gem.velocity.y < 0.0, "gem is still flying up after the first frames: %s" % gem.velocity)


func test_gems_are_not_children_of_the_enemy() -> void:
	add_container(Groups.PICKUPS)
	var nodes: Array[Node] = _make_enemy(2)
	var enemy: Node2D = nodes[0] as Node2D
	(nodes[1] as HealthComponent).kill()
	await _frames(2)
	var own_gems: int = 0
	for child: Node in enemy.get_children():
		if child is Gem:
			own_gems += 1
	check_eq(own_gems, 0, "no gem is added under the enemy")


func test_gems_survive_the_enemy_being_freed() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var nodes: Array[Node] = _make_enemy(2)
	var enemy: Node2D = nodes[0] as Node2D
	(nodes[1] as HealthComponent).kill()
	enemy.queue_free()
	await _frames(3)
	check(not is_instance_valid(enemy), "the enemy is gone")
	check_eq(_gems_in(container).size(), 2, "its gems are still there")


func test_death_by_damage_also_drops() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var nodes: Array[Node] = _make_enemy(1)
	(nodes[1] as HealthComponent).take_damage(1)
	await _frames(2)
	check_eq(_gems_in(container).size(), 1, "a bullet kill drops gems too")


func test_one_death_drops_once() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var nodes: Array[Node] = _make_enemy(2)
	var health: HealthComponent = nodes[1] as HealthComponent
	health.kill()
	health.kill()
	health.take_damage(1)
	await _frames(2)
	check_eq(_gems_in(container).size(), 2, "repeated kills do not drop again")


func test_zero_count_drops_nothing() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var nodes: Array[Node] = _make_enemy(0)
	(nodes[1] as HealthComponent).kill()
	await _frames(2)
	check_eq(_gems_in(container).size(), 0, "count 0 drops no gem")


func test_no_container_logs_an_error_and_drops_nothing() -> void:
	var nodes: Array[Node] = _make_enemy(2)
	expect_error("no node in group 'pickups'")
	(nodes[1] as HealthComponent).kill()
	await _frames(2)
	var gems: int = 0
	for node: Node in get_tree().root.find_children("*", "", true, false):
		if node is Gem:
			gems += 1
	check_eq(gems, 0, "no gem is spawned anywhere without a container (never current_scene)")


func test_missing_health_logs_an_error() -> void:
	expect_error("GemDropper: health is not set")
	var dropper: GemDropper = GemDropper.new()
	add_child(dropper)


func test_default_gem_scene_is_the_gem() -> void:
	var dropper: GemDropper = GemDropper.new()
	check_eq(dropper.gem_scene.resource_path, "res://scenes/pickups/gem.tscn", "drops gem.tscn by default")
	dropper.free()
