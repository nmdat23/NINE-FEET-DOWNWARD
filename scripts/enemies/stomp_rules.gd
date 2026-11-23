class_name StompRules
extends Resource
## Stomp tuning shared by every StompBox (D-06, Q-08).

## Q-08: bounce up after a stomp, to have time to use the refilled ammo.
@export var bounce_enabled: bool = true
## Upward speed after a stomp, px/s. About half of jump_velocity (330).
@export var bounce_force: float = 165.0
