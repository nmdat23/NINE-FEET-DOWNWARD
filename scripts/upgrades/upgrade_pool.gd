class_name UpgradePool
extends Resource
## The upgrades a power-up room can offer (GDD 3.9). One `.tres`: `resources/upgrades/upgrade_pool.tres`.

@export var upgrades: Array[UpgradeData] = []


## Picks up to `count` different upgrades at random from `candidates`, skipping any whose id is
## already in `taken` (each upgrade once per run, D-20). Returns fewer than `count` when not
## enough are left. `rng` is passed in so tests can seed it.
static func pick(candidates: Array[UpgradeData], count: int, rng: RandomNumberGenerator,
		taken: Array[UpgradeData]) -> Array[UpgradeData]:
	var available: Array[UpgradeData] = []
	for upgrade: UpgradeData in candidates:
		if upgrade == null or _has_id(taken, upgrade.id) or _has_id(available, upgrade.id):
			continue
		available.append(upgrade)
	var picked: Array[UpgradeData] = []
	while picked.size() < count and not available.is_empty():
		var index: int = rng.randi_range(0, available.size() - 1)
		picked.append(available[index])
		available.remove_at(index)
	return picked


static func _has_id(list: Array[UpgradeData], id: StringName) -> bool:
	for upgrade: UpgradeData in list:
		if upgrade.id == id:
			return true
	return false
