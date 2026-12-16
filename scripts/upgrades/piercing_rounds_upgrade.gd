class_name PiercingRoundsUpgrade
extends UpgradeData
## Piercing rounds (GDD 3.9, #5): a bullet passes through one enemy before it is spent.
##
## A stat upgrade: it raises `pierce` on the run's copy of WeaponData. WeaponMount copies the
## number to each bullet, and PlayerBullet counts it down. Blocks and walls still stop the bullet.

## Enemies a bullet passes through. 1 = it hits one enemy and keeps flying to hit a second.
@export var pierce_count: int = 1


func apply(run_state: Node) -> void:
	var weapon: WeaponData = run_state.get("weapon") as WeaponData
	if weapon == null:
		return
	weapon.pierce += pierce_count
