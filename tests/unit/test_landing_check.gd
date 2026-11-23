extends TestCase


func _landing_with(mode: LandingRules.LandingMode) -> LandingCheck:
	var rules: LandingRules = LandingRules.new()
	rules.mode = mode
	var landing: LandingCheck = LandingCheck.new()
	landing.rules = rules
	add_child(landing)
	return landing


func test_tiered() -> void:
	var landing: LandingCheck = _landing_with(LandingRules.LandingMode.TIERED)
	check_eq(landing.evaluate_impact(337.0), LandingCheck.Result.SAFE, "standing jump")
	check_eq(landing.evaluate_impact(400.0), LandingCheck.Result.SAFE, "at safe_speed")
	check_eq(landing.evaluate_impact(401.0), LandingCheck.Result.HURT, "just above safe")
	check_eq(landing.evaluate_impact(460.0), LandingCheck.Result.HURT, "at critical_speed")
	check_eq(landing.evaluate_impact(461.0), LandingCheck.Result.LETHAL, "just above critical")
	check_eq(landing.evaluate_impact(480.0), LandingCheck.Result.LETHAL, "terminal speed")


func test_damage_mode_never_kills() -> void:
	var landing: LandingCheck = _landing_with(LandingRules.LandingMode.DAMAGE)
	check_eq(landing.evaluate_impact(400.0), LandingCheck.Result.SAFE)
	check_eq(landing.evaluate_impact(401.0), LandingCheck.Result.HURT)
	check_eq(landing.evaluate_impact(480.0), LandingCheck.Result.HURT)


func test_death_mode_kills_above_safe() -> void:
	var landing: LandingCheck = _landing_with(LandingRules.LandingMode.DEATH)
	check_eq(landing.evaluate_impact(400.0), LandingCheck.Result.SAFE)
	check_eq(landing.evaluate_impact(401.0), LandingCheck.Result.LETHAL)


func test_default_resource_values() -> void:
	var rules: LandingRules = load("res://resources/player/landing_rules.tres") as LandingRules
	check_eq(rules.mode, LandingRules.LandingMode.TIERED)
	check_eq(rules.safe_speed, 400.0)
	check_eq(rules.critical_speed, 460.0)
	check_eq(rules.hurt_damage, 1)
