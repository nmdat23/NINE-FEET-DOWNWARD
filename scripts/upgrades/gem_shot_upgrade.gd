class_name GemShotUpgrade
extends UpgradeData
## Gem shot (GDD 3.9, #4): each gem collected fires one extra bullet downward, using no ammo.
##
## A stat upgrade: it sets `gem_shot_damage` on the run's copy of WeaponData. WeaponMount fires the
## bullets when it hears `Events.gem_collected`.

## Damage of each extra bullet (GDD 3.9: 10).
@export var shot_damage: int = 10


func apply(run_state: Node) -> void:
	var weapon: WeaponData = run_state.get("weapon") as WeaponData
	if weapon == null:
		return
	weapon.gem_shot_damage = maxi(weapon.gem_shot_damage, shot_damage)
