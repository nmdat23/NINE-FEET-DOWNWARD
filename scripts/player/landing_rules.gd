class_name LandingRules
extends Resource
## What happens when the player touches down too fast (D-01, D-02, Q-01).
##
## Speeds in px/s, positive is down. Both thresholds must stay between ~337
## (landing from a standing jump) and max_fall_speed (480), see
## docs/prototype_parameters.md 2.2. "Above" means strictly greater than.

enum LandingMode {
	DAMAGE, # above safe_speed: lose hurt_damage health
	DEATH, # above safe_speed: die
	TIERED, # above safe_speed: lose health; above critical_speed: die
}

@export var mode: LandingMode = LandingMode.TIERED
@export var safe_speed: float = 400.0
## Only used in TIERED mode.
@export var critical_speed: float = 460.0
@export var hurt_damage: int = 1
