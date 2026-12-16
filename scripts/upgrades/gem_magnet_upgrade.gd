class_name GemMagnetUpgrade
extends UpgradeData
## Gem magnet (extra upgrade, not in GDD 3.9): gems fly to the cat from farther away.
##
## A stat upgrade, but the number goes to RunState, not to a copy of GemTuning: gems belong to
## neither the cat nor the weapon. Gems read `RunState.gem_magnet_scale`. It never changes how many
## gems the cat gets, so SaveData and the streak are untouched.

## Multiplier of the magnet radius (a proposal): 2.0 turns 48 px into 96 px.
@export var radius_scale: float = 2.0


func apply(run_state: Node) -> void:
	run_state.set("gem_magnet_scale", radius_scale)
