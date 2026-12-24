extends TestCase
## D-17: the spiked enemy patrols, dies to two basic shots (D-19) and cannot be stomped.

const SPIKED_SCENE: PackedScene = preload("res://scenes/enemies/spiked_enemy.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const BASIC_WEAPON: WeaponData = preload("res://resources/weapons/basic_blaster.tres")

## The enemy drops gems when it dies (FP-06), so every test needs a pickups container.
var _pickups: Node2D


func _spawn_enemy() -> PatrolEnemy:
	if _pickups == null:
		_pickups = add_container(Groups.PICKUPS)
	var enemy: PatrolEnemy = SPIKED_SCENE.instantiate() as PatrolEnemy
	enemy.position = Vector2(100, 100)
	add_child(enemy)
	return enemy


## Two basic shots kill a common enemy (D-19).
func _shoot_dead(enemy: PatrolEnemy) -> void:
	var hurtbox: Hurtbox = enemy.get_node("Hurtbox") as Hurtbox
	hurtbox.take_hit(BASIC_WEAPON.damage)
	hurtbox.take_hit(BASIC_WEAPON.damage)


func test_has_spikes_and_no_stomp_box() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	check(enemy.has_node("SpikeTop"), "has SpikeTop")
	check(not enemy.has_node("StompBox"), "cannot be stomped")


func test_two_basic_shots_kill_after_a_short_flash() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	_shoot_dead(enemy)
	check(is_instance_valid(enemy) and not enemy.is_queued_for_deletion(),
			"the dying enemy stays for the flash (FP-05)")
	await get_tree().create_timer(enemy.death_flash_time + 0.05).timeout
	check(not is_instance_valid(enemy), "removed after death_flash_time")


func test_falling_onto_it_hurts_bounces_and_leaves_it_alive() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	enemy.speed = 0.0
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(100, 60)
	add_child(player)
	var weapon: WeaponMount = player.get_node("WeaponMount") as WeaponMount
	weapon.ammo = 0
	var lowest_vy: float = 0.0
	for i: int in 60:
		await get_tree().physics_frame
		lowest_vy = minf(lowest_vy, player.velocity.y)
		if player.health.current < 3:
			break
	await get_tree().physics_frame
	lowest_vy = minf(lowest_vy, player.velocity.y)
	check_eq(player.health.current, 2, "landing on spikes costs one health")
	check(is_instance_valid(enemy) and not enemy.is_queued_for_deletion(), "the spiked enemy survives")
	check(lowest_vy < -100.0, "player bounced up off the spikes")
	check_eq(weapon.ammo, 0, "no refill from spikes")


func test_shot_kill_drops_three_gems_into_pickups() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	_shoot_dead(enemy)
	# GemDropper spawns deferred (TDD 5.1).
	await get_tree().process_frame
	check_eq(_pickups.get_child_count(), 3, "a shot spiked enemy drops 3 gems under the pickups container (FP-06)")


func test_landing_on_the_spikes_plays_sparks() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	var spikes: SpikeTop = enemy.get_node("SpikeTop") as SpikeTop
	var sparks: CPUParticles2D = spikes.get_node_or_null("Sparks") as CPUParticles2D
	check(sparks != null, "SpikeTop has a Sparks particle node (FP-05)")
	if sparks == null:
		return
	check(not sparks.emitting, "no sparks before anyone lands")
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	spikes.apply_spike(player)
	check(sparks.emitting, "landing on the spikes plays the sparks")


func test_sprite_plays_the_four_frame_walk() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	var sprite: AnimatedSprite2D = enemy.get_node_or_null("Sprite") as AnimatedSprite2D
	check(sprite != null, "spiked enemy has a Sprite (VS-31)")
	if sprite == null:
		return
	check_eq(sprite.sprite_frames.get_frame_count(&"walk"), 4, "walk has 4 frames")
	check(sprite.sprite_frames.get_animation_loop(&"walk"), "walk loops")
	check(sprite.is_playing() and sprite.animation == &"walk", "walk plays from the start")
	check(not enemy.has_node("Placeholder") and not enemy.has_node("Spikes"),
			"the grey-box polygons are gone, the sprite draws the spikes")


func test_damage_areas_stay_inside_the_drawing() -> void:
	# The crab is Downwell-sized (Lead, 15-12-2026). A damage area wider or taller than
	# the drawing hurts the player before the art touches it.
	var enemy: PatrolEnemy = _spawn_enemy()
	var sprite: AnimatedSprite2D = enemy.get_node_or_null("Sprite") as AnimatedSprite2D
	check(sprite != null, "spiked enemy has a Sprite (VS-31)")
	if sprite == null:
		return
	var areas: Array[Rect2i] = [_area_rect(enemy, "Hitbox"), _area_rect(enemy, "SpikeTop")]
	for i: int in sprite.sprite_frames.get_frame_count(&"walk"):
		var drawn: Rect2i = _drawn_rect(sprite, i)
		for area: Rect2i in areas:
			check(drawn.encloses(area), "walk frame %d: area %s inside drawing %s" % [i, area, drawn])


## A CollisionShape2D rectangle under the named area, in the enemy's local pixels.
func _area_rect(enemy: PatrolEnemy, area_name: String) -> Rect2i:
	var shape_node: CollisionShape2D = enemy.get_node("%s/CollisionShape2D" % area_name) as CollisionShape2D
	var size: Vector2 = (shape_node.shape as RectangleShape2D).size
	return Rect2i(Vector2i(shape_node.position - size / 2.0), Vector2i(size))


## The opaque pixels of one walk frame, in the enemy's local pixels (sprite is centred).
func _drawn_rect(sprite: AnimatedSprite2D, frame: int) -> Rect2i:
	var texture: Texture2D = sprite.sprite_frames.get_frame_texture(&"walk", frame)
	var image: Image = texture.get_image()
	var used: Rect2i = image.get_used_rect()
	var half: Vector2i = Vector2i(image.get_size() / 2)
	return Rect2i(used.position - half + Vector2i(sprite.offset), used.size)


func test_a_dead_spiked_enemy_leaves_a_flash_and_smoke_but_no_shell() -> void:
	var effects: Node2D = add_container(Groups.EFFECTS)
	var enemy: PatrolEnemy = _spawn_enemy()
	_shoot_dead(enemy)
	var paths: Array[String] = []
	for child: Node in effects.get_children():
		paths.append(child.scene_file_path)
	check(paths.has("res://scenes/fx/death_flash.tscn"), "a flash where it died")
	check(paths.has("res://scenes/fx/death_smoke.tscn"), "smoke where it died")
	check(not paths.has("res://scenes/fx/turtle_shell.tscn"), "only the turtle leaves a shell")
	check(enemy.visible, "it stays shown for its death flash")


func test_bullets_hurt_the_spiked_enemy() -> void:
	var enemy: PatrolEnemy = _spawn_enemy()
	check(not (enemy.get_node("Hurtbox") as Hurtbox).bullet_proof, "only the turtle is bullet-proof")
