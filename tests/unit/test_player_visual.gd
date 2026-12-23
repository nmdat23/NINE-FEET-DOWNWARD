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
	var expected: Dictionary[StringName, int] = {&"idle": 8, &"fall": 4, &"shoot": 4, &"run": 5, &"walk": 4, &"jump": 2,
			&"leap_up": 2, &"leap_down": 2, &"land": 2, &"tumble": 8}
	for animation: StringName in expected:
		check_eq(sprite.sprite_frames.get_frame_count(animation), expected[animation], animation)
	check(sprite.sprite_frames.get_animation_loop(&"idle"), "idle loops")
	check(sprite.sprite_frames.get_animation_loop(&"fall"), "fall loops")
	check(sprite.sprite_frames.get_animation_loop(&"run"), "run loops")
	check(sprite.sprite_frames.get_animation_loop(&"walk"), "walk loops")
	check(sprite.sprite_frames.get_animation_loop(&"jump"), "jump loops")
	check(sprite.sprite_frames.get_animation_loop(&"leap_up"), "leap_up loops")
	check(sprite.sprite_frames.get_animation_loop(&"leap_down"), "leap_down loops")
	check(not sprite.sprite_frames.get_animation_loop(&"tumble"), "tumble plays once")
	check(not sprite.sprite_frames.get_animation_loop(&"land"), "land plays once")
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
	for animation: StringName in [&"idle", &"fall", &"shoot", &"run", &"walk", &"jump", &"leap_up",
			&"leap_down", &"land"]:
		for frame: int in sprite.sprite_frames.get_frame_count(animation):
			var image: Image = sprite.sprite_frames.get_frame_texture(animation, frame).get_image()
			var height: int = image.get_used_rect().size.y
			check(height > 0 and height < 16, "%s %d is %d px tall" % [animation, frame, height])


func test_falls_in_the_air_and_idles_on_the_floor() -> void:
	_spawn(true)
	await _frames(3)
	check_eq(sprite.animation, &"fall")
	await _wait_for_floor()
	await _frames(20)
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


func test_firing_shows_the_shoot_pose_and_landing_ends_it() -> void:
	_spawn(true)
	await _frames(2)
	Input.action_press("jump")
	await _frames(3)
	Input.action_release("jump")
	check_eq(sprite.animation, &"shoot")
	await _wait_for_floor()
	check(sprite.animation != &"shoot", "landing ends the pose")
	await _frames(20)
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
		seen[sprite.visible] = true
		check(visual.visible, "only the cat blinks, not the burst or the dust")
	check_eq(seen.size(), 2, "shown and hidden in turn")
	await get_tree().create_timer(player.health.invulnerable_time).timeout
	await _frames(2)
	check(sprite.visible, "shown again once invulnerability ends")


func test_a_hit_tumbles_and_bursts() -> void:
	_spawn(false)
	var burst: AnimatedSprite2D = player.get_node("Visual/HitBurst") as AnimatedSprite2D
	check(not burst.visible, "no burst before a hit")
	check(burst.z_index < sprite.z_index, "the burst is drawn under the cat")
	player.take_damage(1)
	check_eq(sprite.animation, &"tumble")
	check_eq(sprite.frame, 0, "the tumble starts over")
	check(burst.visible, "the burst shows")
	await get_tree().process_frame
	check(sprite.visible, "the blink starts with the cat shown")
	check_eq(burst.frame, 0, "the burst starts with the flash")
	var hit_at: Vector2 = burst.global_position
	check_eq(hit_at, player.global_position, "the burst starts on the cat")
	await _frames(3)
	check_eq(sprite.animation, &"tumble", "falling does not cut the tumble short")
	player.position.x += 40.0
	check_eq(burst.global_position, hit_at, "the burst stays where the cat was hit")
	await get_tree().create_timer(0.6).timeout
	await _frames(1)
	check_eq(sprite.animation, &"fall", "falls again once the tumble has played")
	check(not burst.visible, "the burst is over")


func test_the_tumble_rolls_the_way_the_cat_is_knocked() -> void:
	_spawn(false)
	player.position = Vector2(100, 0)
	player.take_damage(1, Vector2(120, 0))
	check(sprite.flip_h, "knocked left: the drawing is mirrored")
	await _frames(2)
	check(sprite.flip_h, "input does not turn the cat during the tumble")


func test_a_hit_without_a_source_keeps_the_facing() -> void:
	_spawn(false)
	var visual: PlayerVisual = player.get_node("Visual") as PlayerVisual
	visual.face(-1.0)
	visual.play_hurt(0.0)
	check(sprite.flip_h, "still facing left")
	visual.play_hurt(1.0)
	check(not sprite.flip_h, "knocked right: the drawing as it is")
	visual.face(-1.0)
	check(not sprite.flip_h, "face() waits for the tumble to end")


func test_a_stomp_tumbles_without_a_burst() -> void:
	_spawn(false)
	player.bounce(330.0)
	check_eq(sprite.animation, &"tumble")
	check(not (player.get_node("Visual/HitBurst") as AnimatedSprite2D).visible, "a stomp is not a hit")
	await _frames(3)
	check_eq(sprite.animation, &"tumble", "rising does not cut the tumble short")


func test_landing_or_firing_ends_the_tumble() -> void:
	_spawn(false)
	player.set_physics_process(false)
	var visual: PlayerVisual = player.get_node("Visual") as PlayerVisual
	visual.play_hurt()
	visual.update_pose(true, 0.0, 0.0)
	check_eq(sprite.animation, &"idle", "landing")
	visual.play_hurt()
	visual.play_shoot()
	visual.update_pose(false, 0.0, 100.0)
	check_eq(sprite.animation, &"shoot", "firing")


func test_a_lethal_hit_shows_no_tumble_or_burst() -> void:
	_spawn(false)
	player.take_damage(player.health.current)
	check(sprite.animation != &"tumble", "no tumble")
	check(not (player.get_node("Visual/HitBurst") as AnimatedSprite2D).visible, "no burst")


func test_frenzy_turns_the_flash_orange_red_and_back() -> void:
	_spawn(false)
	var normal: Color = flash.modulate
	Events.frenzy_started.emit()
	var frenzy: Color = flash.modulate
	check(frenzy != normal, "the flash changes colour in Frenzy")
	check(frenzy.r > 0.9 and frenzy.g < 0.6 and frenzy.b < 0.5, "orange-red")
	Events.frenzy_ended.emit()
	check_eq(flash.modulate, normal, "back to yellow when Frenzy ends")


func test_walks_on_two_legs_before_running_on_four() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("move_right")
	await _frames(8)
	check_eq(sprite.animation, &"walk", "two legs first")
	await _frames(_walk_ticks() + 2)
	check_eq(sprite.animation, &"run", "then four legs")
	check_eq(sprite.speed_scale, 1.0, "full speed plays the run at its own pace")
	Input.action_release("move_right")
	await _frames(20)
	check_eq(sprite.animation, &"idle", "idles again once it stops")
	check_eq(sprite.speed_scale, 1.0, "idle plays at its own pace")
	Input.action_press("move_right")
	await _frames(8)
	check_eq(sprite.animation, &"walk", "every new start walks first")


func test_turning_around_does_not_flash_idle_or_walk() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("move_right")
	await _frames(_walk_ticks() + 10)
	Input.action_release("move_right")
	Input.action_press("move_left")
	for i: int in 20:
		await get_tree().physics_frame
		check_eq(sprite.animation, &"run", "tick %d of the turn" % i)


func test_lands_running_after_moving_in_the_air() -> void:
	_spawn(true)
	Input.action_press("move_right")
	await _frames(3)
	check_eq(sprite.animation, &"fall")
	(player.get_node("Visual") as PlayerVisual).walk_ticks = 5
	await _wait_for_floor()
	check_eq(sprite.animation, &"run", "keeps its momentum")


func _walk_ticks() -> int:
	return (player.get_node("Visual") as PlayerVisual).walk_ticks


func test_idles_when_a_wall_stops_it() -> void:
	_spawn(true)
	var wall: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(16, 200)
	shape.shape = rect
	wall.add_child(shape)
	wall.position = Vector2(40, 0)
	add_child(wall)
	await _wait_for_floor()
	Input.action_press("move_right")
	await _frames(40)
	check(player.is_on_wall(), "the cat pushes against the wall")
	check_eq(sprite.animation, &"idle")


func test_falls_instead_of_running_in_the_air() -> void:
	_spawn(false)
	Input.action_press("move_right")
	await _frames(15)
	check_eq(sprite.animation, &"fall")
	check_eq(sprite.speed_scale, 1.0)


func test_jump_pose_while_rising_and_fall_pose_while_falling() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("jump")
	await _frames(5)
	check(player.velocity.y < 0.0, "still rising")
	check_eq(sprite.animation, &"jump")
	Input.action_release("jump")
	for i: int in 60:
		await get_tree().physics_frame
		if player.velocity.y > 100.0:
			break
	check_eq(sprite.animation, &"fall")


func test_falls_again_once_the_shoot_pose_has_played() -> void:
	_spawn(false)
	var visual: PlayerVisual = player.get_node("Visual") as PlayerVisual
	visual.play_shoot()
	await _frames(2)
	check_eq(sprite.animation, &"shoot", "the pose plays first")
	for i: int in 60:
		await get_tree().physics_frame
		if sprite.animation != &"shoot":
			break
	check_eq(sprite.animation, &"fall")


func test_holding_fire_keeps_the_shoot_pose() -> void:
	_spawn(false)
	await _frames(2)
	Input.action_press("jump")
	await _frames(2)
	var weapon: WeaponMount = player.get_node("WeaponMount") as WeaponMount
	while not weapon.is_empty():
		check_eq(sprite.animation, &"shoot", "no fall pose between two shots")
		await get_tree().physics_frame


func test_jumping_out_of_a_run_leaps_on_four_legs() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("move_right")
	await _frames(_walk_ticks() + 10)
	check_eq(sprite.animation, &"run")
	Input.action_press("jump")
	await _frames(4)
	check_eq(sprite.animation, &"leap_up", "still on four legs while rising")
	var seen: Dictionary[StringName, bool] = {}
	for i: int in 90:
		await get_tree().physics_frame
		if player.is_on_floor():
			break
		seen[sprite.animation] = true
	check(seen.has(&"leap_down"), "comes down on four legs")
	check(not seen.has(&"fall") and not seen.has(&"jump"), "never stands up on a level jump")
	await _frames(2)
	check_eq(sprite.animation, &"run", "lands running")


func test_jumping_out_of_a_walk_stays_on_two_legs() -> void:
	_spawn(true)
	await _wait_for_floor()
	Input.action_press("move_right")
	await _frames(8)
	check_eq(sprite.animation, &"walk")
	Input.action_press("jump")
	for i: int in 30:
		await get_tree().physics_frame
		check(not String(sprite.animation).begins_with("leap"), "no leap on tick %d" % i)


func test_a_leap_ends_with_a_shot_or_a_long_fall() -> void:
	_spawn(false)
	player.set_physics_process(false)
	var visual: PlayerVisual = player.get_node("Visual") as PlayerVisual
	for i: int in visual.walk_ticks + 1:
		visual.update_pose(true, 1.0, 0.0)
	visual.update_pose(false, 1.0, -300.0)
	check_eq(sprite.animation, &"leap_up")
	visual.update_pose(false, 1.0, visual.leap_max_fall_speed + 1.0)
	check_eq(sprite.animation, &"fall", "a long fall is upright, ready to fire down")
	visual.update_pose(false, 1.0, -100.0)
	check_eq(sprite.animation, &"jump", "and it does not turn back into a leap")
	visual.update_pose(true, 1.0, 0.0)
	visual.update_pose(false, 1.0, -300.0)
	check_eq(sprite.animation, &"leap_up")
	visual.play_shoot()
	check_eq(sprite.animation, &"shoot")
	sprite.stop()
	visual.update_pose(false, 1.0, 50.0)
	check_eq(sprite.animation, &"fall", "upright after a shot")


func test_a_level_jump_stays_below_the_leap_limit() -> void:
	_spawn(false)
	var visual: PlayerVisual = player.get_node("Visual") as PlayerVisual
	check(visual.leap_max_fall_speed > player.tuning.jump_velocity, "lands on four legs at the same height")


func test_a_hard_landing_squashes_the_cat_and_kicks_up_dust() -> void:
	_spawn(false)
	player.set_physics_process(false)
	var visual: PlayerVisual = player.get_node("Visual") as PlayerVisual
	var dust: AnimatedSprite2D = player.get_node("Visual/LandDust") as AnimatedSprite2D
	check(not dust.visible, "no dust before a landing")
	visual.update_pose(false, 0.0, 400.0)
	visual.play_land(visual.land_hard_speed)
	visual.update_pose(true, 0.0, 0.0)
	check_eq(sprite.animation, &"land")
	check_eq(sprite.frame, 0, "starts squashed")
	check(dust.visible, "dust")
	var landed_at: Vector2 = dust.global_position
	player.position.x += 40.0
	check_eq(dust.global_position, landed_at, "the dust stays where the cat landed")
	await get_tree().create_timer(0.4).timeout
	visual.update_pose(true, 0.0, 0.0)
	check_eq(sprite.animation, &"idle", "idles once the landing has played")
	check(not dust.visible, "the dust is over")


func test_a_soft_landing_has_no_squash_and_no_dust() -> void:
	_spawn(false)
	player.set_physics_process(false)
	var visual: PlayerVisual = player.get_node("Visual") as PlayerVisual
	check(visual.land_hard_speed > player.tuning.jump_velocity, "a level jump lands softly")
	visual.play_land(visual.land_hard_speed - 1.0)
	visual.update_pose(true, 0.0, 0.0)
	check_eq(sprite.animation, &"land")
	check_eq(sprite.frame, 1, "skips the squash")
	check(not (player.get_node("Visual/LandDust") as AnimatedSprite2D).visible, "no dust")


func test_moving_or_jumping_cuts_the_landing_short() -> void:
	_spawn(false)
	player.set_physics_process(false)
	var visual: PlayerVisual = player.get_node("Visual") as PlayerVisual
	visual.play_land(visual.land_hard_speed)
	visual.update_pose(true, 1.0, 0.0)
	check_eq(sprite.animation, &"walk", "moving")
	visual.play_land(visual.land_hard_speed)
	visual.update_pose(false, 0.0, -300.0)
	check_eq(sprite.animation, &"jump", "jumping")


func test_landing_for_real_shows_the_landing() -> void:
	_spawn(true)
	await _wait_for_floor()
	check_eq(sprite.animation, &"land")
	await _frames(20)
	check_eq(sprite.animation, &"idle")
