extends TestCase
## FP-32: the player's sprites follow its state (TDD 6.3).

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var sprite: AnimatedSprite2D
var flash: AnimatedSprite2D


func _exit_tree() -> void:
	for action: String in ["jump", "move_left", "move_right"]:
		Input.action_release(action)


func _spawn(with_ground: bool) -> void:
	add_container(Groups.PROJECTILES)
	if with_ground:
		var ground: StaticBody2D = StaticBody2D.new()
		var shape: CollisionShape2D = CollisionShape2D.new()
		var rect: RectangleShape2D = RectangleShape2D.new()
		rect.size = Vector2(400, 16)
		shape.shape = rect
		ground.add_child(shape)
		ground.position = Vector2(0, 60)
		add_child(ground)
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	sprite = player.get_node("Visual/Sprite") as AnimatedSprite2D
	flash = player.get_node("Visual/MuzzleFlash") as AnimatedSprite2D


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _wait_for_floor() -> void:
	for i: int in 60:
		await get_tree().physics_frame
		if player.is_on_floor():
			# One more tick: the signal fires before the player's own update.
			await get_tree().physics_frame
			return
	check(false, "player never reached the floor")


func test_animation_frame_counts_and_loops() -> void:
	_spawn(false)
	var expected: Dictionary[StringName, int] = {&"idle": 4, &"fall": 3, &"shoot": 4}
	for animation: StringName in expected:
		check_eq(sprite.sprite_frames.get_frame_count(animation), expected[animation], animation)
	check(sprite.sprite_frames.get_animation_loop(&"idle"), "idle loops")
	check(sprite.sprite_frames.get_animation_loop(&"fall"), "fall loops")
	check(not sprite.sprite_frames.get_animation_loop(&"shoot"), "shoot holds its last frame")
	check_eq(flash.sprite_frames.get_frame_count(&"flash"), 3)
	check(not flash.sprite_frames.get_animation_loop(&"flash"), "the flash plays once")


func test_feet_touch_the_bottom_of_the_hitbox() -> void:
	_spawn(false)
	var image: Image = sprite.sprite_frames.get_frame_texture(&"idle", 0).get_image()
	var feet_row: int = -1
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).get_luminance() > 0.5 and image.get_pixel(x, y).a > 0.5:
				feet_row = y
	var body: CollisionShape2D = player.get_node("CollisionShape2D") as CollisionShape2D
	var size: Vector2 = (body.shape as RectangleShape2D).size
	check_eq(size, Vector2(10, 14), "hitbox size")
	# The sprite is centred on the player, so row 24 is 8 px below the origin.
	check_eq(body.position.y + size.y / 2.0, 8.0, "the hitbox bottom is 8 px below the origin")
	check_eq(feet_row + 1 - image.get_height() / 2, 8, "feet stand on the floor")
	check(sprite.centered and sprite.position == Vector2.ZERO, "frame centre is the player origin")


func test_hitbox_is_not_taller_than_the_cat() -> void:
	_spawn(false)
	var body: CollisionShape2D = player.get_node("CollisionShape2D") as CollisionShape2D
	var image: Image = sprite.sprite_frames.get_frame_texture(&"idle", 0).get_image()
	var hitbox_top: float = body.position.y - (body.shape as RectangleShape2D).size.y / 2.0
	var cat_top: float = image.get_used_rect().position.y - image.get_height() / 2.0
	check(hitbox_top >= cat_top, "hitbox top %f, cat top %f" % [hitbox_top, cat_top])


func test_cat_is_shorter_than_a_tile() -> void:
	_spawn(false)
	for animation: StringName in [&"idle", &"fall", &"shoot"]:
		for frame: int in sprite.sprite_frames.get_frame_count(animation):
			var image: Image = sprite.sprite_frames.get_frame_texture(animation, frame).get_image()
			var height: int = image.get_used_rect().size.y
			check(height > 0 and height < 16, "%s %d is %d px tall" % [animation, frame, height])


func test_falls_in_the_air_and_idles_on_the_floor() -> void:
	_spawn(true)
	await _frames(3)
	check_eq(sprite.animation, &"fall")
	await _wait_for_floor()
	check_eq(sprite.animation, &"idle")
	check(sprite.is_playing(), "idle is playing")


func test_turns_with_input_and_keeps_facing() -> void:
	_spawn(false)
	check(not sprite.flip_h, "starts facing right")
	Input.action_press("move_left")
	await _frames(2)
	check(sprite.flip_h, "faces left")
	Input.action_release("move_left")
	await _frames(2)
	check(sprite.flip_h, "still faces left without input")
	Input.action_press("move_right")
	await _frames(2)
	check(not sprite.flip_h, "faces right again")


func test_each_shot_restarts_shoot_and_flash() -> void:
	_spawn(false)
	check(not flash.visible, "no flash before a shot")
	player.get_node("Visual").play_shoot()
	check_eq(sprite.animation, &"shoot")
	check(flash.visible, "the flash shows")
	sprite.frame = 3
	flash.frame = 2
	player.get_node("Visual").play_shoot()
	check_eq(sprite.frame, 0, "shoot starts over")
	check_eq(flash.frame, 0, "the flash starts over")


func test_firing_shows_the_shoot_pose_until_landing() -> void:
	_spawn(true)
	await _frames(2)
	Input.action_press("jump")
	await _frames(3)
	Input.action_release("jump")
	check_eq(sprite.animation, &"shoot")
	await _wait_for_floor()
	check_eq(sprite.animation, &"idle")


func test_flash_hides_when_it_ends() -> void:
	_spawn(false)
	player.get_node("Visual").play_shoot()
	await get_tree().create_timer(0.3).timeout
	check(not flash.visible, "the flash is over")


func test_death_freezes_and_darkens_the_sprite() -> void:
	_spawn(false)
	player.get_node("Visual").play_shoot()
	player.die(&"test")
	check(not sprite.is_playing(), "the sprite stops")
	check(not flash.visible, "no flash on a dead player")
	check(sprite.modulate.get_luminance() < 0.6, "the sprite is darker")


func test_blinks_while_invulnerable() -> void:
	_spawn(false)
	var visual: Node2D = player.get_node("Visual") as Node2D
	player.take_damage(1)
	var seen: Dictionary[bool, bool] = {}
	for i: int in 30:
		await get_tree().process_frame
		OS.delay_msec(5)
		seen[visual.visible] = true
	check_eq(seen.size(), 2, "shown and hidden in turn")


func test_frenzy_turns_the_flash_orange_red_and_back() -> void:
	_spawn(false)
	var normal: Color = flash.modulate
	Events.frenzy_started.emit()
	var frenzy: Color = flash.modulate
	check(frenzy != normal, "the flash changes colour in Frenzy")
	check(frenzy.r > 0.9 and frenzy.g < 0.6 and frenzy.b < 0.5, "orange-red")
	Events.frenzy_ended.emit()
	check_eq(flash.modulate, normal, "back to yellow when Frenzy ends")
