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


func _body_points(vein: Breakable) -> PackedVector2Array:
	var shape: ConvexPolygonShape2D = (vein.get_node("CollisionShape2D") as CollisionShape2D).shape as ConvexPolygonShape2D
	return shape.points if shape != null else PackedVector2Array()


## Highest point of the body above column `x` (node coordinates), or INF if none.
func _body_top_at(points: PackedVector2Array, x: float) -> float:
	var top: float = INF
	for i: int in points.size():
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i + 1) % points.size()]
		if a.x == b.x or x < minf(a.x, b.x) or x > maxf(a.x, b.x):
			continue
		top = minf(top, lerpf(a.y, b.y, (x - a.x) / (b.x - a.x)))
	return top


func test_its_body_is_a_mound_two_tiles_wide() -> void:
	# VS-31b: the body follows the drawn mound (Lead, 17-12-2026). The node, the width and the
	# bottom stay where the 32x32 box had them, so a vein placed at a BigGem marker still sits
	# on the same floor.
	var points: PackedVector2Array = _body_points(_spawn())
	check(points.size() >= 3, "the body is a convex polygon")
	if points.size() < 3:
		return
	var box: Rect2 = Rect2(points[0], Vector2.ZERO)
	for point: Vector2 in points:
		box = box.expand(point)
	check_eq(box.position.x, -16.0, "left edge one tile left of the node")
	check_eq(box.end.x, 16.0, "right edge one tile right of the node")
	check_eq(box.end.y, 16.0, "bottom one tile below the node, as before")
	check(box.position.y > -16.0, "lower than the old square, like a pile of gems")


func test_its_body_follows_the_drawing() -> void:
	# The cat stands on what it sees: over every column the body's top is within 3 px of the
	# art's top (the dents between gems on the edge are up to 3 px deep), so it never stands
	# on air or sinks into the gems.
	var vein: Breakable = _spawn()
	var points: PackedVector2Array = _body_points(vein)
	var sprite: AnimatedSprite2D = _sprite_of(vein)
	check(points.size() >= 3 and sprite != null, "the vein has a mound body and a Sprite")
	if points.size() < 3 or sprite == null:
		return
	var image: Image = sprite.sprite_frames.get_frame_texture(&"shimmer", 0).get_image()
	var worst: float = 0.0
	for column: int in range(1, image.get_width() - 1):
		var art_top: int = image.get_height()
		for y: int in image.get_height():
			if image.get_pixel(column, y).a > 0.0:
				art_top = y
				break
		var x: float = column + 0.5 - image.get_width() / 2.0
		var body_top: float = _body_top_at(points, x) + image.get_height() / 2.0
		worst = maxf(worst, absf(body_top - art_top))
	check(worst <= 3.0, "body within 3 px of the art over every column (worst %.1f)" % worst)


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


func test_it_draws_the_gem_pile() -> void:
	# VS-31b: a pile of gems drawn in a 32x32 frame, instead of the grey-box polygons.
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
