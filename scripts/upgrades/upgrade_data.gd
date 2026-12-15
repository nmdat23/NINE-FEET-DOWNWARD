class_name UpgradeData
extends Resource
## One run upgrade (GDD 3.9, D-22, TDD 8). One `.tres` per upgrade in `resources/upgrades/`.
##
## An upgrade improves the cat for the current run only. Two kinds:
## - Stat upgrades override apply() and change the run's COPIES of WeaponData and PlayerTuning
##   (RunState.weapon, RunState.player_tuning). Never the `.tres` files themselves.
## - Behaviour upgrades keep the default apply() and are asked for where they act:
##   `RunState.has_upgrade(&"blast_stomp")`. Each one hooks into exactly one place.
## The power-up room and the shop panel only call RunState.add_upgrade().

enum Category { OFFENSIVE, PROJECTILE, DEFENSIVE, MOBILITY, UTILITY }

## Unique name, used by RunState.has_upgrade(). Lower snake_case.
@export var id: StringName = &""
@export var category: Category = Category.UTILITY
## Shown on the choice panel. English (D-25).
@export var display_name: String = ""
## Shown under the name on the choice panel. English (D-25).
@export_multiline var description: String = ""
## Drawn on the choice panel and the HUD. Empty until the Artist's icons exist (VS-32).
@export var icon: Texture2D


## Called once by RunState.add_upgrade() when the player takes the upgrade.
## `run_state` is the RunState autoload. Stat upgrades change its run copies here.
## Does nothing by default, which is right for behaviour upgrades.
func apply(_run_state: Node) -> void:
	pass
