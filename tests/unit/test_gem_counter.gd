extends TestCase
## VS-32: the gem counter of the HUD rolls to its new value (TDD 4.2).

const HUD_SCENE: PackedScene = preload("res://scenes/ui/hud.tscn")


func _spawn() -> GemCounter:
	var hud: Hud = HUD_SCENE.instantiate() as Hud
	add_child(hud)
	var counter: GemCounter = hud.get_node("GemCounter") as GemCounter
	counter.set_process(false)
	return counter


func test_it_rolls_up_and_down_to_the_total() -> void:
	var counter: GemCounter = _spawn()
	counter.set_gems(100)
	check_eq(counter.shown(), 0, "starts from the old value")
	counter._process(counter.roll_time * 0.5)
	check_eq(counter.shown(), 50, "halfway")
	counter._process(counter.roll_time)
	check_eq(counter.shown(), 100, "arrives")
	counter.set_gems(40)
	counter._process(counter.roll_time)
	check_eq(counter.shown(), 40, "spending rolls it down")


func test_a_new_run_shows_zero_at_once() -> void:
	var counter: GemCounter = _spawn()
	counter.set_gems(100)
	counter._process(counter.roll_time)
	counter.set_gems(0)
	check_eq(counter.shown(), 0, "no countdown from the previous run")


func test_the_largest_count_stays_left_of_the_gem() -> void:
	var counter: GemCounter = _spawn()
	counter.set_gems(9999999)
	counter._process(counter.roll_time)
	await get_tree().process_frame
	var label: Label = counter.get_node("Count") as Label
	check(label.size.x <= 62.0, "7 digits fit, got %f px" % label.size.x)
