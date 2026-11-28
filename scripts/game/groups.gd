class_name Groups
extends RefCounted
## Group names of the runtime containers (TDD 4.1). Code never types these strings.
##
## A running scene has exactly one node in each group, set in its .tscn.

## Container for bullets (`World/Projectiles` in game.tscn).
const PROJECTILES: StringName = &"projectiles"
## Container for gems (`World/Pickups` in game.tscn).
const PICKUPS: StringName = &"pickups"
