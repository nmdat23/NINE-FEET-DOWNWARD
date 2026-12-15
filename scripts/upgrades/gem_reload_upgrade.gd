class_name GemReloadUpgrade
extends UpgradeData
## Gem reload (GDD 3.9, #10): collecting gems refills ammo by half the gems collected.
##
## A stat upgrade: it sets `gem_reload_ratio` on the run's copy of WeaponData. The weapon does the
## refilling itself when it hears `Events.gem_collected` (WeaponMount).

## Shots refilled per gem. 0.5 = 2 gems give 1 shot, so a common enemy's 3 gems give back 1-2 shots.
@export var ammo_per_gem: float = 0.5


func apply(run_state: Node) -> void:
	var weapon: WeaponData = run_state.get("weapon") as WeaponData
	if weapon == null:
		return
	weapon.gem_reload_ratio += ammo_per_gem
