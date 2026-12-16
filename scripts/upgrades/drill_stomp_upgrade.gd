class_name DrillStompUpgrade
extends UpgradeData
## Drill stomp (extra upgrade, not in GDD 3.9): landing on a breakable block breaks it.
##
## A behaviour upgrade: `Player` asks `RunState.has_upgrade(&"drill_stomp")` right after a landing.
## The damage goes to RunState so the player does not need to know this class.

## Damage dealt to the block under the cat. High enough to break any block (a proposal).
@export var damage: int = 100


func apply(run_state: Node) -> void:
	run_state.set("drill_stomp_damage", damage)
