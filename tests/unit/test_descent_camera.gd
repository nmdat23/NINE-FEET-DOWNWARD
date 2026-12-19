extends TestCase


const CAMERA_SCENE: PackedScene = preload("res://scenes/camera/descent_camera.tscn")


func _spawn(target_y: float, target_vy: float) -> Array:
	var body: CharacterBody2D = CharacterBody2D.new()
	body.global_position = Vector2(112, target_y)
	body.velocity = Vector2(0, target_vy)
	add_child(body)
	var camera: DescentCamera = CAMERA_SCENE.instantiate() as DescentCamera
	camera.target = body
	add_child(camera)
	return [camera, body]


## physics_frame fires before nodes run _physics_process: wait one more tick.
func _two_ticks() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame


func test_starts_at_target_plus_offset() -> void:
	var spawned: Array = _spawn(500.0, 0.0)
	var camera: DescentCamera = spawned[0]
	check_eq(camera.global_position, Vector2(camera.fixed_x, 500.0 + camera.look_down_offset))


func test_fall_speed_does_not_change_the_offset() -> void:
	# Like Downwell: no look-ahead from fall speed (Lead, 08-12-2026).
	var spawned: Array = _spawn(500.0, 480.0)
	var camera: DescentCamera = spawned[0]
	check_eq(camera.global_position.y, 500.0 + camera.look_down_offset, "same offset at max fall speed")


func test_follows_the_target_down() -> void:
	var spawned: Array = _spawn(500.0, 0.0)
	var camera: DescentCamera = spawned[0]
	var body: CharacterBody2D = spawned[1]
	body.global_position.y = 620.0
	await _two_ticks()
	check_eq(camera.global_position.y, 620.0 + camera.look_down_offset)


func test_follows_the_target_up_on_a_jump() -> void:
	var spawned: Array = _spawn(500.0, 0.0)
	var camera: DescentCamera = spawned[0]
	var body: CharacterBody2D = spawned[1]
	body.global_position.y = 440.0
	body.velocity.y = -330.0
	await _two_ticks()
	check_eq(camera.global_position.y, 440.0 + camera.look_down_offset, "the camera goes up with the cat")


func test_a_shot_does_not_jerk_the_view_up() -> void:
	# A shot turns 480 px/s into -40 px/s: the target barely moves, so the centre barely moves.
	var spawned: Array = _spawn(500.0, 480.0)
	var camera: DescentCamera = spawned[0]
	var body: CharacterBody2D = spawned[1]
	var before: float = camera.global_position.y
	body.velocity.y = -40.0
	await _two_ticks()
	check_eq(camera.global_position.y, before, "velocity alone never moves the camera")


func _exit_tree() -> void:
	DescentCamera.shake_enabled = true


func test_shake_moves_offset_within_the_limit_then_settles() -> void:
	var camera: DescentCamera = CAMERA_SCENE.instantiate() as DescentCamera
	add_child(camera)
	var position_before: Vector2 = camera.global_position
	camera.shake(1.0)
	var moved: bool = false
	for i: int in 5:
		await get_tree().process_frame
		moved = moved or camera.offset != Vector2.ZERO
		check(absf(camera.offset.x) <= camera.max_shake_offset and absf(camera.offset.y) <= camera.max_shake_offset,
				"offset %s stays within max_shake_offset" % camera.offset)
	check(moved, "a full shake moves the offset")
	check_eq(camera.global_position, position_before, "shaking never moves the camera itself")
	await get_tree().create_timer(1.0 / camera.shake_decay + 0.1).timeout
	await get_tree().process_frame
	check_eq(camera.offset, Vector2.ZERO, "the shake dies out")
	check_eq(camera.trauma(), 0.0, "no trauma left")


func test_a_weaker_shake_does_not_cut_a_stronger_one() -> void:
	var camera: DescentCamera = CAMERA_SCENE.instantiate() as DescentCamera
	add_child(camera)
	camera.shake(1.0)
	camera.shake(0.35)
	check_eq(camera.trauma(), 1.0, "keeps the stronger shake")


func test_shake_does_nothing_when_disabled() -> void:
	var camera: DescentCamera = CAMERA_SCENE.instantiate() as DescentCamera
	add_child(camera)
	DescentCamera.shake_enabled = false
	camera.shake(1.0)
	await get_tree().process_frame
	check_eq(camera.trauma(), 0.0, "no trauma while disabled")
	check_eq(camera.offset, Vector2.ZERO, "no offset while disabled")


func test_toggle_action_turns_shake_off_and_stops_a_running_shake() -> void:
	var camera: DescentCamera = CAMERA_SCENE.instantiate() as DescentCamera
	add_child(camera)
	camera.shake(1.0)
	var event: InputEventAction = InputEventAction.new()
	event.action = DescentCamera.TOGGLE_SHAKE_ACTION
	event.pressed = true
	get_viewport().push_input(event)
	check(not DescentCamera.shake_enabled, "F4 turns shake off")
	check_eq(camera.trauma(), 0.0, "turning it off stops the running shake")
	check_eq(camera.offset, Vector2.ZERO, "and clears the offset")
	get_viewport().push_input(event)
	check(DescentCamera.shake_enabled, "F4 again turns it back on")


func test_toggle_screen_shake_is_f4() -> void:
	check(InputMap.has_action(DescentCamera.TOGGLE_SHAKE_ACTION), "project.godot has toggle_screen_shake (GDD 8.6)")
	if not InputMap.has_action(DescentCamera.TOGGLE_SHAKE_ACTION):
		return
	var keys: Array[Key] = []
	for event: InputEvent in InputMap.action_get_events(DescentCamera.TOGGLE_SHAKE_ACTION):
		if event is InputEventKey:
			keys.append((event as InputEventKey).physical_keycode)
	check(keys.has(KEY_F4), "toggle_screen_shake is bound to F4")


func test_turning_shake_off_stops_a_running_shake() -> void:
	var camera: DescentCamera = CAMERA_SCENE.instantiate() as DescentCamera
	add_child(camera)
	camera.shake(1.0)
	DescentCamera.shake_enabled = false
	await get_tree().process_frame
	await get_tree().process_frame
	check_eq(camera.trauma(), 0.0, "the running shake stops")
	check_eq(camera.offset, Vector2.ZERO, "and the view is back in place")
