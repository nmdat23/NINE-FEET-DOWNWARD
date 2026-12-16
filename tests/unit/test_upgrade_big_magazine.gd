extends TestCase
## Big magazine (extra upgrade): the gun holds more bullets, and the new slots come filled.

const BIG_MAGAZINE: UpgradeData = preload("res://resources/upgrades/big_magazine.tres")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var weapon: WeaponMount
var announced: Array[Vector2i] = []


func _on_ammo_changed(current: int, maximum: int) -> void:
	announced.append(Vector2i(current, maximum))


func _ready() -> void:
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	RunState.set_bases(load("res://resources/player/player_tuning.tres") as PlayerTuning, base)
	RunState.reset()
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.use_run_data(RunState.player_tuning, RunState.weapon)
	weapon = player.get_node("WeaponMount") as WeaponMount
	weapon.ammo_changed.connect(_on_ammo_changed)


func _exit_tree() -> void:
	RunState.reset()


func test_the_default_magazine_is_unchanged() -> void:
	check_eq(weapon.data.max_ammo, 8, "eight bullets without the upgrade")


func test_taking_it_adds_four_slots() -> void:
	RunState.add_upgrade(BIG_MAGAZINE)
	check_eq(weapon.data.max_ammo, 12, "twelve bullets")


func test_the_new_slots_come_filled() -> void:
	weapon.ammo = 3
	RunState.add_upgrade(BIG_MAGAZINE)
	check_eq(weapon.ammo, 7, "three bullets plus the four new ones")
	weapon.ammo = 0
	check_eq(weapon.data.max_ammo, 12, "and the maximum is 12")


func test_the_hud_is_told_the_new_size() -> void:
	RunState.add_upgrade(BIG_MAGAZINE)
	check_eq(announced.back(), Vector2i(12, 12), "ammo_changed carries the new maximum")


func test_a_landing_refills_to_the_new_size() -> void:
	RunState.add_upgrade(BIG_MAGAZINE)
	weapon.ammo = 1
	weapon.refill()
	check_eq(weapon.ammo, 12, "a refill goes up to 12")


func test_other_upgrades_leave_the_ammo_alone() -> void:
	weapon.ammo = 5
	RunState.add_upgrade(load("res://resources/upgrades/spring_legs.tres") as UpgradeData)
	check_eq(weapon.ammo, 5, "no change in ammo")


func test_the_next_run_starts_with_eight_again() -> void:
	RunState.add_upgrade(BIG_MAGAZINE)
	RunState.reset()
	check_eq(RunState.weapon.max_ammo, 8, "a fresh copy")
	var file: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	check_eq(file.max_ammo, 8, "basic_blaster.tres untouched")
