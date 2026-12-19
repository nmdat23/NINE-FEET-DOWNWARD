extends TestCase
## FP-15, VS-02: the Run Results screen says whether the run was lost or won, shows the
## gems of the run and the total, and offers a retry (GDD 8.2, D-24, D-25, TDD 9).

const RESULTS_SCENE: PackedScene = preload("res://scenes/ui/run_results.tscn")

var retries: int = 0
var _saved_total: int = 0


func _ready() -> void:
	# SaveData and RunState are autoloads shared by all tests: put them back afterwards.
	_saved_total = SaveData.total_gems
	RunState.reset()


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	SaveData.total_gems = _saved_total
	RunState.reset()


func _on_retry_requested() -> void:
	retries += 1


func _spawn() -> RunResults:
	var results: RunResults = RESULTS_SCENE.instantiate() as RunResults
	results.retry_requested.connect(_on_retry_requested)
	add_child(results)
	return results


## A real key press, so it goes through the same focus handling as in the game.
func _tap_space() -> void:
	for pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = KEY_SPACE
		event.physical_keycode = KEY_SPACE
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await get_tree().process_frame


func test_hidden_until_the_run_ends() -> void:
	var results: RunResults = _spawn()
	check(not results.visible, "not shown during play")
	Events.run_ended.emit(&"health")
	check(results.visible, "shown when the run ends")


func test_screen_draws_above_the_debug_overlay() -> void:
	var results: RunResults = _spawn()
	check(results.layer > 10, "above DebugOverlay (layer 10)")


func _button(results: RunResults) -> Button:
	return results.get_node("RetryButton") as Button


## Real seconds, also while the game is frozen.
func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


## Long enough for the whole sequence.
func _sequence_time(results: RunResults) -> float:
	return results.step_time * 3.0 + results.count_time + 0.3


func test_the_title_says_lost_or_won() -> void:
	check_eq(RunResults.title_for(&"health"), RunResults.TITLE_GAME_OVER, "a lost run")
	check_eq(RunResults.title_for(&"biome_cleared"), RunResults.TITLE_CLEARED, "a won run (D-24)")
	check_eq(RunResults.title_for(&"some_future_cause"), RunResults.TITLE_GAME_OVER, "any other cause is a loss")
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"biome_cleared")
	check_eq((results.get_node("Title") as TextureRect).texture, RunResults.TITLE_CLEARED, "shown on screen")


func test_the_total_counts_up_from_the_old_one() -> void:
	var results: RunResults = _spawn()
	SaveData.total_gems = 12
	Events.gem_collected.emit(5)
	Events.run_ended.emit(&"health")
	check_eq((results.get_node("GemsRow/Value") as Label).text, "5", "gems of this run")
	check_eq(results.shown_total(), 12, "starts from the total before this run")
	await _wait(_sequence_time(results))
	# SaveData has already added this run's 5 gems to the 12 (TDD 9, FP-17).
	check_eq(results.shown_total(), 17, "and ends at the new one")
	check(results.is_finished(), "the sequence is over")


func test_rows_appear_one_after_the_other() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"health")
	check(not (results.get_node("TotalRow") as Control).visible, "the total comes later")
	check(not _button(results).visible, "and Retry last")
	results.skip()
	for path: String in ["Title", "GemsRow", "TotalRow", "RetryButton", "Cursor"]:
		check((results.get_node(path) as CanvasItem).visible, "skip() shows %s" % path)


func test_retry_button_asks_for_a_new_run_once() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"health")
	check_eq(_button(results).text, "Retry", "button label")
	_button(results).pressed.emit()
	check_eq(retries, 1, "retry_requested is emitted once per press")


func test_mashing_the_fire_button_does_not_skip_the_screen() -> void:
	# Space fires and also presses a focused button, so a braking player would retry at once.
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"biome_cleared")
	await get_tree().process_frame
	await _tap_space()
	check_eq(retries, 0, "a tap right after the run ends does nothing")
	check(not results.is_finished(), "it does not even skip the sequence")


func test_a_press_skips_the_sequence_but_does_not_retry() -> void:
	var results: RunResults = _spawn()
	results.count_time = 5.0
	Events.run_ended.emit(&"health")
	await _wait(results.input_lock_time + 0.1)
	await _tap_space()
	check(results.is_finished(), "the press shows everything")
	check(_button(results).disabled, "Retry waits a moment")
	await _tap_space()
	check_eq(retries, 0, "a double press does not retry")
	await _wait(results.skip_lock_time + 0.1)
	await _tap_space()
	check_eq(retries, 1, "the next press does")


func test_space_retries_after_the_sequence() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"health")
	await _wait(_sequence_time(results))
	check(_button(results).has_focus(), "the button has keyboard focus")
	await _tap_space()
	check_eq(retries, 1, "the button works")


func test_the_sequence_runs_while_the_game_is_frozen() -> void:
	# Dying also freezes the game (HitStop): the screen must not wait for game time.
	var results: RunResults = _spawn()
	Engine.time_scale = 0.0
	Events.run_ended.emit(&"health")
	await _wait(_sequence_time(results))
	Engine.time_scale = 1.0
	check(not _button(results).disabled, "finished on real time")
