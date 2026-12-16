extends TestCase
## Heavy rounds (extra upgrade): bullets deal 50% more damage, in Frenzy too.

const HEAVY: UpgradeData = preload("res://resources/upgrades/heavy_rounds.tres")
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


func _last_bullet() -> PlayerBullet:
	return container.get_child(container.get_child_count() - 1) as PlayerBullet


func test_the_damage_goes_up_by_half() -> void:
	check_eq(weapon.data.damage, 10, "ten without the upgrade")
	RunState.add_upgrade(HEAVY)
	check_eq(weapon.data.damage, 15, "fifteen with it")
	check_eq(weapon.data.frenzy_damage, 23, "Frenzy goes from 15 to 23 (rounded)")


func test_a_fired_bullet_deals_the_new_damage() -> void:
	RunState.add_upgrade(HEAVY)
	check(weapon.try_fire(0.0), "the weapon fired")
	check_eq(_last_bullet().damage, 15, "the bullet carries 15")


func test_a_frenzy_bullet_deals_the_new_frenzy_damage() -> void:
	RunState.add_upgrade(HEAVY)
	Events.frenzy_started.emit()
	check(weapon.try_fire(0.0), "the weapon fired")
	check_eq(_last_bullet().damage, 23, "the Frenzy bullet carries 23")
	Events.frenzy_ended.emit()


func test_one_shot_kills_a_common_enemy() -> void:
	var enemy: Node = (load("res://scenes/enemies/patrol_enemy.tscn") as PackedScene).instantiate()
	var enemy_health: int = (enemy.get_node("Health") as HealthComponent).max_health
	enemy.free()
	RunState.add_upgrade(HEAVY)
	check(weapon.data.damage >= enemy_health, "15 damage is enough for a common enemy (%d hp)" % enemy_health)


func test_it_does_not_change_fire_rate_or_recoil() -> void:
	var rate: float = weapon.data.fire_rate
	var recoil: float = weapon.data.recoil
	RunState.add_upgrade(HEAVY)
	check_eq(weapon.data.fire_rate, rate, "same fire rate")
	check_eq(weapon.data.recoil, recoil, "same recoil")


func test_the_next_run_starts_with_the_normal_damage() -> void:
	RunState.add_upgrade(HEAVY)
	RunState.reset()
	check_eq(RunState.weapon.damage, 10, "a fresh copy")
	var file: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	check_eq(file.damage, 10, "basic_blaster.tres untouched")
