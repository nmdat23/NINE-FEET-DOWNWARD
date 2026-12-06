extends TestCase

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/patrol_enemy.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

## The enemy drops gems when it dies (FP-06), so every test needs a pickups container.
var _pickups: Node2D


func _spawn_enemy() -> PatrolEnemy:
	if _pickups == null:
		_pickups = add_container(Groups.PICKUPS)
	var enemy: PatrolEnemy = ENEMY_SCENE.instantiate() as PatrolEnemy
	enemy.position = Vector2(100, 100)
	add_child(enemy)
	return enemy


func test_one_bullet_kills() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	(enemy.get_node("Hurtbox") as Hurtbox).take_hit(1)
	check(enemy.is_queued_for_deletion(), "enemy should be removed after one hit")


func test_hurtbox_is_on_enemy_layer() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	check_eq((enemy.get_node("Hurtbox") as Hurtbox).collision_layer, 4)


func test_patrol_stays_in_range_and_turns() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	enemy.speed = 400.0
	enemy.patrol_distance = 10.0
	var lowest: float = 100.0
	var highest: float = 100.0
	for i: int in 30:
		await get_tree().physics_frame
		lowest = minf(lowest, enemy.position.x)
		highest = maxf(highest, enemy.position.x)
	check(lowest >= 90.0 - 0.01 and highest <= 110.0 + 0.01, "stays within patrol_distance")
	check(lowest < 95.0 and highest > 105.0, "walks to both sides")


func test_contact_damages_player_once() -> void:
	_spawn_enemy()
	# The player stands on ground, touching the lower part of the enemy (its
	# Hitbox) but not the top (where the StompBox sits).
	var ground: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(200, 16)
	shape.shape = rect
	ground.add_child(shape)
	ground.position = Vector2(100, 130)
	add_child(ground)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(100, 114)
	add_child(player)
	for i: int in 6:
		await get_tree().physics_frame
	check_eq(player.health.current, 2, "one hit, then invulnerable")


func test_stomp_from_above_kills_and_bounces() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	enemy.speed = 0.0
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(100, 60)
	add_child(player)
	var lowest_vy: float = 0.0
	for i: int in 60:
		await get_tree().physics_frame
		lowest_vy = minf(lowest_vy, player.velocity.y)
		if not is_instance_valid(enemy):
			break
	await get_tree().physics_frame
	lowest_vy = minf(lowest_vy, player.velocity.y)
	check(not is_instance_valid(enemy), "stomped enemy is removed")
	check_eq(player.health.current, 3, "a slow stomp does not hurt")
	# The button is not held, so the bounce (330) is cut to about half (D-14).
	check(lowest_vy < -100.0, "player bounced up, lowest vy = %f" % lowest_vy)


func test_stomp_kill_goes_through_health() -> void:
	# GemDropper (FP-11) listens to HealthComponent.died, so a stomp kill must
	# emit it too, not just free the enemy.
	var enemy: PatrolEnemy = _spawn_enemy()
	enemy.speed = 0.0
	var deaths: Array[int] = [0]
	(enemy.get_node("Health") as HealthComponent).died.connect(func() -> void: deaths[0] += 1)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(100, 60)
	add_child(player)
	for i: int in 60:
		await get_tree().physics_frame
		if not is_instance_valid(enemy):
			break
	check(not is_instance_valid(enemy), "stomped enemy is removed")
	check_eq(deaths[0], 1, "Health.died emitted once on stomp")


func test_shot_kill_drops_three_gems_into_pickups() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	(enemy.get_node("Hurtbox") as Hurtbox).take_hit(1)
	# GemDropper spawns deferred (TDD 5.1).
	await get_tree().process_frame
	check_eq(_pickups.get_child_count(), 3, "a shot enemy drops 3 gems under the pickups container (FP-06)")


func test_stomp_kill_drops_gems_too() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	(enemy.get_node("Health") as HealthComponent).kill()
	await get_tree().process_frame
	check_eq(_pickups.get_child_count(), 3, "a stomped enemy drops gems the same way (FP-06)")
