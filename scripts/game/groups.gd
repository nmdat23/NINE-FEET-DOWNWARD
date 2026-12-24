class_name Groups
extends RefCounted
## Group names of the runtime containers (TDD 4.1). Code never types these strings.
##
## A running scene has exactly one node in each group, set in its .tscn.

## Container for bullets (`World/Projectiles` in game.tscn).
const PROJECTILES: StringName = &"projectiles"
## Container for gems (`World/Pickups` in game.tscn).
const PICKUPS: StringName = &"pickups"
## The one choice panel (`ChoicePanel` in game.tscn, TDD 4.4). Power-up rooms and shops open it.
const CHOICE_PANEL: StringName = &"choice_panel"
## Container for visual effects: flashes, smoke, debris, sparks, the turtle's shell
## (`World/Effects` in game.tscn, TDD 4.1, 5.9).
const EFFECTS: StringName = &"effects"
