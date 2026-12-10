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
