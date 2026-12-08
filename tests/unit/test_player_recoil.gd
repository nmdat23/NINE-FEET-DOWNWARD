extends TestCase


func test_recoil_slows_a_fast_fall() -> void:
	check_eq(Player.recoil_velocity(480.0, 160.0, 60.0), 320.0)


func test_recoil_never_rises_faster_than_cap() -> void:
	check_eq(Player.recoil_velocity(0.0, 160.0, 60.0), -60.0)


func test_recoil_keeps_a_faster_jump() -> void:
	check_eq(Player.recoil_velocity(-330.0, 160.0, 60.0), -330.0)


func test_default_blaster_stops_a_terminal_fall() -> void:
	var data: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	check_eq(Player.recoil_velocity(480.0, data.recoil, data.max_recoil_rise), -35.0)
