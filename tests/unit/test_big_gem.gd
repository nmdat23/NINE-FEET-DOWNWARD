extends TestCase
## VS-16: the huge gem vein (GDD 3.5, D-28). A breakable with 30 health that drops 30 gems,
## enough to start Frenzy (D-09) when they are all collected in time.

const BIG_GEM_SCENE: PackedScene = preload("res://scenes/breakables/big_gem.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const BASIC_WEAPON: WeaponData = preload("res://resources/weapons/basic_blaster.tres")
## Layers from TDD 2.3.
const LAYER_BREAKABLE: int = 128

var pickups: Node2D


func _ready() -> void:
	pickups = add_container(Groups.PICKUPS)


func _exit_tree() -> void:
	RunState.reset()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _spawn() -> Breakable:
	var vein: Breakable = BIG_GEM_SCENE.instantiate() as Breakable
	add_child(vein)
	return vein


func _gems() -> int:
	var gems: int = 0
	for child: Node in pickups.get_children():
		if child is Gem:
			gems += 1
	return gems


func test_it_is_a_breakable_on_the_breakable_layer() -> void:
	var vein: Breakable = _spawn()
	check_eq(vein.collision_layer, LAYER_BREAKABLE, "layer breakable (TDD 5.3)")
	check_eq(vein.collision_mask, 0, "mask none")
	check(vein.is_in_group(Breakable.GROUP), "it joins the breakable blocks like any block")


func test_it_has_thirty_health_and_drops_thirty_gems() -> void:
	var vein: Breakable = _spawn()
	check_eq((vein.get_node("Health") as HealthComponent).max_health, 30, "30 health (D-28)")
	check_eq((vein.get_node("GemDropper") as GemDropper).count, 30, "30 gems (D-28)")


func test_it_drops_enough_gems_to_start_frenzy() -> void:
	var vein: Breakable = _spawn()
	var count: int = (vein.get_node("GemDropper") as GemDropper).count
	check(count >= RunState.streak_tuning.frenzy_threshold, "30 gems reach the Frenzy threshold (D-09)")


func test_three_basic_shots_break_it() -> void:
	var vein: Breakable = _spawn()
	vein.take_hit(BASIC_WEAPON.damage)
	vein.take_hit(BASIC_WEAPON.damage)
	check(not vein.is_queued_for_deletion(), "two shots are not enough")
	vein.take_hit(BASIC_WEAPON.damage)
	check(vein.is_queued_for_deletion(), "the third breaks it (D-28)")


func test_breaking_it_drops_the_gems_once() -> void:
	var vein: Breakable = _spawn()
	for i: int in 3:
		vein.take_hit(BASIC_WEAPON.damage)
	vein.take_hit(BASIC_WEAPON.damage)
	await _frames(3)
	check_eq(_gems(), 30, "30 gems in the pickups container, no more")


func test_collecting_all_the_gems_starts_frenzy() -> void:
	RunState.reset()
	for i: int in 30:
		Events.gem_collected.emit(1)
	check(RunState.is_frenzy, "30 gems in a row start Frenzy")
	RunState.reset()


func test_its_body_is_two_tiles_wide_and_tall() -> void:
	var vein: Breakable = _spawn()
	var shape: RectangleShape2D = (vein.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	check_eq(shape.size, Vector2(32, 32), "32x32 px, centred on the node")


func test_a_player_can_stand_on_it() -> void:
	var vein: Breakable = _spawn()
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(0, -60)
	add_child(player)
	await _frames(60)
	check(player.is_on_floor(), "the cat lands and stands on the vein")
	check(is_instance_valid(vein) and not vein.is_queued_for_deletion(), "standing does not break it")


func _sprite_of(vein: Breakable) -> AnimatedSprite2D:
	return vein.get_node_or_null("Sprite") as AnimatedSprite2D


func test_it_draws_the_gem_pile_over_the_whole_body() -> void:
	# VS-31b: a pile of gems drawn over the 32x32 body, instead of the grey-box polygons.
	var vein: Breakable = _spawn()
	check(not vein.has_node("Placeholder"), "the grey-box polygon is gone")
	check(not vein.has_node("Facet") and not vein.has_node("Cracks"), "its facet and cracks too")
	var sprite: AnimatedSprite2D = _sprite_of(vein)
	check(sprite != null, "an AnimatedSprite2D named Sprite draws the vein")
	if sprite == null:
		return
	check(sprite.centered and sprite.position == Vector2.ZERO, "centred on the body")
	var frames: SpriteFrames = sprite.sprite_frames
	check_eq(frames.get_frame_count(&"shimmer"), 4, "the shimmer has 4 frames")
	check(not frames.get_animation_loop(&"shimmer"), "the shimmer plays once each time")
	check_eq(frames.get_frame_count(&"flash"), 1, "one white frame for a hit")
	check_eq(frames.get_frame_texture(&"shimmer", 0).get_size(), Vector2(32, 32), "each frame is 32x32")


func test_it_rests_on_the_first_shimmer_frame() -> void:
	var sprite: AnimatedSprite2D = _sprite_of(_spawn())
	check(sprite != null, "the vein has a Sprite")
	if sprite == null:
		return
	check_eq(sprite.animation, &"shimmer", "it shows the shimmer")
	check_eq(sprite.frame, 0, "on its first frame")
	check(not sprite.is_playing(), "standing still between shimmers")


func test_it_shimmers_now_and_then() -> void:
	var vein: Breakable = _spawn()
	var sprite: GemVeinSprite = _sprite_of(vein) as GemVeinSprite
	check(sprite != null, "the Sprite runs GemVeinSprite")
	if sprite == null:
		return
	check(sprite.shimmer_wait_min > 0.0 and sprite.shimmer_wait_max >= sprite.shimmer_wait_min,
		"it waits a while between shimmers")
	sprite.shimmer_wait_min = 0.0
	sprite.shimmer_wait_max = 0.0
	sprite.restart_wait()
	await get_tree().process_frame
	check(sprite.is_playing() and sprite.animation == &"shimmer", "the shimmer plays when the wait ends")


func test_a_hit_flashes_it_white_then_it_rests() -> void:
	var vein: Breakable = _spawn()
	var sprite: GemVeinSprite = _sprite_of(vein) as GemVeinSprite
	check(sprite != null, "the Sprite runs GemVeinSprite")
	if sprite == null:
		return
	check(sprite.flash_time > 0.0, "the flash lasts a moment")
	vein.take_hit(BASIC_WEAPON.damage)
	check_eq(sprite.animation, &"flash", "a hit that does not break it shows the white frame")
	await get_tree().create_timer(sprite.flash_time + 0.1).timeout
	check_eq(sprite.animation, &"shimmer", "then it goes back to the gems")
	check_eq(sprite.frame, 0, "resting on the first frame")
