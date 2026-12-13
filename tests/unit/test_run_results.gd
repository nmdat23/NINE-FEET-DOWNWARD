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


func _text(results: RunResults, path: String) -> String:
	return (results.get_node(path) as Label).text


func test_hidden_until_the_run_ends() -> void:
	var results: RunResults = _spawn()
	check(not results.visible, "not shown during play")
	Events.run_ended.emit(&"health")
	check(results.visible, "shown when the run ends")


func test_death_shows_game_over() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"health")
	check_eq(_text(results, "Center/Box/CauseLabel"), "Game over", "a lost run")


func test_reaching_the_bottom_shows_a_win() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"biome_cleared")
	check_eq(_text(results, "Center/Box/CauseLabel"), "Biome cleared!", "a won run (D-24)")


func test_unknown_cause_shows_game_over() -> void:
	check_eq(RunResults.cause_text(&"some_future_cause"), "Game over", "the raw id never shows")


func test_shows_gems_of_this_run_and_the_total() -> void:
	var results: RunResults = _spawn()
	SaveData.total_gems = 12
	Events.gem_collected.emit(5)
	Events.run_ended.emit(&"health")
	check_eq(_text(results, "Center/Box/RunGemsLabel"), "Gems this run: 5", "gems of this run")
	# SaveData has already added this run's 5 gems to the 12 (TDD 9, FP-17).
	check_eq(_text(results, "Center/Box/TotalGemsLabel"), "Total gems: 17", "total gems")


func test_retry_button_asks_for_a_new_run_once() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"health")
	var button: Button = results.get_node("Center/Box/RetryButton") as Button
	check_eq(button.text, "Retry", "button label")
	button.pressed.emit()
	check_eq(retries, 1, "retry_requested is emitted once per press")


func test_mashing_the_fire_button_does_not_skip_the_screen() -> void:
	# Space fires and also presses a focused button, so a braking player would retry at once.
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"biome_cleared")
	await get_tree().process_frame
	await _tap_space()
	check_eq(retries, 0, "a tap right after the run ends does nothing")


func test_space_retries_after_the_lock() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"health")
	await get_tree().create_timer(results.input_lock_time + 0.1).timeout
	check((results.get_node("Center/Box/RetryButton") as Button).has_focus(), "the button has keyboard focus")
	await _tap_space()
	check_eq(retries, 1, "the button works once the lock is over")


func test_lock_ends_even_while_the_game_is_frozen() -> void:
	# Dying also freezes the game (HitStop): the lock must not wait for game time.
	var results: RunResults = _spawn()
	Engine.time_scale = 0.0
	Events.run_ended.emit(&"health")
	await get_tree().create_timer(results.input_lock_time + 0.1, true, false, true).timeout
	Engine.time_scale = 1.0
	check(not (results.get_node("Center/Box/RetryButton") as Button).disabled, "unlocked on real time")


func test_screen_draws_above_the_debug_overlay() -> void:
	var results: RunResults = _spawn()
	check(results.layer > 10, "above DebugOverlay (layer 10)")
