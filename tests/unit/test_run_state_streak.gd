extends TestCase
## VS-10: the gem streak and Frenzy (GDD 3.8, D-09). RunState is the only writer of the
## streak and the only emitter of Events.frenzy_started and frenzy_ended (TDD 2.4).

var streaks: Array[int] = []
var started: int = 0
var ended: int = 0


func _on_streak_changed(value: int) -> void:
	streaks.append(value)


func _on_frenzy_started() -> void:
	started += 1


func _on_frenzy_ended() -> void:
	ended += 1


func _ready() -> void:
	# RunState is an autoload shared by all tests: start each test from a clean run.
	RunState.reset()
	RunState.streak_changed.connect(_on_streak_changed)
	Events.frenzy_started.connect(_on_frenzy_started)
	Events.frenzy_ended.connect(_on_frenzy_ended)


func _exit_tree() -> void:
	get_tree().paused = false
	RunState.hold_timers(false)
	RunState.reset()


func test_default_numbers_follow_the_gdd() -> void:
	check_eq(RunState.streak_tuning.frenzy_threshold, 50, "50 gems start Frenzy (D-35)")
	check_eq(RunState.streak_tuning.streak_time, 4.0, "4 s streak timer (D-35)")


func test_a_new_run_has_no_streak() -> void:
	check_eq(RunState.streak, 0, "no streak after reset")
	check_eq(RunState.streak_time_left, 0.0, "no timer after reset")
	check(not RunState.is_frenzy, "no Frenzy after reset")


func test_gems_add_to_the_streak_and_restart_the_timer() -> void:
	Events.gem_collected.emit(2)
	check_eq(RunState.streak, 2, "streak counts the gems")
	check_eq(RunState.streak_time_left, 4.0, "timer starts full")
	RunState.advance_streak(3.0)
	Events.gem_collected.emit(1)
	check_eq(RunState.streak, 3, "streak keeps adding")
	check_eq(RunState.streak_time_left, 4.0, "each gem restarts the timer")
	check_eq(streaks, [2, 3] as Array[int], "streak_changed carries the running streak")


func test_the_fiftieth_gem_starts_frenzy_once() -> void:
	Events.gem_collected.emit(49)
	check(not RunState.is_frenzy, "49 gems are not enough")
	check_eq(started, 0, "no frenzy_started yet")
	Events.gem_collected.emit(1)
	check(RunState.is_frenzy, "50 gems start Frenzy")
	check_eq(started, 1, "frenzy_started once")
	Events.gem_collected.emit(5)
	check_eq(started, 1, "more gems in Frenzy do not start it again")
	check_eq(RunState.streak, 55, "the streak keeps counting in Frenzy")


func test_a_big_pickup_can_cross_the_threshold() -> void:
	Events.gem_collected.emit(50)
	check(RunState.is_frenzy, "one pickup worth 50 starts Frenzy")


func test_streak_drops_to_zero_when_the_timer_runs_out() -> void:
	Events.gem_collected.emit(4)
	RunState.advance_streak(3.9)
	check_eq(RunState.streak, 4, "still alive just before 4 s")
	RunState.advance_streak(0.2)
	check_eq(RunState.streak, 0, "dropped after 4 s with no gem")
	check_eq(RunState.streak_time_left, 0.0, "no timer without a streak")
	check_eq(streaks.back(), 0, "streak_changed(0) announced the drop")
	check_eq(ended, 0, "no frenzy_ended: Frenzy never started")


func test_frenzy_ends_with_the_streak() -> void:
	Events.gem_collected.emit(50)
	RunState.advance_streak(3.0)
	check(RunState.is_frenzy, "Frenzy lasts while gems keep the timer alive")
	Events.gem_collected.emit(1)
	RunState.advance_streak(3.0)
	check(RunState.is_frenzy, "a gem restarted the timer")
	RunState.advance_streak(1.5)
	check(not RunState.is_frenzy, "Frenzy ends when the timer runs out")
	check_eq(ended, 1, "frenzy_ended once")
	check_eq(RunState.streak, 0, "the streak dropped too")


func test_a_new_streak_after_frenzy_can_start_it_again() -> void:
	Events.gem_collected.emit(50)
	RunState.advance_streak(6.0)
	Events.gem_collected.emit(50)
	check_eq(started, 2, "a second Frenzy starts after the first one ended")


func test_advancing_without_a_streak_does_nothing() -> void:
	RunState.advance_streak(10.0)
	check_eq(RunState.streak_time_left, 0.0, "the timer never goes negative")
	check_eq(streaks.size(), 0, "nothing announced")


func test_reset_ends_frenzy_and_the_streak() -> void:
	Events.gem_collected.emit(50)
	RunState.reset()
	check_eq(RunState.streak, 0, "reset clears the streak")
	check(not RunState.is_frenzy, "reset ends Frenzy")
	check_eq(ended, 1, "frenzy_ended announces it")
	check_eq(streaks.back(), 0, "streak_changed(0) announces it")


func test_run_started_clears_the_streak() -> void:
	Events.gem_collected.emit(10)
	Events.run_started.emit()
	check_eq(RunState.streak, 0, "a new run (death or R) starts without a streak")


func test_a_paused_game_does_not_run_the_streak_timer() -> void:
	Events.gem_collected.emit(3)
	get_tree().paused = true
	for i: int in 5:
		await get_tree().process_frame
	var left: float = RunState.streak_time_left
	get_tree().paused = false
	check_eq(left, 4.0, "the timer stood still while the tree was paused (D-26)")


func test_the_timer_runs_when_the_game_is_not_paused() -> void:
	Events.gem_collected.emit(3)
	for i: int in 5:
		await get_tree().process_frame
	check(RunState.streak_time_left < 4.0, "the timer runs in normal play")


func test_ignored_amounts_leave_the_streak_alone() -> void:
	Events.gem_collected.emit(0)
	Events.gem_collected.emit(-3)
	check_eq(RunState.streak, 0, "only positive amounts count")


func test_held_timers_stand_still_and_go_on_after() -> void:
	Events.gem_collected.emit(3)
	RunState.hold_timers(true)
	for i: int in 5:
		await get_tree().process_frame
	check_eq(RunState.streak_time_left, 4.0, "held: the streak timer stands still")
	RunState.hold_timers(false)
	for i: int in 5:
		await get_tree().process_frame
	check(RunState.streak_time_left < 4.0, "released: it runs again")
