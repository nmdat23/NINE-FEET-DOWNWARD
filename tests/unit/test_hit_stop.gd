extends TestCase
## FP-05: HitStop freezes the game on real time and always resumes it.


func _exit_tree() -> void:
	HitStop.reset()


func _wait_real(seconds: float) -> void:
	# ignore_time_scale: this timer runs while Engine.time_scale is 0.
	await get_tree().create_timer(seconds, true, false, true).timeout


func test_freeze_stops_time_then_resumes() -> void:
	HitStop.freeze(get_tree(), 0.05)
	check_eq(Engine.time_scale, 0.0, "frozen right away")
	check(HitStop.is_frozen(), "is_frozen while frozen")
	await _wait_real(0.2)
	check_eq(Engine.time_scale, 1.0, "resumed after the duration")
	check(not HitStop.is_frozen(), "not frozen after the duration")


func test_shorter_freeze_does_not_cut_a_longer_one() -> void:
	HitStop.freeze(get_tree(), 0.3)
	HitStop.freeze(get_tree(), 0.05)
	await _wait_real(0.15)
	check_eq(Engine.time_scale, 0.0, "the longer freeze is still running")
	await _wait_real(0.3)
	check_eq(Engine.time_scale, 1.0, "resumed when the longer freeze ends")


func test_zero_duration_does_nothing() -> void:
	HitStop.freeze(get_tree(), 0.0)
	check_eq(Engine.time_scale, 1.0, "no freeze for duration 0")
	check(not HitStop.is_frozen(), "not frozen")


func test_reset_resumes_at_once() -> void:
	HitStop.freeze(get_tree(), 5.0)
	HitStop.reset()
	check_eq(Engine.time_scale, 1.0, "reset resumes the game")
	check(not HitStop.is_frozen(), "not frozen after reset")
