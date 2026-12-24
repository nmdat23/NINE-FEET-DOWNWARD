extends TestCase
## FP-12: a breakable block is solid, shot to pieces by bullets, and drops gems (D-07, GDD 3.5).

const BREAKABLE_SCENE: PackedScene = preload("res://scenes/breakables/breakable_block.tscn")
const PLAIN_SCENE: PackedScene = preload("res://scenes/breakables/breakable_block_plain.tscn")
const BULLET_SCENE: PackedScene = preload("res://scenes/projectiles/player_bullet.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const BASIC_WEAPON: WeaponData = preload("res://resources/weapons/basic_blaster.tres")
## Layers from TDD 2.3.
const LAYER_BREAKABLE: int = 128
## Art variants in each block's sheet.
const VARIANTS: int = 2


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _spawn(max_health: int = -1) -> Breakable:
	var block: Breakable = BREAKABLE_SCENE.instantiate() as Breakable
	if max_health > 0:
		(block.get_node("Health") as HealthComponent).max_health = max_health
	add_child(block)
	return block


func _gems_in(container: Node) -> int:
	var gems: int = 0
	for child: Node in container.get_children():
		if child is Gem:
			gems += 1
	return gems


func test_layer_and_mask_follow_collision_table() -> void:
	var block: Breakable = BREAKABLE_SCENE.instantiate() as Breakable
	check_eq(block.collision_layer, LAYER_BREAKABLE, "breakable is on layer breakable (TDD 5.3)")
	check_eq(block.collision_mask, 0, "breakable detects nothing (TDD 5.3)")
	block.free()


func test_one_basic_shot_breaks_it_through_health() -> void:
	add_container(Groups.PICKUPS)
	var block: Breakable = _spawn()
	var died: Array[int] = [0]
	(block.get_node("Health") as HealthComponent).died.connect(func() -> void: died[0] += 1)
	block.take_hit(BASIC_WEAPON.damage)
	check_eq(died[0], 1, "the break goes through HealthComponent.died")
	check(block.is_queued_for_deletion(), "the block is removed after the hit")


func test_a_tougher_block_survives_a_weak_hit() -> void:
	add_container(Groups.PICKUPS)
	var block: Breakable = _spawn(2)
	block.take_hit(1)
	check(not block.is_queued_for_deletion(), "two health survives one hit")
	block.take_hit(1)
	check(block.is_queued_for_deletion(), "and breaks on the second")


func test_breaking_drops_gems_into_the_pickups_container() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var block: Breakable = _spawn()
	var dropper: GemDropper = block.get_node("GemDropper") as GemDropper
	# Read before the hit: the dropper is freed together with the block.
	var expected: int = dropper.count
	check(expected >= 1, "a breakable drops at least one gem (D-07)")
	block.take_hit(BASIC_WEAPON.damage)
	await _frames(2)
	check_eq(_gems_in(container), expected, "its gems appear in the pickups container")


func test_a_player_bullet_breaks_it() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var block: Breakable = _spawn()
	var bullet: PlayerBullet = BULLET_SCENE.instantiate() as PlayerBullet
	# WeaponMount sets the damage of the bullets it fires; do the same here.
	bullet.damage = BASIC_WEAPON.damage
	bullet.position = Vector2(0, -40)
	add_child(bullet)
	await _frames(20)
	check(not is_instance_valid(block), "a bullet fired from above breaks the block")
	check(not is_instance_valid(bullet), "the bullet is used up")
	check(_gems_in(container) > 0, "and gems come out")


func test_a_player_can_stand_on_it() -> void:
	var block: Breakable = _spawn()
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(0, -40)
	add_child(player)
	await _frames(60)
	check(player.is_on_floor(), "the player lands and stands on the block")
	check(is_instance_valid(block) and not block.is_queued_for_deletion(), "standing does not break it")
	check(player.global_position.y < 0.0, "the player is above the block, not inside it")


# --- The two kinds: the block with gems and the plain block without (GDD 3.5, D-07) ---

func _spawn_plain() -> Breakable:
	var block: Breakable = PLAIN_SCENE.instantiate() as Breakable
	add_child(block)
	return block


func test_the_plain_block_is_solid_and_on_the_same_layer() -> void:
	var block: Breakable = PLAIN_SCENE.instantiate() as Breakable
	check(block != null, "the plain block is a Breakable too")
	check_eq(block.collision_layer, LAYER_BREAKABLE, "same layer as the gem block (TDD 5.3)")
	check_eq(block.collision_mask, 0, "and detects nothing")
	block.free()


func test_the_plain_block_has_no_gem_dropper() -> void:
	var block: Breakable = _spawn_plain()
	check(block.get_node_or_null("GemDropper") == null, "nothing to drop gems")
	check((block.get_node("Health") as HealthComponent).max_health == 10, "still one basic shot (D-19)")


func test_breaking_the_plain_block_drops_no_gems() -> void:
	var container: Node2D = add_container(Groups.PICKUPS)
	var block: Breakable = _spawn_plain()
	block.take_hit(BASIC_WEAPON.damage)
	await _frames(3)
	check(not is_instance_valid(block) or block.is_queued_for_deletion(), "it still breaks with one basic shot")
	check_eq(_gems_in(container), 0, "but no gem comes out")


func test_the_plain_block_needs_no_pickups_container() -> void:
	# No GemDropper means no "no node in group 'pickups'" error when the block breaks.
	var block: Breakable = _spawn_plain()
	block.take_hit(BASIC_WEAPON.damage)
	await _frames(3)
	check(not is_instance_valid(block) or block.is_queued_for_deletion(), "it breaks without any container")


func test_the_gem_block_shows_a_gem_and_the_plain_block_does_not() -> void:
	# Players must tell them apart before shooting, and not by colour alone (colour-blind players):
	# only the gem block's art holds the gem shape.
	var gem_block: Breakable = BREAKABLE_SCENE.instantiate() as Breakable
	var plain_block: Breakable = PLAIN_SCENE.instantiate() as Breakable
	check(_gem_pixels(gem_block) > 0, "the gem block's art holds a gem")
	check_eq(_gem_pixels(plain_block), 0, "the plain block's art has none")
	gem_block.free()
	plain_block.free()


func test_both_blocks_draw_their_sprite_over_the_whole_tile() -> void:
	for scene: PackedScene in [BREAKABLE_SCENE, PLAIN_SCENE]:
		var block: Breakable = scene.instantiate() as Breakable
		check(not block.has_node("Placeholder"), "the grey-box polygon is gone")
		var sprite: Sprite2D = block.get_node_or_null("Sprite") as Sprite2D
		check(sprite != null, "a Sprite2D named Sprite draws the block")
		if sprite != null:
			check(sprite.centered, "centred on the body, like the collision shape")
			check_eq(sprite.hframes, VARIANTS, "two variants side by side")
			check_eq(sprite.texture.get_size(), Vector2(16 * VARIANTS, 16), "each variant is one 16x16 tile")
		block.free()


func test_each_block_picks_one_of_its_variants() -> void:
	var seen: Dictionary[int, bool] = {}
	for i: int in 24:
		var block: Breakable = PLAIN_SCENE.instantiate() as Breakable
		add_child(block)
		var frame: int = (block.get_node("Sprite") as Sprite2D).frame
		check(frame >= 0 and frame < VARIANTS, "the frame is one of the variants")
		seen[frame] = true
		block.free()
	check_eq(seen.size(), VARIANTS, "over many blocks every variant shows up")


## Number of gem-coloured pixels in the block's art.
func _gem_pixels(block: Breakable) -> int:
	var sprite: Sprite2D = block.get_node_or_null("Sprite") as Sprite2D
	if sprite == null:
		return 0
	var image: Image = sprite.texture.get_image()
	var count: int = 0
	for y: int in image.get_height():
		for x: int in image.get_width():
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a > 0.5 and pixel.g > 0.7 and pixel.r < 0.4:
				count += 1
	return count


func test_breaking_leaves_a_flash_smoke_and_debris() -> void:
	add_container(Groups.PICKUPS)
	var effects: Node2D = add_container(Groups.EFFECTS)
	var block: Breakable = _spawn()
	block.position = Vector2(50, 70)
	block.take_hit(BASIC_WEAPON.damage)
	var flashes: int = 0
	var smokes: int = 0
	var debris: int = 0
	for child: Node in effects.get_children():
		match child.scene_file_path:
			"res://scenes/fx/death_flash.tscn":
				flashes += 1
			"res://scenes/fx/death_smoke.tscn":
				smokes += 1
			"res://scenes/fx/debris.tscn":
				debris += 1
		if child.scene_file_path != "res://scenes/fx/debris.tscn":
			check_eq((child as Node2D).global_position, Vector2(50, 70), "%s is at the block" % child.name)
	check_eq(flashes, 1, "one flash")
	check_eq(smokes, 1, "one smoke")
	check_eq(debris, block.debris_count, "debris_count pieces of rubble")
	check(block.debris_count > 0, "a block throws some rubble")
