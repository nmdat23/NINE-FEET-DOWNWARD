extends TestCase
## VS-13, Jet brake (GDD 3.9 #9): with no ammo, holding the button brakes the fall continuously,
## like a jetpack, instead of the small repeated dry brake (D-16). The first press in a fall kicks the
## cat up a short way, then it floats down slowly: it does not hover.

const JET_BRAKE: UpgradeData = preload("res://resources/upgrades/jet_brake.tres")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var weapon: WeaponMount
var dry_brakes: int = 0


func _exit_tree() -> void:
	Input.action_release("jump")
	RunState.reset()


func _on_dry_braked() -> void:
	dry_brakes += 1


func _spawn(empty: bool) -> void:
	RunState.reset()
	add_container(Groups.PROJECTILES)
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	weapon = player.get_node("WeaponMount") as WeaponMount
	if empty:
		weapon.ammo = 0
	player.dry_braked.connect(_on_dry_braked)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


## Starts a held press in the air, then lets `count` ticks pass.
func _hold(count: int) -> void:
	Input.action_press("jump")
	await _frames(count)


func test_defaults() -> void:
	_spawn(true)
	check_eq(player.tuning.jet_brake_decel, 1500.0, "proposed decel")
	check(player.tuning.jet_brake_decel > player.tuning.gravity, "stronger than gravity, so it can brake")
	check_eq(player.tuning.jet_brake_fall_speed, 60.0, "proposed slow fall speed")
	check(player.tuning.jet_brake_fall_speed > 0.0, "the cat keeps falling, it does not hover")
	check(player.tuning.jet_brake_fall_speed < player.tuning.max_fall_speed, "slower than a normal fall")
	check_eq(player.tuning.jet_brake_lift_speed, 200.0, "proposed lift speed")


func test_holding_the_button_kicks_the_cat_up_at_once() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	# The first awaited frame returns before the player's own tick has run, so wait for two.
	await _hold(2)
	check(player.velocity.y < 0.0, "a fast fall turns into a rise, vy = %f" % player.velocity.y)


func test_the_rise_is_short() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	await _hold(2)
	var start_y: float = player.global_position.y
	var highest: float = start_y
	for i: int in 40:
		await get_tree().physics_frame
		highest = minf(highest, player.global_position.y)
	var rise: float = start_y - highest
	check(rise > 5.0, "the cat rose a little, %f px" % rise)
	check(rise < 40.0, "but only a short way, %f px" % rise)


func test_after_the_rise_the_cat_floats_down_slowly() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	await _hold(90)
	var slow: float = player.tuning.jet_brake_fall_speed
	check(absf(player.velocity.y - slow) < 20.0, "it fell at the brake speed, vy = %f" % player.velocity.y)
	check(player.velocity.y > 0.0, "and it is still falling, vy = %f" % player.velocity.y)


func test_the_cat_keeps_sinking_while_it_floats() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	await _hold(60)
	var y_before: float = player.global_position.y
	await _frames(30)
	# 30 ticks at 60 px/s is about 30 px, so ask for half of that.
	check(player.global_position.y > y_before + 15.0, "it moved down, not hovering: y %f -> %f" % [y_before, player.global_position.y])


func test_the_kick_happens_once_per_fall() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	await _hold(60)
	Input.action_release("jump")
	await _frames(3)
	await _hold(2)
	check(player.velocity.y > 0.0, "a second press in the same fall does not lift again, vy = %f" % player.velocity.y)


func test_a_bounce_gives_the_kick_back() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	await _hold(30)
	Input.action_release("jump")
	await _frames(3)
	player.bounce(50.0)
	await _hold(2)
	check(player.velocity.y < -100.0, "kicked up again after a bounce, vy = %f" % player.velocity.y)


func test_a_faster_rise_is_not_cut() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = -300.0
	await _hold(3)
	check(player.velocity.y < -200.0, "still rising fast, vy = %f" % player.velocity.y)


func test_it_does_not_use_the_dry_brake() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	await _hold(30)
	check_eq(dry_brakes, 0, "the small repeated brake is replaced")


func test_releasing_the_button_lets_the_cat_fall_again() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	await _hold(60)
	Input.action_release("jump")
	await _frames(20)
	check(player.velocity.y > player.tuning.jet_brake_fall_speed + 100.0, "falling fast again after letting go, vy = %f" % player.velocity.y)


func test_without_the_upgrade_the_dry_brake_is_unchanged() -> void:
	_spawn(true)
	player.velocity.y = 400.0
	await _hold(40)
	check(dry_brakes >= 1, "dry brakes still happen")
	check(player.velocity.y > 100.0, "a few dry brakes do not stop a fall, vy = %f" % player.velocity.y)


func test_with_ammo_the_upgrade_changes_nothing() -> void:
	_spawn(false)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	await _hold(2)
	check(weapon.ammo < weapon.data.max_ammo, "the button fires while there is ammo")
