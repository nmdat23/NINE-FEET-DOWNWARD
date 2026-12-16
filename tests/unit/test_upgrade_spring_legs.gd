extends TestCase
## VS-13, Spring legs (GDD 3.9 #8): jumps and stomp bounces are about 15% higher.

const SPRING_LEGS: UpgradeData = preload("res://resources/upgrades/spring_legs.tres")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var tuning: PlayerTuning


func _ready() -> void:
	var base: PlayerTuning = load("res://resources/player/player_tuning.tres") as PlayerTuning
	RunState.set_bases(base, load("res://resources/weapons/basic_blaster.tres") as WeaponData)
	RunState.reset()
	tuning = RunState.player_tuning


func _exit_tree() -> void:
	RunState.reset()


## Rise height of a launch at `speed` under `gravity`: v² / 2g.
func _height(speed: float) -> float:
	return speed * speed / (2.0 * tuning.gravity)


func test_jump_height_grows_by_fifteen_percent() -> void:
	var before: float = _height(tuning.jump_velocity)
	RunState.add_upgrade(SPRING_LEGS)
	check(is_equal_approx(_height(tuning.jump_velocity) / before, 1.15), "the jump reaches 15% higher")


func test_stomp_bounce_grows_by_fifteen_percent() -> void:
	var rules: StompRules = load("res://resources/enemies/stomp_rules.tres") as StompRules
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.tuning = tuning
	player.bounce(rules.bounce_force)
	var before: float = _height(-player.velocity.y)
	RunState.add_upgrade(SPRING_LEGS)
	player.bounce(rules.bounce_force)
	check(is_equal_approx(_height(-player.velocity.y) / before, 1.15), "the bounce reaches 15% higher")


func test_without_the_upgrade_nothing_changes() -> void:
	check_eq(tuning.bounce_scale, 1.0, "bounce is normal")
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.tuning = tuning
	player.bounce(330.0)
	check_eq(player.velocity.y, -330.0, "a bounce is exactly the stomp force")


func test_the_upgrade_is_gone_in_the_next_run() -> void:
	var jump: float = tuning.jump_velocity
	RunState.add_upgrade(SPRING_LEGS)
	Events.run_started.emit()
	check_eq(RunState.player_tuning.jump_velocity, jump, "a new run jumps at the normal height")
	check_eq(RunState.player_tuning.bounce_scale, 1.0, "and bounces normally")


func test_taking_it_twice_does_not_stack() -> void:
	var jump: float = tuning.jump_velocity
	RunState.add_upgrade(SPRING_LEGS)
	RunState.add_upgrade(SPRING_LEGS)
	check(is_equal_approx(tuning.jump_velocity, jump * sqrt(1.15)), "once per run (D-20)")
