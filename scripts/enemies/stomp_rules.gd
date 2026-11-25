class_name StompRules
extends Resource
## Stomp tuning shared by every StompBox (spec 3.5).

## Upward speed after a stomp, px/s. Equal to jump_velocity: holding the button
## keeps the full bounce, letting go cuts it like a jump (PlayerTuning.jump_cut).
@export var bounce_force: float = 330.0
