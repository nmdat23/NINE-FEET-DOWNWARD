extends TestCase
## VS-12 (GDD D-26): standing still on the ground next to a power-up room or shop, the one
## button asks the room to open its panel instead of jumping. In every other case it works as before.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var requests: int = 0


func _exit_tree() -> void:
	Input.action_release("jump")


func _spawn(with_ground: bool = true) -> void:
	add_container(Groups.PROJECTILES)
	if with_ground:
		var ground: StaticBody2D = StaticBody2D.new()
		var shape: CollisionShape2D = CollisionShape2D.new()
		var rect: RectangleShape2D = RectangleShape2D.new()
		rect.size = Vector2(400, 16)
		shape.shape = rect
		ground.add_child(shape)
		ground.position = Vector2(0, 40)
		add_child(ground)
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.interact_requested.connect(_on_interact_requested)


func _on_interact_requested() -> void:
	requests += 1


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _wait_for_floor() -> void:
	for i: int in 60:
		await get_tree().physics_frame
		if player.is_on_floor():
			return
	check(false, "player never reached the floor")


func test_default_still_speed() -> void:
	_spawn(false)
	check_eq(player.tuning.interact_max_speed, 10.0, "a cat slower than 10 px/s counts as standing still")


func test_press_next_to_a_room_asks_it_to_open_and_does_not_jump() -> void:
	_spawn()
	await _wait_for_floor()
	player.enter_interact_zone()
	Input.action_press("jump")
	await _frames(2)
	check_eq(requests, 1, "interact_requested once")
	check(player.velocity.y > -50.0, "the cat did not jump, vy = %f" % player.velocity.y)
	check(player.can_interact(), "still able to interact")


func test_press_away_from_a_room_jumps_as_usual() -> void:
	_spawn()
	await _wait_for_floor()
	Input.action_press("jump")
	await _frames(2)
	check_eq(requests, 0, "no request without a room")
	check(player.velocity.y < -200.0, "jumped, vy = %f" % player.velocity.y)


func test_a_running_cat_jumps_past_the_room() -> void:
	_spawn()
	await _wait_for_floor()
	player.enter_interact_zone()
	player.velocity.x = 150.0
	check(not player.can_interact(), "a running cat cannot interact")
	Input.action_press("jump")
	await _frames(2)
	check_eq(requests, 0, "no request while running")
	check(player.velocity.y < -200.0, "the cat jumped, vy = %f" % player.velocity.y)


func test_a_press_in_the_air_does_not_interact() -> void:
	_spawn(false)
	player.enter_interact_zone()
	await _frames(3)
	check(not player.can_interact(), "no interaction in the air")
	Input.action_press("jump")
	await _frames(2)
	check_eq(requests, 0, "the press only fires or brakes in the air")


func test_leaving_the_room_turns_the_jump_back_on() -> void:
	_spawn()
	await _wait_for_floor()
	player.enter_interact_zone()
	player.exit_interact_zone()
	Input.action_press("jump")
	await _frames(2)
	check_eq(requests, 0, "no request after leaving")
	check(player.velocity.y < -200.0, "jumped, vy = %f" % player.velocity.y)


func test_two_rooms_at_once_need_two_exits() -> void:
	_spawn()
	await _wait_for_floor()
	player.enter_interact_zone()
	player.enter_interact_zone()
	player.exit_interact_zone()
	check(player.can_interact(), "still next to one room")
	player.exit_interact_zone()
	check(not player.can_interact(), "next to none")
	player.exit_interact_zone()
	check(not player.can_interact(), "extra exits never go below zero")


func test_a_dead_cat_cannot_interact() -> void:
	_spawn()
	await _wait_for_floor()
	player.enter_interact_zone()
	player.die(&"health")
	check(not player.can_interact(), "no interaction after death")
