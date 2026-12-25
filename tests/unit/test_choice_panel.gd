extends TestCase
## VS-12: the choice panel shared by power-up rooms and shops (GDD D-26, TDD 4.4).
## Opening pauses the whole game, left and right move the selection, the button takes a slot.

const PANEL_SCENE: PackedScene = preload("res://scenes/ui/choice_panel.tscn")
const MOVE: AudioStream = preload("res://assets/audio/sfx/menu-select.mp3")

var panel: ChoicePanel
var taken: Array[int] = []
var exits: int = 0


func _ready() -> void:
	_clear_sounds()
	panel = PANEL_SCENE.instantiate() as ChoicePanel
	panel.confirm_lock = 0.0
	add_child(panel)
	panel.chosen.connect(_on_chosen)
	panel.exited.connect(_on_exited)


func _exit_tree() -> void:
	_clear_sounds()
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


func _slots() -> Array[Node]:
	return panel.get_node("Slots").get_children()


func _info(path: String) -> Label:
	return panel.get_node("Info/" + path) as Label


func test_slots_are_rebuilt_for_each_opening() -> void:
	panel.open("Choose", _entries(3))
	panel.confirm()
	panel.open("Choose", _entries(2))
	check_eq(_slots().size(), 2, "only the new slots are shown")


func test_only_the_selected_slot_is_bright_and_raised() -> void:
	panel.open("Choose", _entries(3))
	panel.move_selection(1)
	for i: int in 3:
		var icon: TextureRect = _slots()[i] as TextureRect
		check_eq(icon.modulate, ChoicePanel.SELECTED_COLOR if i == 1 else ChoicePanel.UNSELECTED_COLOR, "tint of %d" % i)
	check(_slots()[1].position.y < _slots()[0].position.y, "the selected icon is raised")
	var arrow: Sprite2D = panel.get_node("Arrow") as Sprite2D
	var icon_centre: float = ChoicePanel.BAND_POSITION.x + _slots()[1].position.x + ChoicePanel.ICON_SIZE / 2.0
	check_eq(arrow.position.x + 8.0, icon_centre, "the arrow points at it")


func test_only_the_selected_slot_is_described() -> void:
	panel.open("Choose", _entries(3))
	check_eq(_info("NameLabel").text, "Item 0", "name")
	check_eq(_info("DescriptionLabel").text, "Does thing 0", "description")
	check(not (panel.get_node("Info/Cost") as Control).visible, "a free item has no price")
	panel.move_selection(1)
	check_eq(_info("NameLabel").text, "Item 1", "the text follows the selection")
	check_eq(_info("DescriptionLabel").text, "Does thing 1", "and so does the description")


func test_a_disabled_slot_stays_grey_when_selected() -> void:
	var entries: Array[ChoiceEntry] = _entries(2)
	entries[0].enabled = false
	panel.open("Shop", entries, true)
	check_eq((_slots()[0] as CanvasItem).modulate, ChoicePanel.DISABLED_COLOR, "selected but disabled")
	panel.move_selection(1)
	check_eq((_slots()[0] as CanvasItem).modulate, ChoicePanel.DISABLED_COLOR, "still grey")
	check_eq((_slots()[1] as CanvasItem).modulate, ChoicePanel.SELECTED_COLOR, "an enabled slot is bright")


func test_the_price_is_red_only_when_gems_are_missing() -> void:
	var entries: Array[ChoiceEntry] = [
		ChoiceEntry.make("Cheap", "", null, "60"),
		ChoiceEntry.make("Dear", "", null, "180", false, true),
		ChoiceEntry.make("Useless", "", null, "60", false, false),
	]
	panel.open("Shop", entries, true)
	var expected: Array[Color] = [ChoicePanel.SELECTED_COLOR, ChoicePanel.TOO_EXPENSIVE_COLOR, ChoicePanel.DISABLED_COLOR]
	for color: Color in expected:
		check((panel.get_node("Info/Cost") as Control).visible, "the price is shown")
		check_eq(_info("Cost/CostLabel").modulate, color, "price colour of %s" % _info("NameLabel").text)
		panel.move_selection(1)
	check_eq(_info("NameLabel").text, ChoicePanel.EXIT_TITLE, "the exit slot is last")
	check(not (panel.get_node("Info/Cost") as Control).visible, "and is free")


func test_the_text_slides_back_into_place_while_the_game_is_paused() -> void:
	panel.open("Choose", _entries(3))
	panel.move_selection(1)
	var info: Control = panel.get_node("Info") as Control
	check(info.position.x > ChoicePanel.BAND_POSITION.x, "the text starts to the side")
	await get_tree().create_timer(panel.slide_time + 0.1).timeout
	check_eq(info.position.x, ChoicePanel.BAND_POSITION.x, "and arrives although the game is paused")

func _clear_sounds() -> void:
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		node.free()


## The one-shot sounds that play `stream` now.
func _sounds_of(stream: AudioStream) -> Array[Node]:
	var found: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		if (node as AudioStreamPlayer).stream == stream:
			found.append(node)
	return found


func test_moving_the_selection_plays_the_move_sound() -> void:
	panel.open("Choose", _entries(3))
	check(panel.move_sound == MOVE, "the panel has the menu-select sound")
	panel.move_selection(1)
	await get_tree().process_frame
	var sounds: Array[Node] = _sounds_of(MOVE)
	check_eq(sounds.size(), 1, "one sound for one move")
	if not sounds.is_empty():
		check_eq((sounds[0] as AudioStreamPlayer).bus, &"SFX", "on the SFX bus, so the volume setting works")


func test_the_move_sound_is_heard_while_the_game_is_paused() -> void:
	panel.open("Choose", _entries(3))
	check(get_tree().paused, "the panel pauses the game")
	panel.move_selection(1)
	await get_tree().process_frame
	var sounds: Array[Node] = _sounds_of(MOVE)
	check_eq(sounds.size(), 1, "the sound was made")
	if not sounds.is_empty():
		check(sounds[0].can_process(), "and its player keeps running under the pause")


func test_a_move_that_goes_nowhere_is_silent() -> void:
	panel.open("Choose", _entries(1))
	panel.move_selection(1)
	await get_tree().process_frame
	check_eq(_sounds_of(MOVE).size(), 0, "one slot: the selection stays, no sound")


func test_a_closed_panel_and_a_confirm_make_no_move_sound() -> void:
	panel.move_selection(1)
	panel.open("Choose", _entries(3))
	panel.confirm()
	await get_tree().process_frame
	check_eq(_sounds_of(MOVE).size(), 0, "no move, no move sound")


func test_a_panel_without_a_sound_is_silent_and_still_moves() -> void:
	panel.move_sound = null
	panel.open("Choose", _entries(3))
	panel.move_selection(1)
	await get_tree().process_frame
	check_eq(panel.selected_index(), 1, "it moved")
	check_eq(_sounds_of(MOVE).size(), 0, "silent")
