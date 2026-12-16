extends TestCase
## VS-13, Piercing rounds (GDD 3.9 #5): a bullet passes through one enemy before it is spent.
## Blocks and walls still stop it.

const PIERCING: UpgradeData = preload("res://resources/upgrades/piercing_rounds.tres")
const BULLET_SCENE: PackedScene = preload("res://scenes/projectiles/player_bullet.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")


## Stands in for an enemy Hurtbox: an Area2D that counts the hits it takes.
class FakeEnemy:
	extends Area2D
	var hits: int = 0

	func take_hit(_damage: int) -> void:
		hits += 1


## Stands in for a breakable block or a wall: a body.
class FakeBlock:
	extends StaticBody2D
	var hits: int = 0

	func take_hit(_damage: int) -> void:
		hits += 1


func _ready() -> void:
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	RunState.set_bases(load("res://resources/player/player_tuning.tres") as PlayerTuning, base)
	RunState.reset()


func _exit_tree() -> void:
	RunState.reset()


func _bullet(pierce: int) -> PlayerBullet:
	var bullet: PlayerBullet = BULLET_SCENE.instantiate() as PlayerBullet
	bullet.pierce = pierce
	add_child(bullet)
	return bullet


func test_a_plain_bullet_stops_at_the_first_enemy() -> void:
	var bullet: PlayerBullet = _bullet(0)
	var enemy: FakeEnemy = FakeEnemy.new()
	bullet._on_hit(enemy)
	check_eq(enemy.hits, 1, "the enemy was hit")
	check(bullet.is_queued_for_deletion(), "the bullet is spent")
	enemy.free()


func test_a_piercing_bullet_passes_through_one_enemy() -> void:
	var bullet: PlayerBullet = _bullet(1)
	var first: FakeEnemy = FakeEnemy.new()
	var second: FakeEnemy = FakeEnemy.new()
	bullet._on_hit(first)
	check_eq(first.hits, 1, "the first enemy took the hit")
	check(not bullet.is_queued_for_deletion(), "the bullet flies on")
	bullet._on_hit(second)
	check_eq(second.hits, 1, "the second enemy took the full hit too")
	check(bullet.is_queued_for_deletion(), "now the bullet is spent")
	first.free()
	second.free()


func test_a_block_always_stops_the_bullet() -> void:
	var bullet: PlayerBullet = _bullet(1)
	var block: FakeBlock = FakeBlock.new()
	bullet._on_hit(block)
	check_eq(block.hits, 1, "the block took the hit")
	check(bullet.is_queued_for_deletion(), "the bullet is spent at a block")
	block.free()


func test_an_enemy_then_a_block() -> void:
	var bullet: PlayerBullet = _bullet(1)
	var enemy: FakeEnemy = FakeEnemy.new()
	var block: FakeBlock = FakeBlock.new()
	bullet._on_hit(enemy)
	bullet._on_hit(block)
	check(bullet.is_queued_for_deletion(), "the block still stops a bullet that pierced an enemy")
	enemy.free()
	block.free()


func test_the_weapon_has_no_piercing_by_default() -> void:
	check_eq(RunState.weapon.pierce, 0, "no piercing without the upgrade")


func test_taking_the_upgrade_gives_the_weapon_one_pierce() -> void:
	RunState.add_upgrade(PIERCING)
	check_eq(RunState.weapon.pierce, 1, "one enemy can be passed through")


func test_a_fired_bullet_carries_the_pierce() -> void:
	RunState.add_upgrade(PIERCING)
	var container: Node2D = add_container(Groups.PROJECTILES)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.use_run_data(RunState.player_tuning, RunState.weapon)
	var weapon: WeaponMount = player.get_node("WeaponMount") as WeaponMount
	check(weapon.try_fire(0.0), "the weapon fired")
	var bullet: PlayerBullet = container.get_child(container.get_child_count() - 1) as PlayerBullet
	check_eq(bullet.pierce, 1, "the bullet can pass through one enemy")


func test_the_next_run_starts_without_it() -> void:
	RunState.add_upgrade(PIERCING)
	RunState.reset()
	check_eq(RunState.weapon.pierce, 0, "reset gives a fresh weapon copy")
	var file: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	check_eq(file.pierce, 0, "basic_blaster.tres untouched")
