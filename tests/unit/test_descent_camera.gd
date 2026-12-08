extends TestCase


func test_standing_uses_base_offset() -> void:
	check_eq(DescentCamera.vertical_offset(0.0, 40.0, 0.25), 40.0)


func test_rising_uses_base_offset() -> void:
	check_eq(DescentCamera.vertical_offset(-200.0, 40.0, 0.25), 40.0)


func test_terminal_fall_looks_further_down() -> void:
	check_eq(DescentCamera.vertical_offset(480.0, 40.0, 0.25), 160.0)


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


func test_never_moves_up_for_a_lower_target() -> void:
	# Screen top at 300 - 180 = 120, player 80 px below it: no pull.
	check_eq(DescentCamera.next_center_y(300.0, 250.0, 200.0, 300.0, 180.0, 32.0), 300.0)


func test_moves_down_with_the_target() -> void:
	check_eq(DescentCamera.next_center_y(300.0, 350.0, 250.0, 300.0, 180.0, 32.0), 350.0)


func test_moves_up_only_to_keep_top_margin() -> void:
	# Player at y 100 is above the screen top (120): the centre goes to 100 + 180 - 32 = 248.
	check_eq(DescentCamera.next_center_y(300.0, 140.0, 100.0, 300.0, 180.0, 32.0), 248.0)


func test_shot_recoil_does_not_pull_the_camera_up() -> void:
	# Fall at 200 px/s: centre 500 + 40 + 50 = 590, screen top 410, player 90 px below it.
	var spawned: Array = _spawn(500.0, 200.0)
	var camera: DescentCamera = spawned[0]
	var body: CharacterBody2D = spawned[1]
	var before: float = camera.global_position.y
	check_eq(before, 590.0, "starts at target + look-ahead")
	# A shot cancels the fall and lifts the cat a little.
	body.global_position.y = 490.0
	body.velocity.y = -40.0
	# physics_frame fires before nodes run _physics_process: wait one more tick.
	await get_tree().physics_frame
	await get_tree().physics_frame
	check_eq(camera.global_position.y, before, "the camera does not follow the cat up")


func test_rising_near_the_top_edge_pulls_the_camera_up() -> void:
	var spawned: Array = _spawn(500.0, 200.0)
	var camera: DescentCamera = spawned[0]
	var body: CharacterBody2D = spawned[1]
	var half_height: float = float(ProjectSettings.get_setting("display/window/size/viewport_height")) / 2.0
	# Screen top is at 410: y 420 is only 10 px below it.
	body.velocity.y = -300.0
	body.global_position.y = 420.0
	# physics_frame fires before nodes run _physics_process: wait one more tick.
	await get_tree().physics_frame
	await get_tree().physics_frame
	check_eq(camera.global_position.y, 420.0 + half_height - camera.top_margin,
			"keeps the cat top_margin below the top edge")
