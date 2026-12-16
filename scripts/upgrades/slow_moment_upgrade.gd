class_name SlowMomentUpgrade
extends UpgradeData
## Slow moment (GDD 3.9, #7): taking damage slows everything around the cat for about 1 s.
##
## A stat upgrade, but the numbers go to RunState, not to a copy of the tuning: the world's speed
## belongs to neither the cat nor the weapon. `Player` starts the slowdown when she is hurt and
## alive, and the enemies read `RunState.world_speed`. The cat herself is never slowed.

## Seconds the world stays slow after a hit (GDD 3.9: about 1 s).
@export var duration: float = 1.0
## Speed of the world during the slow moment, as a share of normal. 0.4 = 40% (a proposal).
@export_range(0.05, 1.0) var world_scale: float = 0.4


func apply(run_state: Node) -> void:
	run_state.set("slow_moment_duration", duration)
	run_state.set("slow_moment_scale", world_scale)
