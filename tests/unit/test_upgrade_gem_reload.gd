extends TestCase
## VS-13, Gem reload (GDD 3.9 #10): collecting gems refills ammo by half the gems collected.

const GEM_RELOAD: UpgradeData = preload("res://resources/upgrades/gem_reload.tres")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var weapon: WeaponMount
var announced: Array[int] = []


func _on_ammo_changed(current: int, _maximum: int) -> void:
	announced.append(current)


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


func test_without_the_upgrade_gems_do_not_refill_ammo() -> void:
	weapon.ammo = 2
	Events.gem_collected.emit(4)
	check_eq(weapon.ammo, 2, "no reload without the upgrade")
	check_eq(weapon.data.gem_reload_ratio, 0.0, "ratio is 0 by default")


func test_two_gems_give_one_shot() -> void:
	RunState.add_upgrade(GEM_RELOAD)
	weapon.ammo = 2
	Events.gem_collected.emit(1)
	check_eq(weapon.ammo, 2, "half a shot is carried, not given")
	Events.gem_collected.emit(1)
	check_eq(weapon.ammo, 3, "two gems give one shot")
	check_eq(announced.back(), 3, "ammo_changed announces it (HUD)")


func test_a_common_enemy_gives_back_one_or_two_shots() -> void:
	RunState.add_upgrade(GEM_RELOAD)
	weapon.ammo = 0
	Events.gem_collected.emit(1)
	Events.gem_collected.emit(1)
	Events.gem_collected.emit(1)
	check_eq(weapon.ammo, 1, "three gems: 1 shot, half a shot carried")
	for i: int in 3:
		Events.gem_collected.emit(1)
	check_eq(weapon.ammo, 3, "the next three gems: 2 more (1.5 + 0.5)")


func test_ammo_never_goes_above_the_maximum() -> void:
	RunState.add_upgrade(GEM_RELOAD)
	weapon.ammo = 7
	Events.gem_collected.emit(10)
	check_eq(weapon.ammo, weapon.data.max_ammo, "capped at the magazine size")


func test_a_full_magazine_banks_no_free_shots() -> void:
	RunState.add_upgrade(GEM_RELOAD)
	Events.gem_collected.emit(1)
	weapon.ammo = 0
	Events.gem_collected.emit(1)
	check_eq(weapon.ammo, 0, "gems collected at full ammo are not saved up")


func test_it_works_for_a_big_pickup() -> void:
	RunState.add_upgrade(GEM_RELOAD)
	weapon.ammo = 0
	Events.gem_collected.emit(6)
	check_eq(weapon.ammo, 3, "an amount of 6 gives 3 shots")


func test_the_upgrade_is_gone_in_the_next_run() -> void:
	RunState.add_upgrade(GEM_RELOAD)
	Events.run_started.emit()
	check_eq(RunState.weapon.gem_reload_ratio, 0.0, "a new run starts without the reload")
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	check_eq(base.gem_reload_ratio, 0.0, "the .tres was never changed")
