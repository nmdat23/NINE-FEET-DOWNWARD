extends TestCase
## FP-10: a gem falls, rests on the ground, flies to a close player and is picked up once (D-07).

const GEM_SCENE: PackedScene = preload("res://scenes/pickups/gem.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
## Layers from TDD 2.3: world = 1, player = 2, pickup = 7.
const LAYER_WORLD: int = 1
const LAYER_PLAYER: int = 2
const LAYER_PICKUP: int = 64

var collected: Array[int] = []


func _on_gem_collected(amount: int) -> void:
	collected.append(amount)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


## A flat ground whose top is at y = 100.
func _add_ground() -> StaticBody2D:
	var ground: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(600, 16)
	shape.shape = rect
	ground.add_child(shape)
	ground.position = Vector2(0, 108)
	add_child(ground)
	return ground


func _add_gem(at: Vector2) -> Gem:
	var gem: Gem = GEM_SCENE.instantiate() as Gem
	gem.position = at
	add_child(gem)
	return gem


## A player standing on the ground at x.
func _add_player(x: float) -> Player:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(x, 90)
	add_child(player)
	return player


func test_default_tuning_matches_documented_values() -> void:
	var tuning: GemTuning = load("res://resources/pickups/gem_tuning.tres") as GemTuning
	check_eq(tuning.amount, 1, "one gem per pickup (prototype_parameters 1.6)")
	check_eq(tuning.magnet_radius, 48.0, "magnet radius is 3 tiles (prototype_parameters 1.6)")
	check_eq(tuning.magnet_delay, 0.25, "a gem waits 0.25 s before it can be pulled (prototype_parameters 1.6)")
	check_eq(tuning.magnet_start_speed, 250.0, "the pull starts at 250 px/s (prototype_parameters 1.6)")
	check_eq(tuning.magnet_acceleration, 800.0, "the pull speeds up by 800 px/s² (prototype_parameters 1.6)")
	check_eq(tuning.magnet_speed, 600.0, "the pull tops out at 600 px/s (prototype_parameters 1.6)")
	check_eq(tuning.gravity, 250.0, "gems fall lightly (prototype_parameters 1.6)")
	check_eq(tuning.toss_spread, 100.0, "gems spread wide (prototype_parameters 1.6)")


func test_gem_layer_and_mask_follow_collision_table() -> void:
	var gem: Gem = GEM_SCENE.instantiate() as Gem
	check_eq(gem.collision_layer, LAYER_PICKUP, "gem is on layer pickup (TDD 5.3)")
	check_eq(gem.collision_mask, LAYER_PLAYER | LAYER_WORLD, "gem sees player and world (TDD 5.3)")
	gem.free()


func test_magnet_velocity_points_at_target() -> void:
	var velocity: Vector2 = Gem.magnet_velocity(Vector2(0, 0), Vector2(30, 40), 100.0)
	# normalized() carries float rounding, so compare approximately.
	check(velocity.is_equal_approx(Vector2(60, 80)), "heads straight to the target at the given speed, got %s" % velocity)
	check_eq(Gem.magnet_velocity(Vector2(5, 5), Vector2(5, 5), 100.0), Vector2.ZERO, "no direction when already there")


func test_magnet_speed_ramps_up_to_the_cap() -> void:
	check_eq(Gem.ramp_speed(250.0, 800.0, 600.0, 0.25), 450.0, "the pull speeds up")
	check_eq(Gem.ramp_speed(550.0, 800.0, 600.0, 0.25), 600.0, "the pull never passes the cap")


func test_toss_velocity_goes_up_and_sideways() -> void:
	var tuning: GemTuning = GemTuning.new()
	tuning.toss_speed = 140.0
	tuning.toss_spread = 50.0
	check_eq(Gem.toss_velocity(tuning, 0.0), Vector2(0, -140), "roll 0 goes straight up")
	check_eq(Gem.toss_velocity(tuning, 1.0), Vector2(50, -140), "roll 1 goes right")
	check_eq(Gem.toss_velocity(tuning, -1.0), Vector2(-50, -140), "roll -1 goes left")
	check_eq(Gem.toss_velocity(tuning, 5.0), Vector2(50, -140), "roll is clamped to the spread")


func test_fall_speed_is_capped() -> void:
	check_eq(Gem.fall_speed(0.0, 600.0, 360.0, 0.5), 300.0, "gravity adds speed")
	check_eq(Gem.fall_speed(350.0, 600.0, 360.0, 0.5), 360.0, "speed never passes the cap")


func test_gem_lands_on_ground_and_stays() -> void:
	_add_ground()
	var gem: Gem = _add_gem(Vector2(0, 40))
	gem.toss(0.0)
	await _frames(120)
	check(is_instance_valid(gem) and gem.is_inside_tree(), "gem is still there after 2 s (D-07)")
	check(gem.is_on_floor(), "gem rests on the ground instead of falling through")
	check(gem.global_position.y < 100.0, "gem is above the ground surface")
	check_eq(collected.size(), 0, "nobody picked it up")


func test_gem_does_not_move_when_player_is_far() -> void:
	_add_ground()
	var gem: Gem = _add_gem(Vector2(120, 94))
	_add_player(0.0)
	await _frames(60)
	var rest_x: float = gem.global_position.x
	await _frames(60)
	check_eq(gem.global_position.x, rest_x, "a gem outside the magnet radius stays put")


func test_gem_flies_to_player_in_range_and_is_collected() -> void:
	_add_ground()
	Events.gem_collected.connect(_on_gem_collected)
	_add_player(0.0)
	var gem: Gem = _add_gem(Vector2(40, 94))
	await _frames(90)
	check_eq(collected.size(), 1, "the gem flew to the player and was picked up once")
	check(not is_instance_valid(gem) or gem.is_queued_for_deletion(), "the gem is gone after pickup")
	Events.gem_collected.disconnect(_on_gem_collected)


func test_gem_waits_before_flying_to_a_player_already_in_range() -> void:
	# The player is in range from the first frame. The gem must still stay put for magnet_delay,
	# so the player sees it pop out, then fly in.
	_add_ground()
	Events.gem_collected.connect(_on_gem_collected)
	_add_player(0.0)
	var gem: Gem = _add_gem(Vector2(40, 94))
	var delay_frames: int = int(gem.tuning.magnet_delay * Engine.physics_ticks_per_second)
	await _frames(delay_frames - 2)
	check_eq(gem.global_position.x, 40.0, "the gem has not moved during the delay")
	check_eq(collected.size(), 0, "nothing is picked up during the delay")
	await _frames(90)
	check_eq(collected.size(), 1, "after the delay the gem flies in and is picked up")
	Events.gem_collected.disconnect(_on_gem_collected)


func test_the_pull_starts_slow_and_speeds_up() -> void:
	_add_ground()
	_add_player(0.0)
	var gem: Gem = _add_gem(Vector2(44, 94))
	var speeds: Array[float] = []
	for i: int in 60:
		await get_tree().physics_frame
		if not is_instance_valid(gem) or gem.is_queued_for_deletion():
			break
		if absf(gem.velocity.x) > 0.0:
			speeds.append(gem.velocity.length())
	check(speeds.size() >= 2, "the gem flew for at least two frames, got %d" % speeds.size())
	if speeds.size() >= 2:
		var first_step: float = gem.tuning.magnet_start_speed + gem.tuning.magnet_acceleration / Engine.physics_ticks_per_second
		check(speeds[0] <= first_step + 0.5, "the pull starts slow, got %f" % speeds[0])
		check(speeds[1] > speeds[0], "then speeds up, %f -> %f" % [speeds[0], speeds[1]])


func test_a_cat_falling_past_during_the_delay_is_still_chased() -> void:
	# A cat falling at full speed crosses the magnet area in less than magnet_delay, and passes
	# beside the gem without touching it. The gem must remember it, chase it and catch it.
	Events.gem_collected.connect(_on_gem_collected)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.velocity.y = 480.0
	var gem: Gem = _add_gem(Vector2(24, 40))
	gem.toss(0.0)
	await _frames(150)
	check_eq(collected.size(), 1, "the gem caught the falling cat")
	Events.gem_collected.disconnect(_on_gem_collected)


func test_a_flying_gem_keeps_its_speed_when_the_player_comes_back_in_range() -> void:
	# A cat falling faster than the gem's start speed leaves the magnet area and comes back in
	# while the gem chases it. That must not restart the flight at the slow start speed.
	_add_ground()
	var player: Player = _add_player(0.0)
	var gem: Gem = _add_gem(Vector2(44, 94))
	var waited: int = 0
	while gem.velocity.length() < gem.tuning.magnet_start_speed + 50.0 and waited < 60:
		await get_tree().physics_frame
		waited += 1
	var speed: float = gem.velocity.length()
	check(speed > gem.tuning.magnet_start_speed, "the gem has sped up, got %f" % speed)
	gem._on_magnet_body_entered(player)
	await get_tree().physics_frame
	if is_instance_valid(gem) and not gem.is_queued_for_deletion():
		check(gem.velocity.length() >= speed, "still at least %f after the player re-entered, got %f" % [speed, gem.velocity.length()])


func test_gem_collected_emits_amount_once() -> void:
	Events.gem_collected.connect(_on_gem_collected)
	var gem: Gem = _add_gem(Vector2.ZERO)
	var tuning: GemTuning = GemTuning.new()
	tuning.amount = 3
	gem.tuning = tuning
	gem.collect()
	gem.collect()
	check_eq(collected, [3] as Array[int], "gem_collected(amount) fires exactly once")
	Events.gem_collected.disconnect(_on_gem_collected)


func test_gem_touching_player_is_collected() -> void:
	_add_ground()
	Events.gem_collected.connect(_on_gem_collected)
	_add_player(0.0)
	_add_gem(Vector2(0, 92))
	await _frames(5)
	check_eq(collected.size(), 1, "touching the gem picks it up")
	Events.gem_collected.disconnect(_on_gem_collected)


func test_dead_player_does_not_collect() -> void:
	_add_ground()
	Events.gem_collected.connect(_on_gem_collected)
	var player: Player = _add_player(0.0)
	player.die(&"test")
	_add_gem(Vector2(0, 92))
	await _frames(30)
	check_eq(collected.size(), 0, "a dead player picks nothing up")
	Events.gem_collected.disconnect(_on_gem_collected)


func test_sprite_plays_the_four_frame_spin() -> void:
	var gem: Gem = _add_gem(Vector2.ZERO)
	var sprite: AnimatedSprite2D = gem.get_node_or_null("Sprite") as AnimatedSprite2D
	check(sprite != null, "gem has a Sprite (VS-31)")
	if sprite == null:
		return
	check_eq(sprite.sprite_frames.get_frame_count(&"spin"), 4, "spin has 4 frames")
	check(sprite.sprite_frames.get_animation_loop(&"spin"), "spin loops")
	check(sprite.is_playing() and sprite.animation == &"spin", "spin plays from the start")
	check(not gem.has_node("Placeholder"), "the grey-box polygon is gone")


func test_drawing_fits_the_body() -> void:
	# The gem is Downwell-sized (Lead, 15-12-2026): 6x6 plus the outline fills the 8x8 body
	# exactly when upright, and no spin frame reaches past it.
	var gem: Gem = _add_gem(Vector2.ZERO)
	var sprite: AnimatedSprite2D = gem.get_node_or_null("Sprite") as AnimatedSprite2D
	check(sprite != null, "gem has a Sprite (VS-31)")
	if sprite == null:
		return
	var shape_node: CollisionShape2D = gem.get_node("CollisionShape2D") as CollisionShape2D
	var size: Vector2 = (shape_node.shape as RectangleShape2D).size
	var body: Rect2i = Rect2i(Vector2i(shape_node.position - size / 2.0), Vector2i(size))
	check_eq(_drawn_rect(sprite, 0), body, "the upright frame fills the 8x8 body")
	for i: int in sprite.sprite_frames.get_frame_count(&"spin"):
		var drawn: Rect2i = _drawn_rect(sprite, i)
		check(body.encloses(drawn), "spin frame %d %s stays inside the body %s" % [i, drawn, body])


## The opaque pixels of one spin frame, in the gem's local pixels (sprite is centred).
func _drawn_rect(sprite: AnimatedSprite2D, frame: int) -> Rect2i:
	var texture: Texture2D = sprite.sprite_frames.get_frame_texture(&"spin", frame)
	var image: Image = texture.get_image()
	var used: Rect2i = image.get_used_rect()
	var half: Vector2i = Vector2i(image.get_size() / 2)
	return Rect2i(used.position - half + Vector2i(sprite.offset), used.size)


# --- Pickup sound ---

func _sound_players() -> Array[Node]:
	return get_tree().get_nodes_in_group(OneShotSfx.GROUP)


func _clear_sounds() -> void:
	for node: Node in _sound_players():
		node.free()


## A gem with no wait between sounds, so each pickup in a test is heard.
func _gem_with_interval(interval: float) -> Gem:
	var gem: Gem = _add_gem(Vector2(0, -500))
	gem.tuning = gem.tuning.duplicate() as GemTuning
	gem.tuning.collect_sound_interval = interval
	return gem


func test_the_real_tuning_has_a_pickup_sound() -> void:
	var tuning: GemTuning = load("res://resources/pickups/gem_tuning.tres") as GemTuning
	check(tuning.collect_sound != null, "gem_tuning.tres has a pickup sound")


func test_picking_up_a_gem_plays_the_sound_on_the_sfx_bus() -> void:
	RunState.reset()
	Gem.reset_sound_throttle()
	_clear_sounds()
	var gem: Gem = _gem_with_interval(0.0)
	gem.collect()
	await get_tree().process_frame
	var sounds: Array[Node] = _sound_players()
	check_eq(sounds.size(), 1, "one pickup sound")
	if sounds.size() == 1:
		check_eq((sounds[0] as AudioStreamPlayer).bus, &"SFX", "on the SFX bus, so the volume setting works")
	_clear_sounds()
	RunState.reset()


func test_a_longer_streak_makes_a_higher_sound() -> void:
	RunState.reset()
	Gem.reset_sound_throttle()
	_clear_sounds()
	_gem_with_interval(0.0).collect()
	_gem_with_interval(0.0).collect()
	_gem_with_interval(0.0).collect()
	await get_tree().process_frame
	var pitches: Array[float] = []
	for node: Node in _sound_players():
		pitches.append((node as AudioStreamPlayer).pitch_scale)
	check_eq(pitches.size(), 3, "three sounds")
	if pitches.size() == 3:
		check(is_equal_approx(pitches[0], 1.015), "gem 1 of the streak: 1.015, got %f" % pitches[0])
		check(is_equal_approx(pitches[1], 1.03), "gem 2: 1.03, got %f" % pitches[1])
		check(is_equal_approx(pitches[2], 1.045), "gem 3: 1.045, got %f" % pitches[2])
	_clear_sounds()
	RunState.reset()


func test_the_pitch_stops_rising_at_the_top_of_the_streak() -> void:
	RunState.reset()
	Gem.reset_sound_throttle()
	_clear_sounds()
	for i: int in 40:
		_gem_with_interval(0.0).collect()
	await get_tree().process_frame
	var highest: float = 0.0
	for node: Node in _sound_players():
		highest = maxf(highest, (node as AudioStreamPlayer).pitch_scale)
	check(is_equal_approx(highest, 1.45), "the highest pitch is 1.45, got %f" % highest)
	_clear_sounds()
	RunState.reset()


func test_gems_picked_up_at_once_make_one_sound() -> void:
	RunState.reset()
	Gem.reset_sound_throttle()
	_clear_sounds()
	for i: int in 30:
		_gem_with_interval(5.0).collect()
	await get_tree().process_frame
	check_eq(_sound_players().size(), 1, "30 gems in one frame: one sound")
	check_eq(RunState.gems, 30, "and every gem still counts")
	_clear_sounds()
	RunState.reset()


func test_a_gem_without_a_sound_is_silent_and_still_counts() -> void:
	RunState.reset()
	Gem.reset_sound_throttle()
	_clear_sounds()
	var gem: Gem = _gem_with_interval(0.0)
	gem.tuning.collect_sound = null
	gem.collect()
	await get_tree().process_frame
	check_eq(_sound_players().size(), 0, "no sound set: silent")
	check_eq(RunState.gems, 1, "the gem counted")
	RunState.reset()
func test_collecting_leaves_one_gem_get_effect_where_the_gem_was() -> void:
	var effects: Node2D = add_container(Groups.EFFECTS)
	var gem: Gem = GEM_SCENE.instantiate() as Gem
	gem.position = Vector2(40, 30)
	add_child(gem)
	gem.collect()
	gem.collect()
	var found: Array[Node] = []
	for child: Node in effects.get_children():
		if child.scene_file_path == "res://scenes/fx/gem_get.tscn":
			found.append(child)
	check_eq(found.size(), 1, "one gem_get effect, even if collect() runs twice")
	if found.size() == 1:
		check_eq((found[0] as Node2D).global_position, Vector2(40, 30), "the effect is where the gem was")
