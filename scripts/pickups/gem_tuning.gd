class_name GemTuning
extends Resource
## Tuning of one kind of gem (FP-10). Values: docs/prototype_parameters.md 1.6.

## Gems added to the run when this gem is picked up (`Events.gem_collected`).
@export var amount: int = 1
## The gem starts flying to the player once the player is this close, px.
@export var magnet_radius: float = 48.0
## Speed of the flight to the player, px/s. Above the player's max fall speed so it can catch up.
@export var magnet_speed: float = 600.0

@export_group("Toss")
## Upward speed when a gem pops out of an enemy or a breakable, px/s.
@export var toss_speed: float = 140.0
## Largest sideways speed of that pop, px/s. Each gem picks a random value in [-spread, spread].
@export var toss_spread: float = 50.0

@export_group("Falling")
## px/s².
@export var gravity: float = 600.0
## Terminal speed, px/s.
@export var max_fall_speed: float = 360.0
## Sideways slowdown while resting on the ground, px/s².
@export var ground_friction: float = 400.0
