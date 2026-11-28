extends TestCase

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")


func _spawn() -> Player:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	return player


func test_player_starts_with_three_health() -> void:
	var player: Player = _spawn()
	check_eq(player.health.current, 3)
	check_eq(player.health.invulnerable_time, 1.0)


func test_take_damage_reduces_player_health() -> void:
	var player: Player = _spawn()
	check(player.take_damage(1), "damage should apply")
	check_eq(player.health.current, 2)


func test_health_zero_kills_with_cause_health() -> void:
	var player: Player = _spawn()
	var causes: Array[StringName] = []
	player.died.connect(func(cause: StringName) -> void: causes.append(cause))
	player.take_damage(3)
	check(player.is_dead, "player should be dead")
	check_eq(causes.size(), 1)
	check_eq(causes[0] if causes.size() > 0 else &"", &"health")


func test_no_damage_after_death() -> void:
	var player: Player = _spawn()
	player.die(&"test")
	check(not player.take_damage(1), "dead player should not take damage")
	check_eq(player.health.current, 3)


func test_health_change_reaches_events() -> void:
	var player: Player = _spawn()
	var seen: Array[int] = []
	var listener: Callable = func(current: int, _maximum: int) -> void: seen.append(current)
	Events.player_health_changed.connect(listener)
	player.take_damage(1)
	Events.player_health_changed.disconnect(listener)
	check(seen.has(2), "Events.player_health_changed should report 2")


func test_die_does_not_emit_run_ended() -> void:
	var player: Player = _spawn()
	var ended: Array[StringName] = []
	var listener: Callable = func(cause: StringName) -> void: ended.append(cause)
	Events.run_ended.connect(listener)
	var died: Array[StringName] = []
	player.died.connect(func(cause: StringName) -> void: died.append(cause))
	player.die(&"health")
	Events.run_ended.disconnect(listener)
	check_eq(died.size(), 1, "died is emitted once")
	check_eq(ended.size(), 0, "the player never ends the run, game.gd does (TDD 2.4)")
