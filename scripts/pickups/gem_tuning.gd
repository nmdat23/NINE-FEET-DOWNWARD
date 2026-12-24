class_name GemTuning
extends Resource
## Tuning of one kind of gem (FP-10). Values: docs/prototype_parameters.md 1.6.

## Gems added to the run when this gem is picked up (`Events.gem_collected`).
@export var amount: int = 1
## The gem starts flying to the player once the player is this close, px.
@export var magnet_radius: float = 48.0
## Seconds after spawning before the gem can be pulled, so the player sees it pop out first.
## Touching the gem still picks it up at once.
@export var magnet_delay: float = 0.25
## Speed the flight to the player starts at, px/s.
@export var magnet_start_speed: float = 250.0
## How fast the flight speeds up, px/s².
@export var magnet_acceleration: float = 800.0
## Top speed of the flight to the player, px/s. Above the player's max fall speed so it can catch up.
@export var magnet_speed: float = 600.0

@export_group("Toss")
## Upward speed when a gem pops out of an enemy or a breakable, px/s.
@export var toss_speed: float = 140.0
## Largest sideways speed of that pop, px/s. Each gem picks a random value in [-spread, spread].
@export var toss_spread: float = 100.0

@export_group("Falling")
## px/s².
@export var gravity: float = 250.0
## Terminal speed, px/s.
@export var max_fall_speed: float = 360.0
## Sideways slowdown while resting on the ground, px/s².
@export var ground_friction: float = 400.0
