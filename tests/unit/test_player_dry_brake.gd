extends TestCase
## D-16: with no ammo, an in-air press brakes a little instead of firing,
## and holding the button repeats it at most once per dry_brake_cooldown.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var weapon: WeaponMount
var ground: StaticBody2D
var shots: int = 0
var brakes: int = 0
var brake_vy: Array[float] = []


func _exit_tree() -> void:
	Input.action_release("jump")


func _spawn(with_ground: bool, empty: bool) -> void:
	add_container(Groups.PROJECTILES)
	if with_ground:
		ground = StaticBody2D.new()
		var shape: CollisionShape2D = CollisionShape2D.new()
		var rect: RectangleShape2D = RectangleShape2D.new()
		rect.size = Vector2(400, 16)
		shape.shape = rect
		ground.add_child(shape)
		ground.position = Vector2(0, 40)
		add_child(ground)
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	weapon = player.get_node("WeaponMount") as WeaponMount
	if empty:
		weapon.ammo = 0
	player.shot_fired.connect(_on_shot)
	player.dry_braked.connect(_on_dry_brake)


func _on_shot() -> void:
	shots += 1


func _on_dry_brake() -> void:
	brakes += 1
	brake_vy.append(player.velocity.y)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _wait_for_floor() -> void:
	for i: int in 60:
		await get_tree().physics_frame
		if player.is_on_floor():
			return
	check(false, "player never reached the floor")


func test_tuning_defaults() -> void:
	_spawn(false, true)
	check_eq(player.tuning.dry_brake, 240.0)
	check_eq(player.tuning.dry_brake_max_rise, 60.0)
	check_eq(player.tuning.dry_brake_cooldown, 0.35)


func test_brake_at_max_fall_speed_slows_a_little() -> void:
	_spawn(false, true)
	for i: int in 90:
		await get_tree().physics_frame
		if player.velocity.y >= player.tuning.max_fall_speed:
			break
	Input.action_press("jump")
	await _frames(3)
	check_eq(brakes, 1, "one brake")
	check_eq(shots, 0, "no bullet without ammo")
	# 480 + one tick of gravity (~16) - 240 = ~256: clearly slower, still falling.
	var vy: float = brake_vy[0] if brake_vy.size() > 0 else 0.0
	check(vy > 230.0 and vy < 280.0, "braked, vy = %f" % vy)


func test_brake_near_standstill_lifts_slightly() -> void:
	_spawn(false, true)
	await _frames(1)
	Input.action_press("jump")
	await _frames(3)
	check_eq(brakes, 1, "one brake")
	var vy: float = brake_vy[0] if brake_vy.size() > 0 else 0.0
	check(is_equal_approx(vy, -player.tuning.dry_brake_max_rise), "lifted to -20, vy = %f" % vy)


func test_holding_repeats_once_per_cooldown() -> void:
	_spawn(false, true)
	await _frames(1)
	Input.action_press("jump")
	# 50 ticks = 0.83 s held: brakes at about 0, 0.35 and 0.7 s.
	await _frames(50)
	check_eq(brakes, 3, "holding brakes three times in 0.83 s")


func test_new_press_inside_cooldown_does_not_brake() -> void:
	_spawn(false, true)
	await _frames(1)
	Input.action_press("jump")
	await _frames(3)
	Input.action_release("jump")
	await _frames(2)
	Input.action_press("jump")
	await _frames(5)
	check_eq(brakes, 1, "a second press within 0.35 s does nothing")


func test_button_held_from_jump_does_not_brake() -> void:
	_spawn(true, false)
	await _wait_for_floor()
	weapon.ammo = 0
	Input.action_press("jump")
	await _frames(20)
	check_eq(brakes, 0, "the jump press never brakes")


func test_with_ammo_it_fires_not_brakes() -> void:
	_spawn(false, false)
	await _frames(1)
	Input.action_press("jump")
	await _frames(3)
	check_eq(shots, 1, "fires while ammo is left")
	check_eq(brakes, 0, "no dry brake while ammo is left")


func test_first_press_after_the_last_bullet_brakes_at_once() -> void:
	_spawn(false, false)
	weapon.ammo = 1
	await _frames(1)
	Input.action_press("jump")
	await _frames(20)
	check_eq(shots, 1, "the last bullet fired")
	check_eq(brakes, 0, "the press that fired the last bullet does not also brake")
	Input.action_release("jump")
	await _frames(2)
	Input.action_press("jump")
	await _frames(3)
	check_eq(brakes, 1, "the next press brakes right away, no wait after the last bullet")


func test_landing_resets_the_cooldown() -> void:
	_spawn(true, true)
	Input.action_press("jump")
	await _wait_for_floor()
	check(brakes >= 1, "braked on the way down, so the cooldown was running (%d brakes)" % brakes)
	check_eq(player._dry_brake_cooldown_left, 0.0, "landing resets the cooldown")
