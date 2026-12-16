extends TestCase
## VS-12: a power-up room draws different upgrades at random and never offers one the run
## already has (GDD 3.9, D-20).


func _upgrade(id: StringName) -> UpgradeData:
	var upgrade: UpgradeData = UpgradeData.new()
	upgrade.id = id
	return upgrade


func _list(ids: Array[StringName]) -> Array[UpgradeData]:
	var list: Array[UpgradeData] = []
	for id: StringName in ids:
		list.append(_upgrade(id))
	return list


func _ids(list: Array[UpgradeData]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for upgrade: UpgradeData in list:
		ids.append(upgrade.id)
	return ids


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_picks_the_requested_number_of_different_upgrades() -> void:
	var pool: Array[UpgradeData] = _list([&"a", &"b", &"c", &"d", &"e"])
	for seed_value: int in 20:
		var picked: Array[UpgradeData] = UpgradePool.pick(pool, 3, _rng(seed_value), [] as Array[UpgradeData])
		check_eq(picked.size(), 3, "three upgrades (seed %d)" % seed_value)
		var ids: Array[StringName] = _ids(picked)
		check_eq(ids.size(), _unique(ids).size(), "no upgrade twice in one offer (seed %d)" % seed_value)


func _unique(ids: Array[StringName]) -> Array[StringName]:
	var seen: Array[StringName] = []
	for id: StringName in ids:
		if not seen.has(id):
			seen.append(id)
	return seen


func test_never_offers_a_taken_upgrade() -> void:
	var pool: Array[UpgradeData] = _list([&"a", &"b", &"c", &"d", &"e"])
	var taken: Array[UpgradeData] = _list([&"a", &"c"])
	for seed_value: int in 30:
		var ids: Array[StringName] = _ids(UpgradePool.pick(pool, 3, _rng(seed_value), taken))
		check(not ids.has(&"a") and not ids.has(&"c"), "taken upgrades stay out (seed %d)" % seed_value)
		check_eq(ids.size(), 3, "the rest still fills three slots (seed %d)" % seed_value)


func test_offers_fewer_when_few_are_left() -> void:
	var pool: Array[UpgradeData] = _list([&"a", &"b", &"c"])
	var taken: Array[UpgradeData] = _list([&"a"])
	check_eq(UpgradePool.pick(pool, 3, _rng(1), taken).size(), 2, "only two are left to offer")


func test_nothing_left_offers_nothing() -> void:
	var pool: Array[UpgradeData] = _list([&"a"])
	check_eq(UpgradePool.pick(pool, 3, _rng(1), _list([&"a"])).size(), 0, "everything is taken")
	check_eq(UpgradePool.pick([] as Array[UpgradeData], 3, _rng(1), [] as Array[UpgradeData]).size(), 0, "an empty pool offers nothing")


func test_the_same_seed_gives_the_same_offer() -> void:
	var pool: Array[UpgradeData] = _list([&"a", &"b", &"c", &"d", &"e", &"f"])
	var first: Array[StringName] = _ids(UpgradePool.pick(pool, 3, _rng(42), [] as Array[UpgradeData]))
	var second: Array[StringName] = _ids(UpgradePool.pick(pool, 3, _rng(42), [] as Array[UpgradeData]))
	check_eq(first, second, "picking is deterministic for a seed (testable)")


func test_every_upgrade_can_show_up() -> void:
	var pool: Array[UpgradeData] = _list([&"a", &"b", &"c", &"d"])
	var seen: Array[StringName] = []
	var rng: RandomNumberGenerator = _rng(5)
	for i: int in 80:
		for id: StringName in _ids(UpgradePool.pick(pool, 2, rng, [] as Array[UpgradeData])):
			if not seen.has(id):
				seen.append(id)
	check_eq(seen.size(), 4, "random picking reaches all four upgrades")


func test_a_repeated_id_in_the_pool_is_offered_once() -> void:
	var pool: Array[UpgradeData] = _list([&"a", &"a", &"b"])
	check_eq(UpgradePool.pick(pool, 3, _rng(1), [] as Array[UpgradeData]).size(), 2, "one slot per id")
