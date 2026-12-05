extends TestCase
## FP-15: the Run Results screen explains the death, shows the gems of the run and the
## total, and offers to play again (GDD 8.2, TDD 9).

const RESULTS_SCENE: PackedScene = preload("res://scenes/ui/run_results.tscn")

var retries: int = 0
var _saved_total: int = 0


func _ready() -> void:
	# SaveData and RunState are autoloads shared by all tests: put them back afterwards.
	_saved_total = SaveData.total_gems
	RunState.reset()


func _exit_tree() -> void:
	SaveData.total_gems = _saved_total
	RunState.reset()


func _on_retry_requested() -> void:
	retries += 1


func _spawn() -> RunResults:
	var results: RunResults = RESULTS_SCENE.instantiate() as RunResults
	results.retry_requested.connect(_on_retry_requested)
	add_child(results)
	return results


func _text(results: RunResults, path: String) -> String:
	return (results.get_node(path) as Label).text


func test_hidden_until_the_run_ends() -> void:
	var results: RunResults = _spawn()
	check(not results.visible, "not shown during play")
	Events.run_ended.emit(&"health")
	check(results.visible, "shown when the run ends")


func test_health_death_is_explained_in_plain_words() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"health")
	check_eq(_text(results, "Center/Box/CauseLabel"), "Hết máu", "cause of death in plain words")


func test_cause_text_has_a_readable_fallback() -> void:
	check_eq(RunResults.cause_text(&"health"), "Hết máu", "known cause")
	var unknown: String = RunResults.cause_text(&"some_future_cause")
	check(unknown != "" and not unknown.contains("some_future_cause"), "unknown cause never shows the raw id: " + unknown)


func test_shows_gems_of_this_run_and_the_total() -> void:
	var results: RunResults = _spawn()
	SaveData.total_gems = 12
	Events.gem_collected.emit(5)
	Events.run_ended.emit(&"health")
	check(_text(results, "Center/Box/RunGemsLabel").contains("5"), "gems of this run: " + _text(results, "Center/Box/RunGemsLabel"))
	# SaveData has already added this run's 5 gems to the 12 (TDD 9, FP-17).
	check(_text(results, "Center/Box/TotalGemsLabel").contains("17"), "total gems: " + _text(results, "Center/Box/TotalGemsLabel"))


func test_retry_button_asks_for_a_new_run_once() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"health")
	var button: Button = results.get_node("Center/Box/RetryButton") as Button
	check_eq(button.text, "Chơi lại", "button says play again")
	button.pressed.emit()
	check_eq(retries, 1, "retry_requested is emitted once per press")


func test_retry_button_is_focused_so_enter_works() -> void:
	var results: RunResults = _spawn()
	Events.run_ended.emit(&"health")
	check((results.get_node("Center/Box/RetryButton") as Button).has_focus(), "the button has keyboard focus")


func test_screen_draws_above_the_debug_overlay() -> void:
	var results: RunResults = _spawn()
	check(results.layer > 10, "above DebugOverlay (layer 10)")
