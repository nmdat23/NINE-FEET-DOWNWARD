extends TestCase


func test_standing_uses_base_offset() -> void:
	check_eq(DescentCamera.vertical_offset(0.0, 40.0, 0.25), 40.0)


func test_rising_uses_base_offset() -> void:
	check_eq(DescentCamera.vertical_offset(-200.0, 40.0, 0.25), 40.0)


func test_terminal_fall_looks_further_down() -> void:
	check_eq(DescentCamera.vertical_offset(480.0, 40.0, 0.25), 160.0)
