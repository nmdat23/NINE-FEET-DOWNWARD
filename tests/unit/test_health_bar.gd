extends TestCase
## VS-32: the health bar of the HUD (TDD 4.2).


func _spawn() -> HealthBar:
	var bar: HealthBar = HealthBar.new()
	add_child(bar)
	return bar


func test_the_fill_follows_health() -> void:
	var bar: HealthBar = _spawn()
	check_eq(bar.fill_width(), 0, "empty before the first value")
	for maximum: int in [3, 4, 7]:
		bar.set_health(maximum, maximum)
		check_eq(bar.fill_width(), HealthBar.FILL_WIDTH, "full at %d" % maximum)
		bar.set_health(0, maximum)
		check_eq(bar.fill_width(), 0, "empty at 0 of %d" % maximum)
	bar.set_health(1, 3)
	check_eq(bar.fill_width(), 31, "a third of 92 px")
	check_eq(bar.text(), "1/3", "and the number")


func test_the_fill_ends_on_a_divider() -> void:
	var bar: HealthBar = _spawn()
	for maximum: int in [3, 4, 7]:
		for current: int in range(1, maximum):
			bar.set_health(current, maximum)
			check_eq(bar.fill_width(), bar.divider_x(current), "%d of %d" % [current, maximum])


func test_only_the_last_health_is_low() -> void:
	var bar: HealthBar = _spawn()
	bar.set_health(2, 3)
	check(not bar.is_low(), "2 is not low")
	bar.set_health(1, 3)
	check(bar.is_low(), "the heart blinks at 1")
	bar.set_health(0, 3)
	check(not bar.is_low(), "a dead cat does not blink")
