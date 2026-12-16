class_name HeavyRoundsUpgrade
extends UpgradeData
## Heavy rounds (extra upgrade, not in GDD 3.9): the gun hits harder.
##
## A stat upgrade: it multiplies `damage` and `frenzy_damage` on the run's copy of WeaponData.
## WeaponMount reads both fields for every bullet it fires, so nothing else changes.

## Damage multiplier (a proposal). 1.5 turns 10 into 15 and Frenzy's 15 into 23.
@export var damage_scale: float = 1.5


func apply(run_state: Node) -> void:
	var weapon: WeaponData = run_state.get("weapon") as WeaponData
	if weapon == null:
		return
	weapon.damage = roundi(float(weapon.damage) * damage_scale)
	weapon.frenzy_damage = roundi(float(weapon.frenzy_damage) * damage_scale)
