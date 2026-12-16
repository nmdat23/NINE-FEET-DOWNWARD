extends TestCase
## VS-11: RunState keeps this run's COPIES of the player's tuning and weapon stats and the upgrades
## taken (TDD 8). Contract: upgrades change only the copies, never the `.tres` files, and the
## next run starts from the `.tres` values again.

const TUNING_PATH: String = "res://resources/player/player_tuning.tres"
const WEAPON_PATH: String = "res://resources/weapons/basic_blaster.tres"

var base_tuning: PlayerTuning
var base_weapon: WeaponData
var changes: int = 0


## A stat upgrade for the tests: doubles the jump speed and the ammo of the run's copies.
class DoubleStats:
	extends UpgradeData

	func apply(run_state: Node) -> void:
		var tuning: PlayerTuning = run_state.get("player_tuning") as PlayerTuning
		var weapon: WeaponData = run_state.get("weapon") as WeaponData
		tuning.jump_velocity *= 2.0
		weapon.max_ammo *= 2


## A behaviour upgrade for the tests: no apply(), found by id only.
class Marker:
	extends UpgradeData


func _on_upgrades_changed() -> void:
	changes += 1


func _ready() -> void:
	base_tuning = load(TUNING_PATH) as PlayerTuning
	base_weapon = load(WEAPON_PATH) as WeaponData
	RunState.set_bases(base_tuning, base_weapon)
	RunState.reset()
	RunState.upgrades_changed.connect(_on_upgrades_changed)


func _exit_tree() -> void:
	RunState.reset()


func _stat_upgrade(id: StringName) -> DoubleStats:
	var upgrade: DoubleStats = DoubleStats.new()
	upgrade.id = id
	return upgrade


func _marker(id: StringName) -> Marker:
	var upgrade: Marker = Marker.new()
	upgrade.id = id
	return upgrade


func test_a_run_gets_copies_not_the_resource_files() -> void:
	check(RunState.player_tuning != null and RunState.player_tuning != base_tuning, "tuning is a copy")
	check(RunState.weapon != null and RunState.weapon != base_weapon, "weapon stats are a copy")
	check_eq(RunState.player_tuning.jump_velocity, base_tuning.jump_velocity, "the copy starts with the same numbers")
	check_eq(RunState.weapon.damage, base_weapon.damage, "same weapon numbers")
	check_eq(RunState.weapon.frenzy_damage, base_weapon.frenzy_damage, "same Frenzy damage")
	check(RunState.weapon.projectile_scene == base_weapon.projectile_scene, "the copy still fires the same bullet")


func test_an_upgrade_changes_only_the_copies() -> void:
	var jump: float = base_tuning.jump_velocity
	var ammo: int = base_weapon.max_ammo
	check(RunState.add_upgrade(_stat_upgrade(&"double")), "the upgrade was taken")
	check_eq(RunState.player_tuning.jump_velocity, jump * 2.0, "the run's tuning changed")
	check_eq(RunState.weapon.max_ammo, ammo * 2, "the run's weapon changed")
	check_eq(base_tuning.jump_velocity, jump, "the tuning .tres is untouched")
	check_eq(base_weapon.max_ammo, ammo, "the weapon .tres is untouched")


func test_the_next_run_starts_from_the_resource_values() -> void:
	var jump: float = base_tuning.jump_velocity
	RunState.add_upgrade(_stat_upgrade(&"double"))
	Events.run_started.emit()
	check_eq(RunState.player_tuning.jump_velocity, jump, "upgrades do not carry over to the next run")
	check_eq(RunState.weapon.max_ammo, base_weapon.max_ammo, "ammo is back to normal")
	check_eq(RunState.upgrades.size(), 0, "no upgrades in the new run")
	check(not RunState.has_upgrade(&"double"), "has_upgrade forgets them too")


func test_every_run_gets_its_own_copy() -> void:
	var first: PlayerTuning = RunState.player_tuning
	Events.run_started.emit()
	check(RunState.player_tuning != first, "a new run makes a new copy")


func test_an_upgrade_can_be_taken_once_per_run() -> void:
	var jump: float = base_tuning.jump_velocity
	check(RunState.add_upgrade(_stat_upgrade(&"double")), "first time works")
	check(not RunState.add_upgrade(_stat_upgrade(&"double")), "the same id is refused (D-20)")
	check_eq(RunState.upgrades.size(), 1, "only one in the list")
	check_eq(RunState.player_tuning.jump_velocity, jump * 2.0, "applied once, not twice")


func test_has_upgrade_finds_a_behaviour_upgrade_by_id() -> void:
	check(not RunState.has_upgrade(&"marker"), "not taken yet")
	check(RunState.add_upgrade(_marker(&"marker")), "taken")
	check(RunState.has_upgrade(&"marker"), "found by id")
	check(not RunState.has_upgrade(&"other"), "other ids are not found")


func test_taking_an_upgrade_announces_it() -> void:
	changes = 0
	RunState.add_upgrade(_marker(&"marker"))
	check_eq(changes, 1, "upgrades_changed after taking one")
	RunState.add_upgrade(_marker(&"marker"))
	check_eq(changes, 1, "a refused upgrade announces nothing")


func test_reset_announces_cleared_upgrades() -> void:
	RunState.add_upgrade(_marker(&"marker"))
	changes = 0
	RunState.reset()
	check_eq(changes, 1, "upgrades_changed after the reset")


func test_a_null_upgrade_is_refused() -> void:
	check(not RunState.add_upgrade(null), "null is not an upgrade")


func test_the_resource_files_survive_a_whole_run_with_upgrades() -> void:
	# Contract: after a run with a stat upgrade, the .tres on disk still hold their original values.
	var jump: float = base_tuning.jump_velocity
	var ammo: int = base_weapon.max_ammo
	RunState.add_upgrade(_stat_upgrade(&"double"))
	Events.run_ended.emit(&"health")
	Events.run_started.emit()
	var fresh_tuning: PlayerTuning = ResourceLoader.load(TUNING_PATH, "", ResourceLoader.CACHE_MODE_IGNORE) as PlayerTuning
	var fresh_weapon: WeaponData = ResourceLoader.load(WEAPON_PATH, "", ResourceLoader.CACHE_MODE_IGNORE) as WeaponData
	check_eq(fresh_tuning.jump_velocity, jump, "player_tuning.tres on disk is unchanged")
	check_eq(fresh_weapon.max_ammo, ammo, "basic_blaster.tres on disk is unchanged")
