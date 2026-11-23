class_name LandingCheck
extends Node
## Judges a touchdown speed against LandingRules. Pure: it changes nothing.
## The player applies the result in Player.resolve_impact().

## Ordered from mildest to worst, so results can be compared with < and >.
enum Result { SAFE, HURT, LETHAL }

@export var rules: LandingRules


func evaluate_impact(speed: float) -> Result:
	if speed <= rules.safe_speed:
		return Result.SAFE
	match rules.mode:
		LandingRules.LandingMode.DAMAGE:
			return Result.HURT
		LandingRules.LandingMode.DEATH:
			return Result.LETHAL
	return Result.LETHAL if speed > rules.critical_speed else Result.HURT
