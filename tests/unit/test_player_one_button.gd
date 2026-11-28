extends TestCase
## D-14: one button (`jump`) jumps on the floor and fires in the air, but
## only after a press that started in the air.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var ground: StaticBody2D
var shots: int = 0


func _exit_tree() -> void:
	Input.action_release("jump")


func _spawn(with_ground: bool) -> void:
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
	player.shot_fired.connect(_on_shot)


func _on_shot() -> void:
	shots += 1


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _wait_for_floor(max_frames: int = 60) -> void:
	for i: int in max_frames:
		await get_tree().physics_frame
		if player.is_on_floor():
			return
	check(false, "player never reached the floor")


func test_space_and_shift_trigger_jump_and_fire_is_gone() -> void:
	for key: int in [KEY_SPACE, KEY_SHIFT]:
		var event: InputEventKey = InputEventKey.new()
		# Only the physical keycode is set: both keys are bound by position.
		event.physical_keycode = key as Key
		event.pressed = true
		check(InputMap.event_is_action(event, "jump"), "%s triggers jump" % OS.get_keycode_string(key as Key))
	var j_key: InputEventKey = InputEventKey.new()
	j_key.keycode = KEY_J
	j_key.physical_keycode = KEY_J
	j_key.pressed = true
	check(not InputMap.event_is_action(j_key, "jump"), "J no longer triggers jump")
	check(not InputMap.has_action("fire"), "fire action removed")


func test_press_on_floor_jumps_without_firing() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("jump")
	await _frames(2)
	check(player.velocity.y < -200.0, "jumped, vy = %f" % player.velocity.y)
	check_eq(shots, 0, "the jump press does not fire")


func test_tap_released_within_one_frame_still_jumps() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("jump")
	Input.action_release("jump")
	await _frames(3)
	# Released at once, so the jump is cut: about -157 rather than -330.
	check(player.velocity.y < -100.0, "a tap shorter than one tick still jumps, vy = %f" % player.velocity.y)


func test_tap_released_within_one_frame_in_air_still_fires() -> void:
	_spawn(false)
	await _frames(1)
	Input.action_press("jump")
	Input.action_release("jump")
	await _frames(3)
	check_eq(shots, 1, "an air tap shorter than one tick fires exactly once")


func test_holding_after_jump_never_fires() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("jump")
	await _frames(30)
	check_eq(shots, 0, "holding the jump press does not fire")


func test_new_press_in_air_fires() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	await _frames(1)
	Input.action_press("jump")
	await _frames(2)
	check_eq(shots, 1, "a second press in the air fires")


func test_holding_in_air_keeps_firing() -> void:
	_spawn(false)
	await _frames(1)
	Input.action_press("jump")
	await _frames(30)
	check(shots >= 3, "expected at least 3 shots in 0.5 s at 8 shots/s, got %d" % shots)


func test_held_button_does_not_fire_after_leaving_ground() -> void:
	_spawn(true)
	# Pressed in the air, held through the landing.
	Input.action_press("jump")
	await _wait_for_floor(240)
	var before: int = shots
	ground.queue_free()
	await _frames(20)
	check(not player.is_on_floor(), "player falls once the ground is gone")
	check_eq(shots, before, "a press held through a landing does not fire again")
