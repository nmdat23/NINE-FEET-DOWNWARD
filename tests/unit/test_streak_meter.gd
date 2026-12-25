extends TestCase
## VS-32: gem streak and Frenzy at the top of the well (GDD 3.8, D-32, TDD 4.2).

const HUD_SCENE: PackedScene = preload("res://scenes/ui/hud.tscn")
const THRESHOLD: int = 30


func _spawn() -> StreakMeter:
	var hud: Hud = HUD_SCENE.instantiate() as Hud
	add_child(hud)
	hud.set_process(false)
	var meter: StreakMeter = hud.get_node("StreakMeter") as StreakMeter
	meter.set_process(false)
	return meter


func test_hidden_without_a_streak() -> void:
	var meter: StreakMeter = _spawn()
	check(not meter.visible, "nothing to show at the start")
	meter.set_streak(1, THRESHOLD)
	check(meter.visible, "the first gem shows it")
	meter.set_streak(0, THRESHOLD)
	check(not meter.visible, "a lost streak hides it")


func test_the_bar_grows_with_the_streak() -> void:
	var meter: StreakMeter = _spawn()
	var last: int = 0
	for streak: int in [1, 5, 12, 20, 29]:
		meter.set_streak(streak, THRESHOLD)
		check(meter.bar_length() > last, "longer at %d" % streak)
		check(meter.gap() + meter.bar_length() <= StreakMeter.MAX_HALF, "inside the meter at %d" % streak)
		last = meter.bar_length()


func test_frenzy_shrinks_to_the_text() -> void:
	var meter: StreakMeter = _spawn()
	meter.set_streak(THRESHOLD, THRESHOLD)
	meter.set_frenzy(true)
	meter.set_time_left(1.0, 5.0)
	check_eq(meter.gap() + meter.bar_length(), StreakMeter.MAX_HALF, "full time, full width")
	meter.set_time_left(0.5, 2.5)
	check(meter.bar_length() > 0, "half the time is still visible beside the text")
	meter.set_time_left(0.0, 0.0)
	check_eq(meter.bar_length(), 0, "no time left, no bar")


func test_it_blinks_when_time_is_short() -> void:
	var meter: StreakMeter = _spawn()
	for frenzy: bool in [false, true]:
		meter.set_streak(THRESHOLD - 1, THRESHOLD)
		meter.set_frenzy(frenzy)
		meter.set_time_left(1.0, 5.0)
		check(not meter.is_blinking(), "calm with time left")
		meter.set_time_left(0.2, meter.blink_below * 0.5)
		check(meter.is_blinking(), "blinks below %f s" % meter.blink_below)
		meter._process(1.0 / meter.blink_rate)
		check_eq(meter.modulate.a, 0.0, "off half of the time")
		meter.set_time_left(1.0, 5.0)
		check_eq(meter.modulate.a, 1.0, "a new gem makes it solid at once")


func test_the_number_hides_during_frenzy() -> void:
	var meter: StreakMeter = _spawn()
	var count: Label = meter.get_node("Count") as Label
	meter.set_streak(18, THRESHOLD)
	check(count.visible, "the number shows the progress")
	check_eq(count.text, "18", "gems in the streak")
	meter.set_frenzy(true)
	check(not count.visible, "the Frenzy text takes its place")
