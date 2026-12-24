class_name CharacterClass
extends Resource
## One character class: the numbers that differ between the cats a run can start with.
##
## One `.tres` per class in `resources/classes/`. RunState copies the numbers at the start of each
## run (`RunState.reset()`), so a class never changes a `.tres` of the weapon or the player.
## Not in GDD 3.9 yet: the four classes and their numbers are proposals for the Lead.

## Unique name. Lower snake_case.
@export var id: StringName = &""
## Shown on the class screen. English (D-25).
@export var display_name: String = ""
## One line under the name. English (D-25).
@export_multiline var description: String = ""
## Health the cat starts the run with, and its maximum.
@export var max_health: int = 3
## Multiplier of the weapon's damage and Frenzy damage, rounded (never below 1).
@export var damage_scale: float = 1.0
## Chance, from 0 to 1, that killing an enemy gives back `kill_heal_amount` health.
@export_range(0.0, 1.0, 0.01) var kill_heal_chance: float = 0.0
## Health given back by a kill that heals.
@export var kill_heal_amount: int = 1
## Multiplier of the number of gems every gem dropper drops, rounded.
@export var gem_drop_scale: float = 1.0
## Multiplier of the chance of power-up rooms and shops (not big gem rooms) in the level.
## 1.0 = as GDD 3.8 and 3.9 say; 0.5 = half as likely.
@export_range(0.0, 1.0, 0.05) var room_chance_scale: float = 1.0
