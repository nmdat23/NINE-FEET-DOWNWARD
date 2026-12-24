extends TestCase

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/patrol_enemy.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const BASIC_WEAPON: WeaponData = preload("res://resources/weapons/basic_blaster.tres")
const BULLET_SCENE: PackedScene = preload("res://scenes/projectiles/player_bullet.tscn")
const FLASH_PATH: String = "res://scenes/fx/death_flash.tscn"
const SMOKE_PATH: String = "res://scenes/fx/death_smoke.tscn"
const SHELL_PATH: String = "res://scenes/fx/turtle_shell.tscn"
const SPARK_PATH: String = "res://scenes/fx/shell_spark.tscn"

## The enemy drops gems when it dies (FP-06), so every test needs a pickups container.
var _pickups: Node2D
var _kills: Array[Vector2] = []


func _exit_tree() -> void:
	if Events.enemy_killed.is_connected(_on_enemy_killed):
		Events.enemy_killed.disconnect(_on_enemy_killed)


func _on_enemy_killed(position: Vector2) -> void:
	_kills.append(position)


func _spawn_enemy() -> PatrolEnemy:
	if _pickups == null:
		_pickups = add_container(Groups.PICKUPS)
	var enemy: PatrolEnemy = ENEMY_SCENE.instantiate() as PatrolEnemy
	enemy.position = Vector2(100, 100)
	add_child(enemy)
	return enemy


func _effects_named(container: Node, scene_path: String) -> Array[Node]:
	var found: Array[Node] = []
	for child: Node in container.get_children():
		if child.scene_file_path == scene_path:
			found.append(child)
	return found


func test_a_kill_stays_for_a_short_flash_then_goes() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	(enemy.get_node("Health") as HealthComponent).kill()
	check(is_instance_valid(enemy) and not enemy.is_queued_for_deletion(),
			"the dying enemy stays for the flash (FP-05)")
	await get_tree().create_timer(enemy.death_flash_time + 0.05).timeout
	check(not is_instance_valid(enemy), "removed after death_flash_time")


func test_bullets_do_not_hurt_the_turtle() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	var hurtbox: Hurtbox = enemy.get_node("Hurtbox") as Hurtbox
	var health: HealthComponent = enemy.get_node("Health") as HealthComponent
	check(hurtbox.bullet_proof, "the turtle's hurtbox is bullet-proof (D-29)")
	for i: int in 5:
		hurtbox.take_hit(BASIC_WEAPON.damage)
	check_eq(health.current, health.max_health, "five shots take no health (D-29)")


func test_a_bullet_breaks_on_the_shell_with_a_spark() -> void:
	var effects: Node2D = add_container(Groups.EFFECTS)
	var enemy: PatrolEnemy = _spawn_enemy()
	var bullet: PlayerBullet = BULLET_SCENE.instantiate() as PlayerBullet
	bullet.pierce = 1
	bullet.position = Vector2(100, 60)
	add_child(bullet)
	bullet._on_hit(enemy.get_node("Hurtbox") as Hurtbox)
	check(bullet.is_queued_for_deletion(), "the bullet breaks, even a piercing one (D-29)")
	check_eq(_effects_named(effects, SPARK_PATH).size(), 1, "one spark where the bullet broke")
	var health: HealthComponent = enemy.get_node("Health") as HealthComponent
	check_eq(health.current, health.max_health, "the turtle takes no damage")


func test_a_dead_turtle_leaves_its_shell_a_flash_and_smoke() -> void:
	var effects: Node2D = add_container(Groups.EFFECTS)
	var enemy: PatrolEnemy = _spawn_enemy()
	var sprite: AnimatedSprite2D = enemy.get_node("Sprite") as AnimatedSprite2D
	sprite.flip_h = true
	(enemy.get_node("Health") as HealthComponent).kill()
	for path: String in [FLASH_PATH, SMOKE_PATH, SHELL_PATH]:
		var found: Array[Node] = _effects_named(effects, path)
		check_eq(found.size(), 1, "one %s" % path)
		if found.size() == 1:
			check_eq((found[0] as Node2D).global_position, enemy.global_position,
					"%s is where the turtle died" % path)
	var shells: Array[Node] = _effects_named(effects, SHELL_PATH)
	if shells.size() == 1:
		check((shells[0] as Sprite2D).flip_h, "the shell faces the way the turtle faced")
	check(not enemy.visible, "the shell takes the turtle's place")


func test_a_stomp_still_gives_the_gems_at_once() -> void:
	add_container(Groups.EFFECTS)
	var enemy: PatrolEnemy = _spawn_enemy()
	(enemy.get_node("Health") as HealthComponent).kill()
	await get_tree().process_frame
	check_eq(_pickups.get_child_count(), 3, "the gems drop at once; the shell gives nothing (D-34)")


func test_non_lethal_hit_flashes_and_pauses_then_recovers() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	enemy.speed = 400.0
	var normal: Color = enemy.modulate
	# Bullets cannot hurt the turtle (D-29), so the damage goes straight to Health.
	(enemy.get_node("Health") as HealthComponent).take_damage(BASIC_WEAPON.damage)
	check_eq(enemy.modulate, enemy.hit_flash_color, "flashes on a hit that does not kill (GDD 3.4)")
	var x: float = enemy.position.x
	await get_tree().physics_frame
	await get_tree().physics_frame
	check_eq(enemy.position.x, x, "pauses its walk while it flashes")
	await get_tree().create_timer(enemy.hit_flash_time + 0.05, true, true).timeout
	await get_tree().physics_frame
	check_eq(enemy.modulate, normal, "colour returns after hit_flash_time")
	check(not is_equal_approx(enemy.position.x, x), "walks again after the flash")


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


func test_contact_pushes_the_player_away_from_the_enemy() -> void:
	_spawn_enemy()
	# Same setup as test_contact_damages_player_once, with the player a little to the right.
	var ground: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(200, 16)
	shape.shape = rect
	ground.add_child(shape)
	ground.position = Vector2(100, 130)
	add_child(ground)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(108, 114)
	add_child(player)
	for i: int in 6:
		await get_tree().physics_frame
	check_eq(player.health.current, 2, "hit")
	check(player.position.x > 110.0, "pushed right, away from the enemy")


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


func test_stomp_kill_drops_gems_too() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	(enemy.get_node("Health") as HealthComponent).kill()
	await get_tree().process_frame
	check_eq(_pickups.get_child_count(), 3, "a stomped enemy drops gems the same way (FP-06)")


func test_death_emits_enemy_killed_once_with_its_position() -> void:
	Events.enemy_killed.connect(_on_enemy_killed)
	var enemy: PatrolEnemy = _spawn_enemy()
	var health: HealthComponent = enemy.get_node("Health") as HealthComponent
	health.kill()
	enemy.die()
	check_eq(_kills.size(), 1, "enemy_killed once")
	if _kills.size() == 1:
		check_eq(_kills[0], enemy.global_position, "enemy_killed carries the enemy's position")


func test_dying_enemy_flashes_and_stops() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	enemy.speed = 400.0
	(enemy.get_node("Health") as HealthComponent).kill()
	check_eq(enemy.modulate, enemy.death_flash_color, "flashes white")
	var x: float = enemy.position.x
	await get_tree().physics_frame
	await get_tree().physics_frame
	check_eq(enemy.position.x, x, "stops walking while it flashes")


func test_dying_enemy_turns_off_its_areas() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	(enemy.get_node("Health") as HealthComponent).kill()
	# set_deferred: the change lands at the end of the frame.
	await get_tree().process_frame
	for path: String in ["Hurtbox", "Hitbox", "StompBox"]:
		var area: Area2D = enemy.get_node(path) as Area2D
		check(not area.monitoring and not area.monitorable,
				"%s is off, so bullets pass through and it hurts no one" % path)


func test_sprite_plays_the_four_frame_walk() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	var sprite: AnimatedSprite2D = enemy.get_node_or_null("Sprite") as AnimatedSprite2D
	check(sprite != null, "patrol enemy has a Sprite (VS-31)")
	if sprite == null:
		return
	check_eq(sprite.sprite_frames.get_frame_count(&"walk"), 4, "walk has 4 frames")
	check(sprite.sprite_frames.get_animation_loop(&"walk"), "walk loops")
	check(sprite.is_playing() and sprite.animation == &"walk", "walk plays from the start")


func test_sprite_faces_the_way_it_walks() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	var sprite: AnimatedSprite2D = enemy.get_node_or_null("Sprite") as AnimatedSprite2D
	check(sprite != null, "patrol enemy has a Sprite (VS-31)")
	if sprite == null:
		return
	check(not sprite.flip_h, "drawn facing right, and it starts walking right")
	enemy.speed = 400.0
	enemy.patrol_distance = 10.0
	var last_x: float = enemy.position.x
	var turned_left: bool = false
	for i: int in 30:
		await get_tree().physics_frame
		if enemy.position.x < last_x:
			turned_left = true
			check(sprite.flip_h, "flipped while walking left")
			break
		last_x = enemy.position.x
	check(turned_left, "turned around within 30 ticks")


func test_flashes_show_on_a_white_sprite() -> void:
	# White on white does not show, so the white turtle flashes yellow.
	var enemy: PatrolEnemy = _spawn_enemy()
	check(enemy.hit_flash_color.b < 0.5, "hit flash is yellow, not white")
	check(enemy.death_flash_color.b < 0.5, "death flash is yellow, not white")


func test_zero_patrol_distance_stands_still_facing_one_way() -> void:
	# Level Designers set patrol_distance = 0 for an enemy that guards one spot.
	var enemy: PatrolEnemy = _spawn_enemy()
	enemy.patrol_distance = 0.0
	var sprite: AnimatedSprite2D = enemy.get_node_or_null("Sprite") as AnimatedSprite2D
	var x: float = enemy.position.x
	var flips: int = 0
	var was_flipped: bool = sprite != null and sprite.flip_h
	for i: int in 10:
		await get_tree().physics_frame
		if sprite != null and sprite.flip_h != was_flipped:
			flips += 1
			was_flipped = sprite.flip_h
	check_eq(enemy.position.x, x, "does not move")
	check_eq(flips, 0, "does not turn back and forth every tick")
	if sprite != null:
		check(not sprite.is_playing(), "does not walk on the spot")
