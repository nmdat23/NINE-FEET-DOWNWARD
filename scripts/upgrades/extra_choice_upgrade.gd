class_name ExtraChoiceUpgrade
extends UpgradeData
## Extra choice (GDD 3.9, #13): power-up rooms offer one more upgrade (4 instead of 3).
##
## A stat upgrade, but the number it changes lives in RunState itself (`extra_choices`), because
## neither the player's tuning nor the weapon has anything to do with a room's offer.
## PowerUpStation adds `RunState.extra_choices` to its own `choice_count` when it opens.

## Slots added to every power-up room's offer. 1 = 4 instead of 3 (GDD 3.9).
@export var extra_slots: int = 1


func apply(run_state: Node) -> void:
	var current: Variant = run_state.get("extra_choices")
	if typeof(current) != TYPE_INT:
		return
	run_state.set("extra_choices", int(current) + extra_slots)
