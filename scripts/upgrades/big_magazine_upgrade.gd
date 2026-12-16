class_name BigMagazineUpgrade
extends UpgradeData
## Big magazine (extra upgrade, not in GDD 3.9): the gun holds more bullets.
##
## A stat upgrade: it raises `max_ammo` on the run's copy of WeaponData. WeaponMount notices the
## change through `RunState.upgrades_changed` and fills the new slots.

## Bullets added to the magazine (a proposal: 8 becomes 12).
@export var extra_ammo: int = 4


func apply(run_state: Node) -> void:
	var weapon: WeaponData = run_state.get("weapon") as WeaponData
	if weapon == null:
		return
	weapon.max_ammo += extra_ammo
