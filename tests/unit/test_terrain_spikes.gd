extends TestCase
## VS-03 (D-23): fixed spikes on the terrain. Touching them from any side costs one
## health and knocks the player up, and never refills ammo.
##
## Players are always added before the spikes: the spikes must react first in a frame
## whatever the tree order is, or the player lands and refills before being hurt.

const SPIKES_SCENE: PackedScene = preload("res://scenes/hazards/terrain_spikes.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const BULLET_SCENE: PackedScene = preload("res://scenes/projectiles/player_bullet.tscn")
const BLOCK_SCENE: PackedScene = preload("res://scenes/breakables/breakable_block.tscn")
## Floor top is y = 0: a standing player has its centre at -8, and so do the spikes.
const STANDING_Y: float = -8.0
## An airborne player adds one frame of gravity (about 16 px/s) to the 165 px/s knock up
## before a test can read it, because the spikes act first in the frame.
const KNOCKED_UP_VY: float = -145.0
const LAYER_HAZARD: int = 32
const LAYER_PLAYER: int = 2
## Art variants in the spikes' sheet.
const ART_VARIANTS: int = 3


func _exit_tree() -> void:
	Input.action_release("move_right")
	Input.action_release("jump")


func test_falling_from_any_height_hurts_once_and_never_refills() -> void:
	# One lane per height, 1 px apart: a single height can pass by luck, because the
	# frame in which the feet reach the floor depends on it.
	const FIRST_HEIGHT: int = 20
	const LANES: int = 241
	const LANE_WIDTH: float = 64.0
	_add_floor(LANES * LANE_WIDTH * 2.0)
	var players: Array[Player] = []
	var lowest_vy: Array[float] = []
	for i: int in LANES:
		players.append(_add_player(Vector2(i * LANE_WIDTH, STANDING_Y - FIRST_HEIGHT - i)))
		lowest_vy.append(0.0)
	for i: int in LANES:
		_add_spikes(i * LANE_WIDTH)
	for frame: int in 60:
		await get_tree().physics_frame
		for i: int in LANES:
			lowest_vy[i] = minf(lowest_vy[i], players[i].velocity.y)
	var wrong_health: int = 0
	var refilled: int = 0
	var not_bounced: int = 0
	for i: int in LANES:
		if players[i].health.current != 2:
			wrong_health += 1
		if _weapon(players[i]).ammo != 0:
			refilled += 1
		if lowest_vy[i] > KNOCKED_UP_VY:
			not_bounced += 1
	check_eq(wrong_health, 0, "heights that did not cost exactly one health")
	check_eq(refilled, 0, "heights that refilled ammo")
	check_eq(not_bounced, 0, "heights that did not knock the player up")


func test_walking_into_them_hurts_and_bounces() -> void:
	_add_floor(400.0)
	var player: Player = _add_player(Vector2(-40, STANDING_Y))
	_add_spikes(0.0)
	Input.action_press("move_right")
	var lowest_vy: float = 0.0
	for frame: int in 40:
		await get_tree().physics_frame
		lowest_vy = minf(lowest_vy, player.velocity.y)
	check_eq(player.health.current, 2, "walking in costs one health")
	check_eq(lowest_vy, -165.0, "walking in knocks the player up")


func test_jumping_sideways_into_them_hurts() -> void:
	_add_floor(400.0)
	var player: Player = _add_player(Vector2(-13, STANDING_Y))
	_add_spikes(0.0)
	for frame: int in 3:
		await get_tree().physics_frame
	check_eq(player.health.current, 3, "standing on the next tile is safe")
	Input.action_press("move_right")
	Input.action_press("jump")
	for frame: int in 10:
		await get_tree().physics_frame
	check_eq(player.health.current, 2, "a rising player is hurt too")


func test_invulnerable_player_is_bounced_without_damage_or_refill() -> void:
	_add_floor(400.0)
	var player: Player = _add_player(Vector2(0, STANDING_Y - 40.0))
	_add_spikes(0.0)
	player.take_damage(1)
	var lowest_vy: float = 0.0
	for frame: int in 40:
		await get_tree().physics_frame
		lowest_vy = minf(lowest_vy, player.velocity.y)
	check_eq(player.health.current, 2, "no damage while invulnerable")
	check(lowest_vy <= KNOCKED_UP_VY, "still knocked up, vy = %f" % lowest_vy)
	check_eq(_weapon(player).ammo, 0, "never stands between the spikes to refill")


func test_staying_on_them_does_not_drain_health() -> void:
	_add_floor(400.0)
	var player: Player = _add_player(Vector2(0, STANDING_Y - 20.0))
	_add_spikes(0.0)
	for frame: int in 60:
		await get_tree().physics_frame
	check_eq(player.health.current, 2, "only one health lost while invulnerable")


func test_landing_between_two_spikes_hurts_once() -> void:
	_add_floor(400.0)
	var player: Player = _add_player(Vector2(8, STANDING_Y - 40.0))
	_add_spikes(0.0)
	_add_spikes(16.0)
	for frame: int in 40:
		await get_tree().physics_frame
	check_eq(player.health.current, 2, "two spikes side by side cost one health")
	check_eq(_weapon(player).ammo, 0, "no safe gap between two spikes")


func test_dead_player_is_not_bounced() -> void:
	_add_floor(400.0)
	var player: Player = _add_player(Vector2(0, STANDING_Y))
	_add_spikes(0.0)
	player.die(&"test")
	for frame: int in 5:
		await get_tree().physics_frame
	check_eq(player.velocity.y, 0.0, "a dead player stays still")


func test_bullets_pass_through() -> void:
	var spikes: TerrainSpikes = _add_spikes(0.0)
	var block: Breakable = BLOCK_SCENE.instantiate() as Breakable
	block.position = Vector2(0, 8)
	add_child(block)
	var health: HealthComponent = block.get_node("Health") as HealthComponent
	var before: int = health.current
	var bullet: PlayerBullet = BULLET_SCENE.instantiate() as PlayerBullet
	bullet.position = Vector2(0, -40)
	add_child(bullet)
	for frame: int in 15:
		await get_tree().physics_frame
	check_eq(health.current, before - 1, "the bullet hits the block under the spikes")
	check(is_instance_valid(spikes) and not spikes.is_queued_for_deletion(), "spikes do not break")


func test_scene_contract() -> void:
	var spikes: TerrainSpikes = _add_spikes(0.0)
	var top: SpikeTop = spikes.get_node_or_null("SpikeTop") as SpikeTop
	check(top != null, "has a SpikeTop child")
	if top == null:
		return
	check_eq(top.collision_layer, LAYER_HAZARD, "on layer hazard (TDD 5.3)")
	check_eq(top.collision_mask, LAYER_PLAYER, "detects the player only (TDD 5.3)")
	check_eq(top.damage, 1, "D-23 damage")
	check_eq(top.bounce_force, 165.0, "D-23 knock up, px/s")
	check(top.get_node_or_null("Sparks") is CPUParticles2D, "plays sparks like the spiked enemy")


func test_art_shows_one_of_three_variants() -> void:
	var spikes: TerrainSpikes = _add_spikes(0.0)
	check(not spikes.has_node("Placeholder"), "the grey-box polygon is gone")
	var sprite: Sprite2D = spikes.get_node_or_null("Sprite") as Sprite2D
	check(sprite != null, "a Sprite2D named Sprite draws the spikes")
	if sprite == null:
		return
	check_eq(sprite.hframes, ART_VARIANTS, "three variants side by side")
	check_eq(sprite.texture.get_size(), Vector2(24 * ART_VARIANTS, 24), "24x24 frames, the tile plus a margin")
	check(sprite.centered, "centred on the tile, like the hazard area")
	var seen: Dictionary[int, bool] = {}
	for i: int in 30:
		var other: TerrainSpikes = _add_spikes(32.0)
		var frame: int = (other.get_node("Sprite") as Sprite2D).frame
		check(frame >= 0 and frame < ART_VARIANTS, "the frame is one of the variants")
		seen[frame] = true
		other.free()
	check_eq(seen.size(), ART_VARIANTS, "over many spikes every variant shows up")


func _add_floor(width: float) -> void:
	var ground: Block = Block.new()
	ground.size = Vector2(width, 16)
	ground.position = Vector2(width / 2.0 - 100.0, 8)
	add_child(ground)


## A player with an empty gun, so any refill shows.
func _add_player(pos: Vector2) -> Player:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = pos
	add_child(player)
	_weapon(player).ammo = 0
	return player


func _add_spikes(x: float) -> TerrainSpikes:
	var spikes: TerrainSpikes = SPIKES_SCENE.instantiate() as TerrainSpikes
	spikes.position = Vector2(x, STANDING_Y)
	add_child(spikes)
	return spikes


func _weapon(player: Player) -> WeaponMount:
	return player.get_node("WeaponMount") as WeaponMount
