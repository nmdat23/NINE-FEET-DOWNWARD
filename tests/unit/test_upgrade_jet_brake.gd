extends TestCase
## VS-13, Jet brake (GDD 3.9 #9): with no ammo, holding the button brakes the fall continuously,
## like a jetpack, instead of the small repeated dry brake (D-16).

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
	check_eq(player.tuning.jet_brake_max_rise, 0.0, "it hovers but does not climb")


func test_holding_the_button_slows_a_fall_every_tick() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	# The first awaited frame returns before the player's own tick has run, so wait for two.
	await _hold(2)
	var after_one: float = player.velocity.y
	await _frames(10)
	check(after_one < 400.0, "braking started at the first tick, vy = %f" % after_one)
	check(player.velocity.y < after_one, "and kept braking while held, vy = %f" % player.velocity.y)


func test_holding_long_enough_hovers_the_cat() -> void:
	_spawn(true)
	RunState.add_upgrade(JET_BRAKE)
	player.velocity.y = 400.0
	await _hold(90)
	check(absf(player.velocity.y) < 20.0, "the fall stopped, vy = %f" % player.velocity.y)
	check(player.velocity.y > -player.tuning.jet_brake_max_rise - 1.0, "and it did not climb")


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
	check(player.velocity.y > 100.0, "falling again after letting go, vy = %f" % player.velocity.y)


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
