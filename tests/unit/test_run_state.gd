extends TestCase
## FP-13: RunState is the only writer of the run's gem count (TDD 2.4).
## It adds `gem_collected` amounts, is cleared by `run_started`, and announces every change.

var totals: Array[int] = []


func _on_gems_changed(total: int) -> void:
	totals.append(total)


func _ready() -> void:
	# RunState is an autoload shared by all tests: start each test from a clean run.
	RunState.reset()
	RunState.gems_changed.connect(_on_gems_changed)


func _exit_tree() -> void:
	RunState.reset()


func test_a_new_run_has_zero_gems() -> void:
	check_eq(RunState.gems, 0, "no gems after reset")


func test_collected_gems_are_added() -> void:
	Events.gem_collected.emit(1)
	check_eq(RunState.gems, 1, "one gem collected")
	Events.gem_collected.emit(3)
	check_eq(RunState.gems, 4, "amounts add up")


func test_every_change_emits_the_new_total() -> void:
	Events.gem_collected.emit(2)
	Events.gem_collected.emit(1)
	check_eq(totals, [2, 3] as Array[int], "gems_changed carries the running total")


func test_reset_clears_and_announces_zero() -> void:
	Events.gem_collected.emit(5)
	totals.clear()
	RunState.reset()
	check_eq(RunState.gems, 0, "reset clears the gems")
	check_eq(totals, [0] as Array[int], "reset emits gems_changed(0)")


func test_run_started_resets_the_count() -> void:
	Events.gem_collected.emit(5)
	Events.run_started.emit()
	check_eq(RunState.gems, 0, "a new run starts from zero (death or R)")


func test_zero_or_negative_amounts_change_nothing() -> void:
	Events.gem_collected.emit(0)
	Events.gem_collected.emit(-2)
	check_eq(RunState.gems, 0, "only positive amounts count")
	check_eq(totals.size(), 0, "no gems_changed for an ignored amount")
