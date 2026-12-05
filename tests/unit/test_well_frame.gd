extends TestCase
## D-15: dark strips outside the well. Health, ammo and gems are the HUD's job (FP-14).

const FRAME_PATH: String = "res://scenes/ui/well_frame.tscn"

var frame: WellFrame


func _spawn() -> void:
	frame = (load(FRAME_PATH) as PackedScene).instantiate() as WellFrame
	add_child(frame)
	await get_tree().process_frame


func test_side_strips_cover_outside_the_well() -> void:
	await _spawn()
	var left: ColorRect = frame.get_node("Left") as ColorRect
	var right: ColorRect = frame.get_node("Right") as ColorRect
	check_eq(left.get_rect(), Rect2(0, 0, 208, 360), "left strip")
	check_eq(right.get_rect(), Rect2(432, 0, 208, 360), "right strip")
	check(frame.layer < 10, "debug overlay (layer 10) draws on top")


func test_strips_carry_no_labels() -> void:
	await _spawn()
	check_eq(frame.find_children("*", "Label", true, false).size(), 0, "the HUD draws the numbers, not the frame")
