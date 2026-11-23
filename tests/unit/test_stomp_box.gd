extends TestCase

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var weapon: WeaponMount
var stomp_box: StompBox


func _setup(fall_speed: float, bounce_enabled: bool) -> void:
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.health.invulnerable_time = 0.0
	weapon = player.get_node("WeaponMount") as WeaponMount
	weapon.ammo = 0
	var rules: StompRules = StompRules.new()
	rules.bounce_enabled = bounce_enabled
	rules.bounce_force = 165.0
	stomp_box = StompBox.new()
	stomp_box.rules = rules
	add_child(stomp_box)
	player.last_fall_speed = fall_speed
	player.velocity.y = fall_speed


func test_slow_stomp_refills_and_bounces() -> void:
	_setup(300.0, true)
	stomp_box.apply_stomp(player)
	check_eq(weapon.ammo, 8, "ammo refilled")
	check_eq(player.velocity.y, -165.0, "bounced")
	check_eq(player.health.current, 3, "no damage below safe speed")


func test_no_bounce_when_toggle_off() -> void:
	_setup(300.0, false)
	stomp_box.apply_stomp(player)
	check_eq(weapon.ammo, 8, "ammo still refilled")
	check_eq(player.velocity.y, 300.0, "velocity untouched")


func test_fast_stomp_hurts_but_still_bounces() -> void:
	_setup(430.0, true)
	stomp_box.apply_stomp(player)
	check_eq(player.health.current, 2)
	check_eq(player.velocity.y, -165.0)


func test_lethal_stomp_kills_without_bounce() -> void:
	_setup(480.0, true)
	stomp_box.apply_stomp(player)
	check(player.is_dead, "stomp at terminal speed is a critical landing")
	check_eq(player.velocity.y, 0.0, "dead player does not bounce")
	check_eq(weapon.ammo, 0, "dead player does not refill")


func test_stomp_right_after_landing_is_not_counted_twice() -> void:
	_setup(430.0, true)
	player.resolve_impact(430.0)
	stomp_box.apply_stomp(player)
	check_eq(player.health.current, 2, "landing and stomp judged once")
	check_eq(player.velocity.y, -165.0, "stomp still bounces")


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
