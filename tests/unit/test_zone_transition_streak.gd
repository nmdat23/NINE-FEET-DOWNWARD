extends TestCase
## The fall between two zones must not cost the player the gem streak or Frenzy (GDD D-35):
## no gem can be collected there, so game.gd holds the timers of RunState.

const GAME_SCENE: PackedScene = preload("res://scenes/game/game.tscn")


func _exit_tree() -> void:
	Game.reset_intro_flags()
	HitStop.reset()
	RunState.hold_timers(false)
	RunState.reset()


## A game that starts straight in zone 1 and falls between zones without an upgrade choice.
func _spawn() -> Game:
	Game._skip_menu_once = true
	Game._skip_tutorial_once = true
	var game: Game = GAME_SCENE.instantiate() as Game
	game.offer_power_up_on_zone_transition = false
	add_child(game)
	return game


## Puts the cat on the floor of the zone and reports the landing.
func _land_at_the_bottom(game: Game) -> void:
	var stack: ChunkStack = game.get_node("World/LevelChunks") as ChunkStack
	var player: Player = game.get_node("World/Player") as Player
	player.global_position = Vector2(112, float(stack.bottom_y()))
	player.landed.emit(0.0)


func test_the_streak_waits_through_the_whole_transition() -> void:
	var game: Game = _spawn()
	Events.gem_collected.emit(RunState.streak_tuning.frenzy_threshold)
	_land_at_the_bottom(game)
	var before: float = RunState.streak_time_left
	var deadline: int = Time.get_ticks_msec() + 10000
	while game._transitioning_zone and Time.get_ticks_msec() < deadline:
		check_eq(RunState.streak_time_left, before, "the timer stands still")
		if not failures.is_empty():
			break
		await get_tree().process_frame
	check_eq(game.current_zone, 2, "zone 2 started")
	check(RunState.is_frenzy, "Frenzy survived the fall")
	for i: int in 3:
		await get_tree().process_frame
	check(RunState.streak_time_left < before, "the timer runs again in the new zone")
	game.free()


func test_a_game_freed_during_the_transition_releases_the_timers() -> void:
	# RunState is an autoload: a restart reloads the game but not RunState.
	var game: Game = _spawn()
	_land_at_the_bottom(game)
	check(game._transitioning_zone, "the transition began")
	game.free()
	Events.gem_collected.emit(3)
	for i: int in 5:
		await get_tree().process_frame
	check(RunState.streak_time_left < RunState.streak_tuning.streak_time, "the next run's timer runs")
