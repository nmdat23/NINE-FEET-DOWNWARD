extends TestCase
## VS-13, Slow moment (GDD 3.9 #7): taking damage slows the world around the cat for about 1 s.
## The cat keeps her normal speed.

const SLOW_MOMENT: UpgradeData = preload("res://resources/upgrades/slow_moment.tres")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/patrol_enemy.tscn")


func _ready() -> void:
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	RunState.set_bases(load("res://resources/player/player_tuning.tres") as PlayerTuning, base)
	RunState.reset()


func _exit_tree() -> void:
	RunState.reset()


func _player() -> Player:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	return player


func test_the_world_runs_at_normal_speed_by_default() -> void:
	check_eq(RunState.world_speed, 1.0, "normal speed")
	check_eq(RunState.slow_moment_duration, 0.0, "no slow moment without the upgrade")


func test_without_the_upgrade_a_hit_slows_nothing() -> void:
	var player: Player = _player()
	player.take_damage(1)
	check_eq(RunState.world_speed, 1.0, "the world is unchanged")


func test_taking_the_upgrade_sets_the_numbers() -> void:
	RunState.add_upgrade(SLOW_MOMENT)
	check_eq(RunState.slow_moment_duration, 1.0, "about one second")
	check(RunState.slow_moment_scale > 0.0 and RunState.slow_moment_scale < 1.0, "slower than normal")
	check_eq(RunState.world_speed, 1.0, "still normal until she is hurt")


func test_a_hit_slows_the_world() -> void:
	RunState.add_upgrade(SLOW_MOMENT)
	var player: Player = _player()
	check(player.take_damage(1), "the hit landed")
	check_eq(RunState.world_speed, RunState.slow_moment_scale, "the world slowed down")


func test_it_ends_after_the_duration() -> void:
	RunState.add_upgrade(SLOW_MOMENT)
	RunState.start_slow_moment()
	RunState.advance_slow_moment(0.9)
	check_eq(RunState.world_speed, RunState.slow_moment_scale, "still slow after 0.9 s")
	RunState.advance_slow_moment(0.2)
	check_eq(RunState.world_speed, 1.0, "normal again after 1 s")


func test_a_new_hit_restarts_the_time() -> void:
	RunState.add_upgrade(SLOW_MOMENT)
	RunState.start_slow_moment()
	RunState.advance_slow_moment(0.8)
	RunState.start_slow_moment()
	RunState.advance_slow_moment(0.8)
	check_eq(RunState.world_speed, RunState.slow_moment_scale, "restarted, so still slow")


func test_a_killing_hit_does_not_slow_the_world() -> void:
	RunState.add_upgrade(SLOW_MOMENT)
	var player: Player = _player()
	player.health.kill()
	check_eq(RunState.world_speed, 1.0, "a dead cat needs no slow moment")


func test_an_enemy_walks_slower_during_it() -> void:
	add_container(Groups.PICKUPS)
	var enemy: PatrolEnemy = ENEMY_SCENE.instantiate() as PatrolEnemy
	enemy.speed = 100.0
	enemy.patrol_distance = 1000.0
	add_child(enemy)
	var start: float = enemy.position.x
	for i: int in 10:
		await get_tree().physics_frame
	var normal: float = enemy.position.x - start
	RunState.add_upgrade(SLOW_MOMENT)
	RunState.start_slow_moment()
	start = enemy.position.x
	for i: int in 10:
		await get_tree().physics_frame
	var slowed: float = enemy.position.x - start
	check(normal > 0.0, "the enemy walks")
	check(slowed < normal * 0.6, "and walks clearly slower during the slow moment (%f vs %f)" % [slowed, normal])


func test_the_cat_falls_at_the_same_speed() -> void:
	RunState.add_upgrade(SLOW_MOMENT)
	var player: Player = _player()
	for i: int in 20:
		await get_tree().physics_frame
	var before: float = player.global_position.y
	var speed_before: float = player.velocity.y
	RunState.start_slow_moment()
	for i: int in 10:
		await get_tree().physics_frame
	var normal_drop: float = player.global_position.y - before
	check(normal_drop >= speed_before * 0.1, "she keeps falling at her own pace (%f)" % normal_drop)
	check(player.velocity.y >= speed_before - 0.01, "her speed never drops because of the slow moment")


func test_the_next_run_starts_without_it() -> void:
	RunState.add_upgrade(SLOW_MOMENT)
	RunState.start_slow_moment()
	RunState.reset()
	check_eq(RunState.world_speed, 1.0, "normal speed")
	check_eq(RunState.slow_moment_duration, 0.0, "the upgrade is gone")
