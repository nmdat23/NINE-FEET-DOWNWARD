extends TestCase

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")


## Holds `fire` for 30 physics frames (0.5 s) while airborne and counts shots.
func _count_shots(hold_to_fire: bool) -> int:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	# Copy, so the shared player_tuning.tres stays untouched for other tests.
	player.tuning = player.tuning.duplicate() as PlayerTuning
	player.tuning.hold_to_fire = hold_to_fire
	add_child(player)
	var shots: Array[int] = [0]
	player.shot_fired.connect(func() -> void: shots[0] += 1)
	await get_tree().physics_frame
	Input.action_press("fire")
	for i: int in 30:
		await get_tree().physics_frame
	Input.action_release("fire")
	return shots[0]


func test_tap_mode_fires_once_per_press() -> void:
	var shots: int = await _count_shots(false)
	check_eq(shots, 1)


func test_hold_mode_keeps_firing() -> void:
	var shots: int = await _count_shots(true)
	check(shots >= 3, "expected at least 3 shots in 0.5 s at 8 shots/s, got %d" % shots)
