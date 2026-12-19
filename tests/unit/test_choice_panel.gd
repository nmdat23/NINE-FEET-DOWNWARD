extends TestCase
## VS-12: the choice panel shared by power-up rooms and shops (GDD D-26, TDD 4.4).
## Opening pauses the whole game, left and right move the selection, the button takes a slot.

const PANEL_SCENE: PackedScene = preload("res://scenes/ui/choice_panel.tscn")

var panel: ChoicePanel
var taken: Array[int] = []
var exits: int = 0


func _ready() -> void:
	panel = PANEL_SCENE.instantiate() as ChoicePanel
	panel.confirm_lock = 0.0
	add_child(panel)
	panel.chosen.connect(_on_chosen)
	panel.exited.connect(_on_exited)


func _exit_tree() -> void:
	get_tree().paused = false
	Input.action_release("jump")


func _on_chosen(index: int) -> void:
	taken.append(index)


func _on_exited() -> void:
	exits += 1


func _entries(count: int) -> Array[ChoiceEntry]:
	var entries: Array[ChoiceEntry] = []
	for i: int in count:
		entries.append(ChoiceEntry.make("Item %d" % i, "Does thing %d" % i))
	return entries


func _action(action_name: StringName) -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = action_name
	event.pressed = true
	return event


func test_the_panel_is_hidden_and_in_its_group() -> void:
	check(not panel.visible, "hidden until opened")
	check(panel.is_in_group(Groups.CHOICE_PANEL), "found by group (TDD 4.1)")
	check_eq(panel.process_mode, Node.PROCESS_MODE_ALWAYS, "it must keep working while the game is paused")


func test_open_shows_the_slots_and_pauses_the_game() -> void:
	panel.open("Choose", _entries(3))
	check(panel.visible, "visible")
	check(panel.is_open, "open")
	check(get_tree().paused, "the whole game is paused while choosing (D-26)")
	check_eq(panel.slot_count(), 3, "three slots")
	check_eq(panel.selected_index(), 0, "the first slot starts selected")


func test_opening_with_nothing_to_choose_does_nothing() -> void:
	panel.open("Choose", _entries(0))
	check(not panel.is_open, "stays closed")
	check(not get_tree().paused, "the game keeps running")


func test_opening_twice_keeps_the_first_choice() -> void:
	panel.open("Choose", _entries(3))
	panel.move_selection(1)
	panel.open("Again", _entries(2))
	check_eq(panel.slot_count(), 3, "still the first set of slots")
	check_eq(panel.selected_index(), 1, "the selection is not reset")


func test_selection_wraps_in_both_directions() -> void:
	panel.open("Choose", _entries(3))
	panel.move_selection(-1)
	check_eq(panel.selected_index(), 2, "left of the first slot is the last")
	panel.move_selection(1)
	check_eq(panel.selected_index(), 0, "right of the last slot is the first")
	panel.move_selection(1)
	check_eq(panel.selected_index(), 1, "right moves on")


func test_confirm_reports_the_slot_closes_and_resumes() -> void:
	panel.open("Choose", _entries(3))
	panel.move_selection(1)
	panel.confirm()
	check_eq(taken, [1] as Array[int], "chosen(1) once")
	check(not panel.is_open and not panel.visible, "closed")
	check(not get_tree().paused, "the game runs again")


func test_a_power_up_panel_has_no_exit_slot() -> void:
	panel.open("Choose", _entries(3), false)
	check_eq(panel.slot_count(), 3, "no extra slot")
	check(not panel.is_exit_selected(), "nothing to leave through")


func test_a_shop_panel_has_an_exit_slot_that_takes_nothing() -> void:
	panel.open("Shop", _entries(3), true)
	check_eq(panel.slot_count(), 4, "three items and the exit")
	panel.move_selection(-1)
	check(panel.is_exit_selected(), "the exit slot is last")
	panel.confirm()
	check_eq(exits, 1, "exited once")
	check_eq(taken.size(), 0, "nothing was taken")
	check(not get_tree().paused, "the game runs again")


func test_a_disabled_slot_cannot_be_taken() -> void:
	var entries: Array[ChoiceEntry] = _entries(2)
	entries[0].enabled = false
	panel.open("Shop", entries, true)
	panel.confirm()
	check_eq(taken.size(), 0, "a slot the player cannot afford does nothing")
	check(panel.is_open, "the panel stays open")
	panel.move_selection(1)
	panel.confirm()
	check_eq(taken, [1] as Array[int], "an enabled slot still works")


func test_the_press_that_opened_it_cannot_take_a_slot() -> void:
	panel.confirm_lock = 10.0
	panel.open("Choose", _entries(3))
	check(panel.is_locked(), "locked right after opening")
	panel.confirm()
	check_eq(taken.size(), 0, "no choice during the lock")
	check(panel.is_open, "still open")


func test_input_actions_move_and_take() -> void:
	panel.open("Choose", _entries(3))
	panel._unhandled_input(_action(&"move_right"))
	check_eq(panel.selected_index(), 1, "move_right selects the next slot")
	panel._unhandled_input(_action(&"move_left"))
	panel._unhandled_input(_action(&"move_left"))
	check_eq(panel.selected_index(), 2, "move_left selects the previous slot")
	panel._unhandled_input(_action(&"jump"))
	check_eq(taken, [2] as Array[int], "the one button takes the selected slot")


func test_other_actions_are_ignored() -> void:
	panel.open("Choose", _entries(3))
	panel._unhandled_input(_action(&"pause"))
	check_eq(panel.selected_index(), 0, "nothing moved")
	check(panel.is_open, "nothing closed")


func test_taking_a_slot_releases_the_button() -> void:
	# Otherwise the press that took the slot would also jump the cat when play resumes.
	Input.action_press("jump")
	panel.open("Choose", _entries(2))
	panel.confirm()
	check(not Input.is_action_pressed("jump"), "the button is released on closing")


func test_slots_are_rebuilt_for_each_opening() -> void:
	panel.open("Choose", _entries(3))
	panel.confirm()
	panel.open("Choose", _entries(2))
	await get_tree().process_frame
	var row: Node = panel.get_node("Center/Box/Slots")
	check_eq(row.get_child_count(), 2, "only the new slots are shown")


func _slot(index: int) -> PanelContainer:
	return panel.get_node("Center/Box/Slots").get_child(index) as PanelContainer


func test_only_the_selected_slot_has_the_bright_border() -> void:
	panel.open("Choose", _entries(3))
	check_eq(_slot(0).theme_type_variation, &"SelectedPanel", "the first slot starts selected")
	check_eq(_slot(1).theme_type_variation, &"", "the others use the normal panel")
	panel.move_selection(1)
	check_eq(_slot(0).theme_type_variation, &"", "the border leaves the old slot")
	check_eq(_slot(1).theme_type_variation, &"SelectedPanel", "and moves to the new one")


func test_a_disabled_slot_stays_grey_when_selected() -> void:
	var entries: Array[ChoiceEntry] = _entries(2)
	entries[0].enabled = false
	panel.open("Shop", entries, true)
	check_eq(_slot(0).modulate, Color.WHITE, "the border is not tinted")
	check_eq((_slot(0).get_child(0) as CanvasItem).modulate, ChoicePanel.DISABLED_COLOR, "selected but disabled")
	panel.move_selection(1)
	check_eq((_slot(0).get_child(0) as CanvasItem).modulate, ChoicePanel.DISABLED_COLOR, "still grey")
	check_eq((_slot(1).get_child(0) as CanvasItem).modulate, ChoicePanel.SELECTED_COLOR, "an enabled slot is bright")
