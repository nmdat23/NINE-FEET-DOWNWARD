extends TestCase
## Default rules: TIERED, safe 400, critical 460, hurt_damage 1.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")


func _spawn() -> Player:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	# No invulnerability, so only the one-impact-per-frame rule can block a second hit.
	player.health.invulnerable_time = 0.0
	return player


func test_safe_landing_keeps_health() -> void:
	var player: Player = _spawn()
	check_eq(player.resolve_impact(350.0), LandingCheck.Result.SAFE)
	check_eq(player.health.current, 3)


func test_hurt_landing_costs_one_health() -> void:
	var player: Player = _spawn()
	check_eq(player.resolve_impact(430.0), LandingCheck.Result.HURT)
	check_eq(player.health.current, 2)
	check(not player.is_dead, "hurt landing should not kill at 3 health")


func test_lethal_landing_kills_with_cause() -> void:
	var player: Player = _spawn()
	var causes: Array[StringName] = []
	player.died.connect(func(cause: StringName) -> void: causes.append(cause))
	check_eq(player.resolve_impact(480.0), LandingCheck.Result.LETHAL)
	check(player.is_dead, "lethal landing should kill")
	check_eq(causes[0] if causes.size() > 0 else &"", &"critical_landing")
	check_eq(player.health.current, 3, "lethal bypasses health")


func test_second_impact_in_same_frame_is_not_counted_twice() -> void:
	var player: Player = _spawn()
	player.resolve_impact(430.0)
	player.resolve_impact(430.0)
	check_eq(player.health.current, 2)


func test_bigger_impact_in_same_frame_upgrades_to_lethal() -> void:
	var player: Player = _spawn()
	player.resolve_impact(430.0)
	check_eq(player.resolve_impact(480.0), LandingCheck.Result.LETHAL)
	check(player.is_dead, "upgrade from HURT to LETHAL should kill")


func test_impacts_frames_apart_count_separately() -> void:
	var player: Player = _spawn()
	player.resolve_impact(430.0)
	for i: int in 3:
		await get_tree().physics_frame
	player.resolve_impact(430.0)
	check_eq(player.health.current, 1)
