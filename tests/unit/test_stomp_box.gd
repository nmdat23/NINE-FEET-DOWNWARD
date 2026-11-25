extends TestCase
## Spec 3.5: a stomp never hurts, refills ammo and bounces like a jump.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var weapon: WeaponMount
var stomp_box: StompBox


func _setup(fall_speed: float) -> void:
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.health.invulnerable_time = 0.0
	weapon = player.get_node("WeaponMount") as WeaponMount
	weapon.ammo = 0
	var rules: StompRules = StompRules.new()
	rules.bounce_force = 330.0
	stomp_box = StompBox.new()
	stomp_box.rules = rules
	add_child(stomp_box)
	player.last_fall_speed = fall_speed
	player.velocity.y = fall_speed


func test_stomp_refills_and_bounces() -> void:
	_setup(300.0)
	stomp_box.apply_stomp(player)
	check_eq(weapon.ammo, 8, "ammo refilled")
	check_eq(player.velocity.y, -330.0, "bounced")
	check_eq(player.health.current, 3, "no damage")


func test_stomp_at_max_fall_speed_is_safe() -> void:
	_setup(480.0)
	stomp_box.apply_stomp(player)
	check(not player.is_dead, "a fast stomp does not kill")
	check_eq(player.health.current, 3, "a fast stomp costs no health")
	check_eq(player.velocity.y, -330.0, "still bounces")
	check_eq(weapon.ammo, 8, "still refills")


func test_dead_player_is_not_bounced() -> void:
	_setup(300.0)
	player.die(&"test")
	stomp_box.apply_stomp(player)
	check_eq(player.velocity.y, 0.0, "dead player does not bounce")
	check_eq(weapon.ammo, 0, "dead player does not refill")


func test_default_bounce_equals_jump() -> void:
	_setup(0.0)
	var rules: StompRules = load("res://resources/enemies/stomp_rules.tres") as StompRules
	check_eq(rules.bounce_force, player.tuning.jump_velocity)


func test_stomp_speed_remembers_touchdown() -> void:
	var ground: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(200, 16)
	shape.shape = rect
	ground.add_child(shape)
	ground.position = Vector2(0, 100)
	add_child(ground)
	var faller: Player = PLAYER_SCENE.instantiate() as Player
	add_child(faller)
	await faller.landed
	check(faller.stomp_speed() > 0.0, "touchdown speed is kept in the landing frame")
	for i: int in 3:
		await get_tree().physics_frame
	check_eq(faller.stomp_speed(), 0.0, "standing still is not a stomp")
