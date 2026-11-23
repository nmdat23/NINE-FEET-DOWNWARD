extends TestCase

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")


func _make() -> DangerIndicator:
	var indicator: DangerIndicator = DangerIndicator.new()
	add_child(indicator)
	return indicator


func test_hidden_when_safe() -> void:
	var indicator: DangerIndicator = _make()
	indicator.set_level(LandingCheck.Result.SAFE)
	check(not indicator.visible, "hidden when safe")
	check_eq(indicator.marker_count(), 0)


func test_one_marker_when_hurt() -> void:
	var indicator: DangerIndicator = _make()
	indicator.set_level(LandingCheck.Result.HURT)
	check(indicator.visible, "visible when hurt")
	check_eq(indicator.marker_count(), 1)


func test_two_markers_when_lethal() -> void:
	var indicator: DangerIndicator = _make()
	indicator.set_level(LandingCheck.Result.LETHAL)
	check_eq(indicator.marker_count(), 2)


func test_player_shows_lethal_at_terminal_speed() -> void:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	var indicator: DangerIndicator = player.get_node("DangerIndicator") as DangerIndicator
	check_eq(indicator.level, LandingCheck.Result.SAFE, "safe at spawn")
	for i: int in 120:
		await get_tree().physics_frame
		if player.velocity.y >= 470.0:
			break
	await get_tree().physics_frame
	check_eq(indicator.level, LandingCheck.Result.LETHAL, "lethal when falling at 480")
