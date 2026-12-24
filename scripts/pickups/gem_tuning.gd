class_name GemTuning
extends Resource
## Tuning of one kind of gem (FP-10). Values: docs/prototype_parameters.md 1.6.

## Gems added to the run when this gem is picked up (`Events.gem_collected`).
@export var amount: int = 1
## The gem starts flying to the player once the player is this close, px.
@export var magnet_radius: float = 48.0
## Speed of the flight to the player, px/s. Above the player's max fall speed so it can catch up.
@export var magnet_speed: float = 600.0

@export_group("Sound")
## Sound of picking up a gem. Null = silent.
@export var collect_sound: AudioStream
## Shortest time between two pickup sounds, seconds. Gems picked up closer than this make no
## sound of their own, so a vein of 30 gems is not 30 sounds at once.
@export var collect_sound_interval: float = 0.04
## The pitch rises by this much (a fraction of the original) for each gem of the gem streak, so a
## long streak sounds higher (D-09).
@export var collect_pitch_step: float = 0.015
## The streak stops raising the pitch after this many gems.
@export var collect_pitch_max_streak: int = 30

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
