extends TestCase
## D-13: touching down at any speed is safe and refills ammo.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")


func test_landing_at_max_fall_speed_is_safe_and_refills() -> void:
	var ground: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(200, 16)
	shape.shape = rect
	ground.add_child(shape)
	ground.position = Vector2(0, 100)
	add_child(ground)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(0, -400)
	add_child(player)
	var weapon: WeaponMount = player.get_node("WeaponMount") as WeaponMount
	weapon.ammo = 0
	var speed: float = await player.landed
	await get_tree().physics_frame
	check(speed >= player.tuning.max_fall_speed - 0.01, "landed at max fall speed, got %f" % speed)
	check(not player.is_dead, "a fast landing does not kill")
	check_eq(player.health.current, 3, "a fast landing costs no health")
	check_eq(weapon.ammo, 8, "landing refills ammo")


func test_player_has_no_landing_rule_nodes() -> void:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	check(not player.has_node("LandingCheck"), "LandingCheck removed")
	check(not player.has_node("DangerIndicator"), "DangerIndicator removed")


func test_stomp_speed_is_not_a_landing_speed_once_rising() -> void:
	var ground: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(200, 16)
	shape.shape = rect
	ground.add_child(shape)
	ground.position = Vector2(0, 100)
	add_child(ground)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(0, -100)
	add_child(player)
	await player.landed
	player.bounce(330.0)
	await get_tree().physics_frame
	check(player.velocity.y < 0.0, "player is rising, vy = %f" % player.velocity.y)
	check(player.stomp_speed() < 0.0, "a rising player is never stomping, got %f" % player.stomp_speed())
