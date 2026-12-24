class_name StompRules
extends Resource
## Stomp tuning shared by every StompBox (D-06).

## Upward speed after a stomp, px/s. Equal to jump_velocity: holding the button
## keeps the full bounce, letting go cuts it like a jump (PlayerTuning.jump_cut).
@export var bounce_force: float = 330.0
## Sound of a stomp, played through the player (`Player.play_sfx`). Null = silent.
@export var sound: AudioStream

## Blast stomp upgrade (GDD 3.9): radius of the blast around the stomped enemy, px.
@export var blast_radius: float = 24.0
## Blast stomp upgrade: damage of the blast to every other enemy inside the radius. 15 kills a
## common enemy (D-19).
@export var blast_damage: int = 15
