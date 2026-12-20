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


func test_thin_white_lines_separate_the_well_from_the_strips() -> void:
	await _spawn()
	var left: ColorRect = frame.get_node_or_null("LeftLine") as ColorRect
	var right: ColorRect = frame.get_node_or_null("RightLine") as ColorRect
	check(left != null and right != null, "both lines exist")
	if left == null or right == null:
		return
	# Just outside the well (x 208..432): the lines never cover a pixel of the playfield.
	check_eq(left.get_rect(), Rect2(206, 0, 2, 360), "left line")
	check_eq(right.get_rect(), Rect2(432, 0, 2, 360), "right line")
	check_eq(left.color, Color("faf9fa"), "left line uses the white of the UI (TDD 4.5)")
	check_eq(right.color, Color("faf9fa"), "right line uses the white of the UI (TDD 4.5)")
	check(left.get_index() > frame.get_node("Left").get_index(), "left line is drawn over its strip")
	check(right.get_index() > frame.get_node("Right").get_index(), "right line is drawn over its strip")
