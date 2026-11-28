extends TestCase
## D-14: letting go of the button cuts a jump or a bounce, never a recoil lift.
## Expected values assume jump_velocity 330, jump_cut 0.5, max_recoil_rise 40.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var shots: int = 0


func _exit_tree() -> void:
	Input.action_release("jump")


func _spawn(with_ground: bool) -> void:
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
	player.shot_fired.connect(_on_shot)


func _on_shot() -> void:
	shots += 1


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _wait_for_floor() -> void:
	for i: int in 60:
		await get_tree().physics_frame
		if player.is_on_floor():
			return
	check(false, "player never reached the floor")


func test_tuning_has_jump_cut() -> void:
	_spawn(false)
	check_eq(player.tuning.jump_cut, 0.5)


func test_releasing_cuts_a_jump() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("jump")
	# Input.action_press reports just_pressed one physics frame late: the jump
	# happens on the second tick, so release after that.
	await _frames(2)
	Input.action_release("jump")
	await _frames(1)
	var vy: float = player.velocity.y
	check(vy > -200.0 and vy < -100.0, "cut jump, vy = %f (about -157 expected)" % vy)


func test_holding_keeps_the_full_jump() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("jump")
	await _frames(2)
	check(player.velocity.y < -280.0, "full jump, vy = %f" % player.velocity.y)


func test_releasing_cuts_a_bounce() -> void:
	_spawn(false)
	await _frames(1)
	player.bounce(330.0)
	await _frames(1)
	var vy: float = player.velocity.y
	check(vy > -200.0 and vy < -100.0, "cut bounce, vy = %f" % vy)


func test_holding_keeps_a_bounce_and_does_not_fire() -> void:
	_spawn(false)
	await _frames(1)
	Input.action_press("jump")
	# The injected press registers one tick late and fires once, before the bounce.
	await _frames(2)
	var before: int = shots
	player.bounce(330.0)
	await _frames(2)
	check(player.velocity.y < -280.0, "full bounce, vy = %f" % player.velocity.y)
	check_eq(shots, before, "a bounce disarms firing until the next press")


func test_releasing_after_recoil_does_not_cut() -> void:
	_spawn(false)
	await _frames(1)
	# A bounce is cuttable; a recoil on top of it must clear that, so the
	# released button leaves the rise alone.
	player.bounce(330.0)
	player.apply_recoil(1000.0, 40.0)
	await _frames(1)
	var vy: float = player.velocity.y
	check(vy < -280.0, "recoil clears the cut, vy = %f (a cut would give about -165)" % vy)
