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



func test_a_hit_from_the_side_knocks_the_cat_away_and_up() -> void:
	var player: Player = _spawn()
	player.position = Vector2(100, 0)
	check(player.take_damage(1, Vector2(90, 0)), "damage should apply")
	check_eq(player.velocity.x, player.tuning.hurt_knockback, "pushed away from the source, to the right")
	check_eq(player.velocity.y, -player.tuning.hurt_hop, "hops up")


func test_a_hit_from_the_right_pushes_left() -> void:
	var player: Player = _spawn()
	player.position = Vector2(100, 0)
	player.take_damage(1, Vector2(110, 0))
	check_eq(player.velocity.x, -player.tuning.hurt_knockback)


func test_a_hit_without_a_source_does_not_push() -> void:
	var player: Player = _spawn()
	player.take_damage(1)
	check_eq(player.velocity, Vector2.ZERO, "spikes bounce the cat themselves")


func test_an_ignored_hit_does_not_push() -> void:
	var player: Player = _spawn()
	player.take_damage(1)
	check(not player.take_damage(1, Vector2(-50, 0)), "invulnerable")
	check_eq(player.velocity, Vector2.ZERO)


func test_a_lethal_hit_does_not_push() -> void:
	var player: Player = _spawn()
	player.take_damage(player.health.current, Vector2(-50, 0))
	check_eq(player.velocity, Vector2.ZERO)


# --- Hurt sound ---

func _hurt_sounds() -> Array[Node]:
	return get_tree().get_nodes_in_group(OneShotSfx.GROUP)


func _clear_sounds() -> void:
	for node: Node in _hurt_sounds():
		node.free()


func test_the_player_has_a_hurt_sound() -> void:
	var player: Player = _spawn()
	check(player.hurt_sound != null, "the cat has a hurt sound")


func test_losing_health_plays_the_hurt_sound_on_the_sfx_bus() -> void:
	_clear_sounds()
	var player: Player = _spawn()
	check(player.take_damage(1), "hurt")
	await get_tree().process_frame
	var sounds: Array[Node] = _hurt_sounds()
	check_eq(sounds.size(), 1, "one hurt sound")
	if sounds.size() == 1:
		var voice: AudioStreamPlayer = sounds[0] as AudioStreamPlayer
		check(voice.stream == player.hurt_sound, "it is the hurt sound")
		check_eq(voice.bus, &"SFX", "on the SFX bus, so the volume setting works")
	_clear_sounds()


func test_the_hit_that_kills_also_makes_the_sound() -> void:
	_clear_sounds()
	var player: Player = _spawn()
	player.health.invulnerable_time = 0.0
	player.take_damage(1)
	player.take_damage(1)
	player.take_damage(1)
	await get_tree().process_frame
	check(player.is_dead, "the cat is dead")
	check_eq(_hurt_sounds().size(), 3, "three hits, three sounds, the last one too")
	_clear_sounds()


func test_a_hit_during_invulnerability_makes_no_sound() -> void:
	_clear_sounds()
	var player: Player = _spawn()
	player.take_damage(1)
	check(not player.take_damage(1), "the second hit is ignored")
	await get_tree().process_frame
	check_eq(_hurt_sounds().size(), 1, "only the first hit was heard")
	_clear_sounds()


func test_a_cat_without_a_hurt_sound_is_silent_and_still_hurt() -> void:
	_clear_sounds()
	var player: Player = _spawn()
	player.hurt_sound = null
	check(player.take_damage(1), "hurt")
	await get_tree().process_frame
	check_eq(_hurt_sounds().size(), 0, "no sound set: silent")
	check_eq(player.health.current, 2, "health still went down")
