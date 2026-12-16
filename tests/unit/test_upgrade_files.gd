extends TestCase
## VS-13: the upgrades of the vertical slice built so far (GDD 3.9, D-22). One `.tres` each in `resources/upgrades/`,
## all in the pool a power-up room draws from. Contract with the choice panel and RunState:
## ids are unique, names and descriptions are English text, categories follow the GDD table.

const UPGRADES: Dictionary[StringName, int] = {
	&"blast_stomp": UpgradeData.Category.OFFENSIVE,
	&"spring_legs": UpgradeData.Category.MOBILITY,
	&"gem_reload": UpgradeData.Category.UTILITY,
	&"jet_brake": UpgradeData.Category.MOBILITY,
	&"extra_choice": UpgradeData.Category.UTILITY,
	&"drill_stomp": UpgradeData.Category.OFFENSIVE,
	&"gem_magnet": UpgradeData.Category.UTILITY,
	&"heavy_rounds": UpgradeData.Category.PROJECTILE,
	&"big_magazine": UpgradeData.Category.UTILITY,
	&"piercing_rounds": UpgradeData.Category.PROJECTILE,
	&"chain_break": UpgradeData.Category.OFFENSIVE,
	&"gem_shot": UpgradeData.Category.PROJECTILE,
	&"slow_moment": UpgradeData.Category.DEFENSIVE,
}
const POOL_PATH: String = "res://resources/upgrades/upgrade_pool.tres"


func _load(id: StringName) -> UpgradeData:
	return load("res://resources/upgrades/%s.tres" % id) as UpgradeData


func _is_ascii(text: String) -> bool:
	for i: int in text.length():
		if text.unicode_at(i) > 127:
			return false
	return true


func test_each_upgrade_has_its_own_file_with_the_right_id_and_category() -> void:
	for id: StringName in UPGRADES:
		var upgrade: UpgradeData = _load(id)
		check(upgrade != null, "%s.tres loads as an UpgradeData" % id)
		if upgrade == null:
			continue
		check_eq(upgrade.id, id, "%s has its own name as id" % id)
		check_eq(upgrade.category, UPGRADES[id], "%s is in the category of GDD 3.9" % id)


func test_every_upgrade_can_be_shown_on_the_panel() -> void:
	for id: StringName in UPGRADES:
		var upgrade: UpgradeData = _load(id)
		check(upgrade.display_name != "", "%s has a name" % id)
		check(upgrade.description != "", "%s has a description" % id)
		check(_is_ascii(upgrade.display_name + upgrade.description), "%s: plain English text (D-25)" % id)


func test_the_pool_holds_exactly_the_upgrades_built_so_far() -> void:
	var pool: UpgradePool = load(POOL_PATH) as UpgradePool
	check(pool != null, "the pool loads")
	var ids: Array[StringName] = []
	for upgrade: UpgradeData in pool.upgrades:
		ids.append(upgrade.id)
	ids.sort()
	var expected: Array[StringName] = []
	for id: StringName in UPGRADES:
		expected.append(id)
	expected.sort()
	check_eq(ids, expected, "the pool holds the upgrades listed above (the rest of the VS list is added one by one)")


func test_taking_each_upgrade_leaves_the_resource_files_alone() -> void:
	var tuning: PlayerTuning = load("res://resources/player/player_tuning.tres") as PlayerTuning
	var weapon: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	var jump: float = tuning.jump_velocity
	var bounce: float = tuning.bounce_scale
	var ratio: float = weapon.gem_reload_ratio
	var pierce: int = weapon.pierce
	var shot: int = weapon.gem_shot_damage
	RunState.set_bases(tuning, weapon)
	RunState.reset()
	for id: StringName in UPGRADES:
		RunState.add_upgrade(_load(id))
	check_eq(tuning.jump_velocity, jump, "player_tuning.tres untouched")
	check_eq(tuning.bounce_scale, bounce, "bounce scale untouched")
	check_eq(weapon.gem_reload_ratio, ratio, "basic_blaster.tres untouched")
	check_eq(weapon.pierce, pierce, "pierce in basic_blaster.tres untouched")
	check_eq(weapon.gem_shot_damage, shot, "gem shot in basic_blaster.tres untouched")
	RunState.reset()
