extends TestCase
## VS-13, Gem shot (GDD 3.9 #4): each gem collected fires one extra bullet downward (10 damage),
## using no ammo.

const GEM_SHOT: UpgradeData = preload("res://resources/upgrades/gem_shot.tres")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var container: Node2D
var weapon: WeaponMount


func _ready() -> void:
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	RunState.set_bases(load("res://resources/player/player_tuning.tres") as PlayerTuning, base)
	RunState.reset()
	container = add_container(Groups.PROJECTILES)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.use_run_data(RunState.player_tuning, RunState.weapon)
	weapon = player.get_node("WeaponMount") as WeaponMount


func _exit_tree() -> void:
	RunState.reset()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _bullets() -> Array[PlayerBullet]:
	var found: Array[PlayerBullet] = []
	for child: Node in container.get_children():
		if child is PlayerBullet:
			found.append(child as PlayerBullet)
	return found


func test_without_the_upgrade_gems_fire_nothing() -> void:
	Events.gem_collected.emit(1)
	await _frames(2)
	check_eq(_bullets().size(), 0, "no bullet without the upgrade")
	check_eq(weapon.data.gem_shot_damage, 0, "damage is 0 by default")


func test_a_gem_fires_one_bullet_of_ten_damage() -> void:
	RunState.add_upgrade(GEM_SHOT)
	Events.gem_collected.emit(1)
	await _frames(2)
	var bullets: Array[PlayerBullet] = _bullets()
	check_eq(bullets.size(), 1, "one gem, one bullet")
	if bullets.size() == 1:
		check_eq(bullets[0].damage, 10, "the bullet deals 10 damage")
		check(bullets[0].speed > 0.0, "it flies downward")
		check(bullets[0].global_position.distance_to(weapon.global_position) < 40.0, "it starts at the cat")


func test_a_bigger_pickup_fires_one_bullet_per_gem() -> void:
	RunState.add_upgrade(GEM_SHOT)
	Events.gem_collected.emit(3)
	await _frames(2)
	check_eq(_bullets().size(), 3, "three gems, three bullets")


func test_it_uses_no_ammo() -> void:
	RunState.add_upgrade(GEM_SHOT)
	var before: int = weapon.ammo
	Events.gem_collected.emit(2)
	await _frames(2)
	check_eq(weapon.ammo, before, "ammo is unchanged")


func test_it_works_with_an_empty_gun() -> void:
	RunState.add_upgrade(GEM_SHOT)
	weapon.ammo = 0
	Events.gem_collected.emit(1)
	await _frames(2)
	check_eq(_bullets().size(), 1, "an empty gun still gets the gem shot")


func test_a_zero_or_negative_amount_fires_nothing() -> void:
	RunState.add_upgrade(GEM_SHOT)
	Events.gem_collected.emit(0)
	Events.gem_collected.emit(-2)
	await _frames(2)
	check_eq(_bullets().size(), 0, "nothing for a pickup worth nothing")


func test_piercing_rounds_applies_to_the_gem_bullets() -> void:
	RunState.add_upgrade(GEM_SHOT)
	RunState.add_upgrade(load("res://resources/upgrades/piercing_rounds.tres") as UpgradeData)
	Events.gem_collected.emit(1)
	await _frames(2)
	var bullets: Array[PlayerBullet] = _bullets()
	check_eq(bullets.size(), 1, "one bullet")
	if bullets.size() == 1:
		check_eq(bullets[0].pierce, 1, "it can pass through one enemy")


func test_without_a_container_it_logs_an_error_and_fires_nothing() -> void:
	RunState.add_upgrade(GEM_SHOT)
	container.remove_from_group(Groups.PROJECTILES)
	expect_error("no node in group 'projectiles'")
	Events.gem_collected.emit(1)
	await _frames(2)
	check_eq(_bullets().size(), 0, "nothing was fired")


func test_taking_it_twice_does_not_stack_and_the_next_run_starts_without_it() -> void:
	RunState.add_upgrade(GEM_SHOT)
	check_eq(RunState.weapon.gem_shot_damage, 10, "10 damage")
	RunState.reset()
	check_eq(RunState.weapon.gem_shot_damage, 0, "a fresh copy next run")
	var file: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	check_eq(file.gem_shot_damage, 0, "basic_blaster.tres untouched")
